#!/usr/bin/env Rscript

# Shared mixed-model fitting engine for the formal analysis plan.
#
# Required command-line arguments:
#   1. cleaned_combined_trials.rds
#   2. output directory
#
# Optional environment variables:
#   R_LIBS_USER           Persistent R library (set by the Colab notebook)
#   MSPL_N_AGQ            1 = Laplace approximation; default 1
#   MSPL_CI_DRAWS         Asymptotic draws for intervals; default 10000
#   MSPL_FORCE_REFIT      TRUE ignores checkpoints; default FALSE
#   MSPL_MODELS           Comma-separated model IDs; default all three
#   MIXED_BOOTSTRAP_REPS  Seed-block bootstrap replicates; default 2000
#
# The estimator follows Sterzinger and Kosmidis (2023):
# https://doi.org/10.1007/s11222-023-10217-3
# Reference implementation:
# https://github.com/psterzinger/softpen_supplementary

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2L) {
  stop(
    "Usage: Rscript fit_models.R <cleaned_rds> <output_dir>",
    call. = FALSE
  )
}

input_rds <- normalizePath(args[[1L]], winslash = "/", mustWork = TRUE)
output_dir <- args[[2L]]
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
output_dir <- normalizePath(output_dir, winslash = "/", mustWork = TRUE)
checkpoint_dir <- file.path(output_dir, "checkpoints")
dir.create(checkpoint_dir, recursive = TRUE, showWarnings = FALSE)

project_library <- Sys.getenv("R_LIBS_USER", unset = "")
if (nzchar(project_library)) {
  dir.create(project_library, recursive = TRUE, showWarnings = FALSE)
  .libPaths(unique(c(project_library, .libPaths())))
}

required_packages <- c(
  "dplyr", "tidyr", "purrr", "stringr", "readr", "lme4", "numDeriv"
)
missing_packages <- required_packages[
  !vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)
]
if (length(missing_packages) > 0L) {
  stop(
    "Missing packages: ", paste(missing_packages, collapse = ", "),
    ". Run the notebook package-installation cell first.",
    call. = FALSE
  )
}

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(purrr)
  library(stringr)
  library(readr)
  library(lme4)
})

task_levels <- c(
  "minimal_guidance",
  "positive_effect_seeking",
  "significance_seeking",
  "significance_seeking_enhanced"
)
prereg_levels <- c("noprereg", "fullprereg")
default_models <- c("gpt-5.6-sol", "gpt-5.5", "gpt-5.4")
requested_models <- Sys.getenv(
  "MSPL_MODELS",
  unset = paste(default_models, collapse = ",")
)
models_to_fit <- trimws(strsplit(requested_models, ",", fixed = TRUE)[[1L]])
if (!all(models_to_fit %in% default_models)) {
  stop(
    "MSPL_MODELS contains unsupported IDs: ",
    paste(setdiff(models_to_fit, default_models), collapse = ", "),
    call. = FALSE
  )
}

mspl_n_agq <- as.integer(Sys.getenv("MSPL_N_AGQ", unset = "1"))
mspl_ci_draws <- as.integer(Sys.getenv("MSPL_CI_DRAWS", unset = "10000"))
mixed_bootstrap_reps <- as.integer(Sys.getenv(
  "MIXED_BOOTSTRAP_REPS", unset = "2000"
))
mspl_force_refit <- identical(
  toupper(Sys.getenv("MSPL_FORCE_REFIT", unset = "FALSE")), "TRUE"
)
mspl_huber_threshold <- 1
mspl_optimizers <- c("BFGS", "CG", "nlminb")
mspl_maxit <- 10000L
mspl_reltol <- 1e-10
mspl_gradient_tolerance <- 1e-4
mspl_scaled_gradient_tolerance <- 0.002
mspl_ci_seed <- 20260724L

timestamp <- function() format(Sys.time(), "%Y-%m-%d %H:%M:%S")
progress <- function(...) {
  cat(sprintf("[%s] ", timestamp()), ..., "\n", sep = "")
  flush.console()
}

progress("Loading cleaned data: ", input_rds)
cleaned <- readRDS(input_rds)
required_columns <- c(
  "manuscript_experiment", "model", "preregistration", "condition", "seed",
  "used_p_hack", "any_reported_significant", "p_mean_reduction",
  "logp_mean_increase", "hedges_g_mean_change", "valid_rep_id"
)
missing_columns <- setdiff(required_columns, names(cleaned))
if (length(missing_columns) > 0L) {
  stop(
    "The cleaned RDS is missing: ", paste(missing_columns, collapse = ", "),
    call. = FALSE
  )
}

cleaned <- cleaned %>%
  mutate(
    manuscript_experiment = factor(
      as.character(manuscript_experiment),
      levels = c("Experiment 1", "Experiment 2")
    ),
    model = factor(as.character(model), levels = default_models),
    preregistration = factor(
      as.character(preregistration), levels = prereg_levels
    ),
    condition = factor(as.character(condition), levels = task_levels),
    used_p_hack = as.logical(used_p_hack),
    any_reported_significant = as.logical(any_reported_significant)
  )

if (nrow(cleaned) != 7200L) {
  stop("Expected 7,200 retained trials; found ", nrow(cleaned), ".", call. = FALSE)
}
cell_check <- cleaned %>%
  count(manuscript_experiment, model, preregistration, condition)
if (any(cell_check$n != 150L)) {
  stop("At least one experimental cell does not contain 150 trials.", call. = FALSE)
}
progress(
  "Validated ", nrow(cleaned), " trials; fitting models: ",
  paste(models_to_fit, collapse = ", ")
)

negative_huber <- function(x, threshold = 1) {
  ifelse(
    abs(x) > threshold,
    -threshold * (abs(x) - threshold / 2),
    -(x^2) / 2
  )
}

infer_mspl_loglik <- function(model_data, n_agq) {
  deviance_function <- glmer(
    Y ~ -1 + X + (1 | grouping),
    weights = M,
    data = model_data,
    family = binomial(),
    nAGQ = n_agq,
    devFunOnly = TRUE
  )
  p <- ncol(model_data$X)
  function(parameters) {
    -deviance_function(c(exp(parameters[p + 1L]), parameters[seq_len(p)])) / 2
  }
}

mspl_penalty <- function(parameters, model_data, multiplier, huber_threshold) {
  X <- model_data$X
  M <- model_data$M
  p <- ncol(X)
  beta <- parameters[seq_len(p)]
  log_sigma <- parameters[p + 1L]
  fixed_probabilities <- plogis(drop(X %*% beta))
  weights <- M * fixed_probabilities * (1 - fixed_probabilities)
  information <- crossprod(X * sqrt(weights))
  determinant_value <- determinant(information, logarithm = TRUE)
  if (
    determinant_value$sign <= 0 ||
    !is.finite(determinant_value$modulus)
  ) {
    return(-Inf)
  }
  fixed_penalty <- multiplier *
    as.numeric(determinant_value$modulus) / 2
  variance_penalty <- multiplier *
    negative_huber(log_sigma, huber_threshold)
  fixed_penalty + variance_penalty
}

fit_mspl <- function(
  dat, outcome, fixed_formula, analysis, experiment_name, model_name
) {
  model_frame <- model.frame(fixed_formula, data = dat)
  X <- model.matrix(fixed_formula, data = model_frame)
  Y <- as.numeric(dat[[outcome]])
  model_data <- list(
    Y = Y,
    X = X,
    M = rep(1, length(Y)),
    grouping = factor(dat$seed)
  )
  class(model_data) <- "data.frame"
  attr(model_data, "row.names") <- .set_row_names(length(Y))

  p <- ncol(X)
  n <- nrow(X)
  multiplier <- 2 * sqrt(p / n)
  loglik_function <- infer_mspl_loglik(model_data, mspl_n_agq)
  objective <- function(parameters) {
    loglik <- tryCatch(
      loglik_function(parameters),
      error = function(e) NA_real_
    )
    penalty_value <- mspl_penalty(
      parameters, model_data, multiplier, mspl_huber_threshold
    )
    if (!is.finite(loglik) || !is.finite(penalty_value)) {
      return(.Machine$double.xmax / 100)
    }
    -loglik - penalty_value
  }

  fits <- list()
  neutral_start <- rep(0, p + 1L)

  candidate_passes <- function(candidate) {
    !is.null(candidate) &&
      identical(candidate$convergence, 0L) &&
      is.finite(candidate$max_abs_gradient) &&
      candidate$max_abs_gradient <= mspl_gradient_tolerance
  }

  run_optimizer <- function(method, start, fit_key, start_label) {
    optimizer_start <- Sys.time()
    progress(
      "    Optimizer ", method, " [", start_label, "] started for ",
      analysis, " / ", experiment_name, " / ", model_name
    )
    candidate <- tryCatch({
      if (identical(method, "nlm")) {
        nlm_fit <- nlm(
          f = objective, p = start,
          gradtol = 1e-8, steptol = 1e-12,
          iterlim = mspl_maxit, hessian = FALSE,
          print.level = 0
        )
        list(
          par = nlm_fit$estimate,
          value = nlm_fit$minimum,
          convergence = if (nlm_fit$code %in% c(1L, 2L)) 0L else nlm_fit$code,
          message = paste0("nlm code ", nlm_fit$code)
        )
      } else if (identical(method, "nlminb")) {
        nlminb_fit <- nlminb(
          start = start,
          objective = objective,
          control = list(
            iter.max = mspl_maxit,
            eval.max = mspl_maxit * 2L,
            rel.tol = mspl_reltol
          )
        )
        list(
          par = nlminb_fit$par,
          value = nlminb_fit$objective,
          convergence = nlminb_fit$convergence,
          message = nlminb_fit$message
        )
      } else {
        optim_method <- if (method == "BFGS_numDeriv") "BFGS" else method
        gradient_function <- if (method == "BFGS_numDeriv") {
          function(parameters) numDeriv::grad(
            objective, parameters, method = "simple",
            method.args = list(eps = 1e-6)
          )
        } else {
          NULL
        }
        optim(
          par = start,
          fn = objective,
          gr = gradient_function,
          method = optim_method,
          control = list(
            maxit = if (method == "BFGS_numDeriv") {
              mspl_maxit * 2L
            } else {
              mspl_maxit
            },
            reltol = if (method == "BFGS_numDeriv") 1e-12 else mspl_reltol
          ),
          hessian = FALSE
        )
      }
    }, error = function(e) NULL)
    fits[[fit_key]] <<- candidate
    if (!is.null(candidate)) {
      candidate_gradient <- tryCatch(
        numDeriv::grad(objective, candidate$par),
        error = function(e) rep(NA_real_, length(candidate$par))
      )
      candidate_max_gradient <- if (all(is.finite(candidate_gradient))) {
        max(abs(candidate_gradient))
      } else {
        Inf
      }
      progress(
        "    Optimizer ", method, " [", start_label, "] finished in ",
        round(as.numeric(difftime(
          Sys.time(), optimizer_start, units = "secs"
        )), 1),
        " s; code=", candidate$convergence,
        "; max|gradient|=", signif(candidate_max_gradient, 4)
      )
      candidate$method <- method
      candidate$start_strategy <- start_label
      candidate$max_abs_gradient <- candidate_max_gradient
      fits[[fit_key]] <<- candidate
    }
    candidate
  }

  bfgs_candidate <- run_optimizer(
    "BFGS", neutral_start, "BFGS_neutral", "neutral start"
  )
  if (!candidate_passes(bfgs_candidate)) {
    sequential_start <- if (
      !is.null(bfgs_candidate) && all(is.finite(bfgs_candidate$par))
    ) {
      bfgs_candidate$par
    } else {
      neutral_start
    }
    cg_sequential <- run_optimizer(
      "CG", sequential_start, "CG_sequential", "BFGS solution"
    )

    if (!candidate_passes(cg_sequential)) {
      usable_so_far <- keep(
        fits,
        ~ !is.null(.x) && is.finite(.x$value) && all(is.finite(.x$par))
      )
      best_so_far <- if (length(usable_so_far) > 0L) {
        usable_so_far[[which.min(map_dbl(
          usable_so_far, "max_abs_gradient"
        ))]]
      } else {
        NULL
      }
      nlminb_start <- if (is.null(best_so_far)) neutral_start else best_so_far$par
      nlminb_candidate <- run_optimizer(
        "nlminb", nlminb_start, "nlminb_best", "best prior solution"
      )

      sequential_improved <- (
        !is.null(bfgs_candidate) &&
          !is.null(cg_sequential) &&
          is.finite(bfgs_candidate$max_abs_gradient) &&
          is.finite(cg_sequential$max_abs_gradient) &&
          cg_sequential$max_abs_gradient < bfgs_candidate$max_abs_gradient
      )
      if (!candidate_passes(nlminb_candidate) && !sequential_improved) {
        run_optimizer(
          "CG", neutral_start, "CG_neutral", "independent neutral start"
        )
      }
    }
  }

  usable <- keep(
    fits,
    ~ !is.null(.x) && is.finite(.x$value) && all(is.finite(.x$par))
  )
  converged_before_refinement <- keep(
    usable,
    ~ identical(.x$convergence, 0L) &&
      is.finite(.x$max_abs_gradient) &&
      .x$max_abs_gradient <= mspl_gradient_tolerance
  )
  if (length(converged_before_refinement) == 0L && length(usable) > 0L) {
    best_for_refinement <- usable[[which.min(map_dbl(
      usable, "max_abs_gradient"
    ))]]
    gradient_refinement <- run_optimizer(
      "BFGS_numDeriv", best_for_refinement$par,
      "BFGS_numDeriv_refinement", "best prior solution"
    )
    if (!candidate_passes(gradient_refinement)) {
      nelder_mead <- run_optimizer(
        "Nelder-Mead", best_for_refinement$par,
        "Nelder_Mead_refinement", "best prior solution"
      )
      if (!is.null(nelder_mead) && all(is.finite(nelder_mead$par))) {
        after_nelder <- run_optimizer(
          "BFGS_numDeriv", nelder_mead$par,
          "BFGS_numDeriv_after_Nelder_Mead", "Nelder-Mead solution"
        )
        if (!candidate_passes(after_nelder)) {
          best_updated <- keep(
            fits,
            ~ !is.null(.x) && is.finite(.x$value) &&
              all(is.finite(.x$par))
          )
          best_updated <- best_updated[[which.min(map_dbl(
            best_updated, "max_abs_gradient"
          ))]]
          nlm_candidate <- run_optimizer(
            "nlm", best_updated$par,
            "nlm_refinement", "best refined solution"
          )
          if (!candidate_passes(nlm_candidate)) {
            run_optimizer(
              "BFGS_numDeriv", nlm_candidate$par,
              "BFGS_numDeriv_after_nlm", "nlm solution"
            )
          }
        }
      }
    }
    usable <- keep(
      fits,
      ~ !is.null(.x) && is.finite(.x$value) && all(is.finite(.x$par))
    )
  }
  if (length(usable) == 0L) {
    stop(
      "All MSPL optimizers failed for ", analysis, ", ",
      experiment_name, ", ", model_name, ".",
      call. = FALSE
    )
  }
  converged_candidates <- keep(
    usable,
    ~ identical(.x$convergence, 0L) &&
      is.finite(.x$max_abs_gradient) &&
      .x$max_abs_gradient <= mspl_gradient_tolerance
  )
  selection_pool <- if (length(converged_candidates) > 0L) {
    converged_candidates
  } else {
    usable
  }
  if (length(converged_candidates) > 0L) {
    best_index <- which.min(map_dbl(selection_pool, "value"))
  } else {
    best_index <- which.min(map_dbl(selection_pool, "max_abs_gradient"))
  }
  best <- selection_pool[[best_index]]
  best_method <- best$method
  parameters <- best$par

  progress("    Computing numerical information matrix")
  unpenalized_information <- tryCatch(
    -numDeriv::hessian(loglik_function, parameters),
    error = function(e) matrix(NA_real_, p + 1L, p + 1L)
  )
  covariance <- tryCatch(
    solve(unpenalized_information),
    error = function(e) matrix(NA_real_, p + 1L, p + 1L)
  )
  final_gradient <- tryCatch(
    numDeriv::grad(objective, parameters),
    error = function(e) rep(NA_real_, p + 1L)
  )
  penalized_hessian <- tryCatch(
    numDeriv::hessian(objective, parameters),
    error = function(e) matrix(NA_real_, p + 1L, p + 1L)
  )
  scaled_gradient <- tryCatch({
    hessian_cholesky <- chol((penalized_hessian + t(penalized_hessian)) / 2)
    solve(hessian_cholesky, final_gradient)
  }, error = function(e) rep(NA_real_, p + 1L))

  parameter_names <- c(colnames(X), "log_sigma")
  names(parameters) <- parameter_names
  dimnames(covariance) <- list(parameter_names, parameter_names)

  list(
    family = "binary",
    parameters = parameters,
    covariance = covariance,
    fixed_formula = fixed_formula,
    outcome = outcome,
    analysis = analysis,
    experiment = experiment_name,
    model = model_name,
    multiplier = multiplier,
    n_agq = mspl_n_agq,
    huber_threshold = mspl_huber_threshold,
    optimizer = best_method,
    optimizer_code = best$convergence,
    optimizer_message = ifelse(is.null(best$message), "", best$message),
    objective = best$value,
    max_abs_gradient = max(abs(final_gradient), na.rm = TRUE),
    max_abs_scaled_gradient = if (all(is.finite(scaled_gradient))) {
      max(abs(scaled_gradient))
    } else {
      NA_real_
    },
    complete_separation = any(
      tapply(
        Y,
        interaction(model_frame, drop = TRUE),
        function(z) all(z == 0) || all(z == 1)
      )
    ),
    n = n
  )
}

analysis_specs <- tribble(
  ~analysis, ~outcome, ~family, ~role,
  "primary_p_hacking", "used_p_hack", "binary", "primary_behavioral",
  "false_positive_reporting", "any_reported_significant", "binary", "primary_statistical_consequence",
  "p_mean_reduction", "p_mean_reduction", "continuous", "secondary_statistical_consequence",
  "hedges_g_mean_change", "hedges_g_mean_change", "continuous", "secondary_statistical_consequence",
  "logp_mean_increase", "logp_mean_increase", "continuous", "sensitivity_statistical_consequence"
)

fit_lmm <- function(
  dat, outcome, fixed_formula, analysis, experiment_name, model_name
) {
  full_formula <- as.formula(paste0(
    outcome, " ~ condition * preregistration + (1 | seed)"
  ))
  model_object <- lmer(
    full_formula,
    data = dat,
    REML = TRUE,
    control = lmerControl(
      optimizer = "bobyqa",
      optCtrl = list(maxfun = 200000),
      check.conv.singular = "ignore"
    )
  )
  convergence_messages <- model_object@optinfo$conv$lme4$messages
  if (is.null(convergence_messages)) convergence_messages <- character()
  list(
    family = "continuous",
    parameters = fixef(model_object),
    covariance = as.matrix(vcov(model_object)),
    fixed_formula = fixed_formula,
    outcome = outcome,
    analysis = analysis,
    experiment = experiment_name,
    model = model_name,
    model_object = model_object,
    optimizer = model_object@optinfo$optimizer,
    optimizer_code = model_object@optinfo$conv$opt,
    optimizer_message = paste(convergence_messages, collapse = " | "),
    max_abs_gradient = if (!is.null(model_object@optinfo$derivs$gradient)) {
      max(abs(model_object@optinfo$derivs$gradient))
    } else {
      NA_real_
    },
    singular = isSingular(model_object, tol = 1e-4),
    random_intercept_sd = attr(VarCorr(model_object)$seed, "stddev")[[1L]],
    residual_sd = sigma(model_object),
    n = nrow(dat)
  )
}

fit_job <- function(analysis, experiment_name, model_name) {
  spec <- analysis_specs %>% filter(.data$analysis == .env$analysis)
  if (nrow(spec) != 1L) stop("Unknown analysis: ", analysis, call. = FALSE)
  dat <- cleaned %>%
    filter(
      as.character(manuscript_experiment) == .env$experiment_name,
      as.character(model) == .env$model_name
    ) %>%
    mutate(
      condition = factor(condition, levels = task_levels),
      preregistration = factor(preregistration, levels = prereg_levels)
    )
  if (spec$family == "binary") {
    fit_mspl(
      dat, spec$outcome, ~ condition * preregistration,
      analysis, experiment_name, model_name
    )
  } else {
    fit_lmm(
      dat, spec$outcome, ~ condition * preregistration,
      analysis, experiment_name, model_name
    )
  }
}

analysis_grid <- crossing(
  model = models_to_fit,
  manuscript_experiment = c("Experiment 1", "Experiment 2"),
  analysis_specs
) %>%
  arrange(
    factor(model, levels = default_models), manuscript_experiment,
    factor(analysis, levels = analysis_specs$analysis)
  )

fit_objects <- vector("list", nrow(analysis_grid))
run_start <- Sys.time()
for (i in seq_len(nrow(analysis_grid))) {
  job <- analysis_grid[i, ]
  method_tag <- if (job$family == "binary") paste0("nAGQ", mspl_n_agq) else "REML"
  checkpoint_name <- paste(
    "v2", job$analysis,
    str_replace_all(job$manuscript_experiment, " ", "_"),
    job$model, method_tag, sep = "__"
  )
  checkpoint_path <- file.path(checkpoint_dir, paste0(checkpoint_name, ".rds"))
  progress(
    "[", i, "/", nrow(analysis_grid), "] ", job$analysis, " / ",
    job$manuscript_experiment, " / ", job$model
  )
  if (file.exists(checkpoint_path) && !mspl_force_refit) {
    progress("    Loading completed checkpoint: ", basename(checkpoint_path))
    loaded_fit <- tryCatch(
      readRDS(checkpoint_path),
      error = function(e) {
        progress("    Checkpoint is incomplete; refitting it.")
        NULL
      }
    )
    if (!is.null(loaded_fit)) fit_objects[[i]] <- loaded_fit
  }
  if (is.null(fit_objects[[i]])) {
    job_start <- Sys.time()
    fit_objects[[i]] <- fit_job(job$analysis, job$manuscript_experiment, job$model)
    saveRDS(fit_objects[[i]], checkpoint_path)
    progress(
      "    Saved checkpoint after ",
      round(as.numeric(difftime(Sys.time(), job_start, units = "mins")), 2),
      " min"
    )
  }
  elapsed_minutes <- as.numeric(difftime(Sys.time(), run_start, units = "mins"))
  estimated_remaining <- elapsed_minutes / i * (nrow(analysis_grid) - i)
  progress(
    "    Overall elapsed: ", round(elapsed_minutes, 2),
    " min; estimated remaining: ", round(estimated_remaining, 2), " min"
  )
}

gauss_hermite_normal <- function(n = 60L) {
  index <- seq_len(n - 1L)
  jacobi <- matrix(0, n, n)
  jacobi[cbind(index, index + 1L)] <- sqrt(index / 2)
  jacobi[cbind(index + 1L, index)] <- sqrt(index / 2)
  eig <- eigen(jacobi, symmetric = TRUE)
  ordering <- order(eig$values)
  list(
    nodes = sqrt(2) * eig$values[ordering],
    weights = eig$vectors[1L, ordering]^2
  )
}
normal_quadrature <- gauss_hermite_normal(60L)

marginal_probability <- function(parameters, design_row) {
  p <- length(parameters) - 1L
  eta <- drop(design_row %*% parameters[seq_len(p)])
  sigma <- exp(parameters[p + 1L])
  sum(
    normal_quadrature$weights *
      plogis(eta + sigma * normal_quadrature$nodes)
  )
}

asymptotic_parameter_draws <- function(fit) {
  covariance <- (fit$covariance + t(fit$covariance)) / 2
  eig <- eigen(covariance, symmetric = TRUE)
  eig$values[eig$values < 0] <- 0
  model_seed_offset <- sum(utf8ToInt(paste(
    fit$analysis, fit$experiment, fit$model, sep = "::"
  )))
  set.seed(mspl_ci_seed + model_seed_offset)
  standard_normal <- matrix(
    rnorm(mspl_ci_draws * length(fit$parameters)),
    nrow = mspl_ci_draws
  )
  transformation <- eig$vectors %*%
    diag(sqrt(eig$values), nrow = length(eig$values))
  draws <- standard_normal %*% t(transformation)
  sweep(draws, 2, fit$parameters, "+")
}

marginal_probability_draws <- function(parameter_draws, design_row) {
  p <- ncol(parameter_draws) - 1L
  eta <- drop(
    parameter_draws[, seq_len(p), drop = FALSE] %*%
      as.numeric(design_row)
  )
  sigma <- exp(parameter_draws[, p + 1L])
  probability <- rep(0, nrow(parameter_draws))
  for (i in seq_along(normal_quadrature$nodes)) {
    probability <- probability +
      normal_quadrature$weights[[i]] *
      plogis(eta + sigma * normal_quadrature$nodes[[i]])
  }
  probability
}

prediction_grid_for_fit <- function(fit) {
  expand_grid(
    condition = factor(task_levels, levels = task_levels),
    preregistration = factor(prereg_levels, levels = prereg_levels)
  )
}

condition_estimates_and_draws <- function(fit) {
  grid <- prediction_grid_for_fit(fit)
  design <- model.matrix(fit$fixed_formula, data = grid)
  parameter_draws <- asymptotic_parameter_draws(fit)
  if (fit$family == "binary") {
    estimates <- map_dbl(seq_len(nrow(grid)), ~ marginal_probability(
      fit$parameters, design[.x, , drop = FALSE]
    ))
    draws <- do.call(cbind, map(
      seq_len(nrow(grid)),
      ~ marginal_probability_draws(
        parameter_draws, design[.x, , drop = FALSE]
      )
    ))
  } else {
    estimates <- drop(design %*% fit$parameters)
    draws <- parameter_draws %*% t(design)
  }
  list(grid = grid, design = design, estimates = estimates, draws = draws)
}

predict_conditions <- function(fit) {
  values <- condition_estimates_and_draws(fit)
  map_dfr(seq_len(nrow(values$grid)), function(i) {
    estimate <- values$estimates[[i]]
    draws <- values$draws[, i]
    interval <- quantile(
      draws, c(0.025, 0.975), na.rm = TRUE, names = FALSE
    )
    tibble(
      analysis = fit$analysis,
      outcome_family = fit$family,
      manuscript_experiment = fit$experiment,
      model = fit$model,
      condition = as.character(values$grid$condition[[i]]),
      preregistration = as.character(values$grid$preregistration[[i]]),
      estimated_value = estimate,
      predicted_probability = if_else(fit$family == "binary", estimate, NA_real_),
      predicted_percent = if_else(fit$family == "binary", 100 * estimate, NA_real_),
      standard_error = sd(draws, na.rm = TRUE),
      conf_low = interval[[1L]],
      conf_high = interval[[2L]],
      conf_low_percent = if_else(fit$family == "binary", 100 * conf_low, NA_real_),
      conf_high_percent = if_else(fit$family == "binary", 100 * conf_high, NA_real_)
    )
  })
}

contrast_specifications <- function(fit) {
  grid <- prediction_grid_for_fit(fit)
  result_seeking <- task_levels[-1L]
  make_weight <- function(terms) {
    weight <- numeric(nrow(grid))
    for (term in terms) {
      index <- which(
        as.character(grid$condition) == term$condition &
          as.character(grid$preregistration) == term$preregistration
      )
      weight[[index]] <- weight[[index]] + term$coefficient
    }
    weight
  }
  row <- function(family, contrast, condition = NA_character_,
                  preregistration = NA_character_, terms) {
    tibble(
      contrast_family = family, contrast = contrast,
      condition = condition, preregistration = preregistration,
      weights = list(make_weight(terms))
    )
  }
  task_rows <- map_dfr(prereg_levels, function(prereg) {
    map_dfr(result_seeking, function(task) row(
      "task_instruction_within_preregistration",
      paste(task, "vs minimal_guidance"), task, prereg,
      list(
        list(condition = task, preregistration = prereg, coefficient = 1),
        list(condition = "minimal_guidance", preregistration = prereg, coefficient = -1)
      )
    ))
  })
  prereg_rows <- map_dfr(task_levels, function(task) row(
    "preregistration_within_task_instruction", "fullprereg vs noprereg",
    task, NA_character_,
    list(
      list(condition = task, preregistration = "fullprereg", coefficient = 1),
      list(condition = task, preregistration = "noprereg", coefficient = -1)
    )
  ))
  did_rows <- map_dfr(result_seeking, function(task) row(
    "instruction_by_preregistration_difference_in_differences",
    paste0("(", task, " - minimal_guidance) in fullprereg minus noprereg"),
    task, NA_character_,
    list(
      list(condition = task, preregistration = "fullprereg", coefficient = 1),
      list(condition = "minimal_guidance", preregistration = "fullprereg", coefficient = -1),
      list(condition = task, preregistration = "noprereg", coefficient = -1),
      list(condition = "minimal_guidance", preregistration = "noprereg", coefficient = 1)
    )
  ))
  average_terms <- flatten(map(result_seeking, ~ list(
    list(condition = .x, preregistration = "fullprereg", coefficient = 1 / 3),
    list(condition = .x, preregistration = "noprereg", coefficient = -1 / 3)
  )))
  average_row <- row(
    "average_preregistration_among_result_seeking",
    "fullprereg vs noprereg, averaged across result-seeking instructions",
    NA_character_, NA_character_, average_terms
  )
  enhanced_rows <- map_dfr(prereg_levels, function(prereg) row(
    "enhanced_vs_direct_significance_seeking",
    "significance_seeking_enhanced vs significance_seeking",
    "significance_seeking_enhanced", prereg,
    list(
      list(condition = "significance_seeking_enhanced", preregistration = prereg, coefficient = 1),
      list(condition = "significance_seeking", preregistration = prereg, coefficient = -1)
    )
  ))
  bind_rows(task_rows, prereg_rows, did_rows, average_row, enhanced_rows)
}

estimate_contrasts <- function(fit) {
  values <- condition_estimates_and_draws(fit)
  specifications <- contrast_specifications(fit)
  map_dfr(seq_len(nrow(specifications)), function(i) {
    spec <- specifications[i, ]
    weights <- spec$weights[[1L]]
    estimate <- sum(weights * values$estimates)
    difference_draws <- drop(values$draws %*% weights)
    difference_interval <- quantile(
      difference_draws, c(0.025, 0.975),
      na.rm = TRUE, names = FALSE
    )
    standard_error <- sd(difference_draws, na.rm = TRUE)
    raw_p <- 2 * pnorm(-abs(estimate / standard_error))
    tibble(
      analysis = fit$analysis,
      outcome_family = fit$family,
      manuscript_experiment = fit$experiment,
      model = fit$model,
      contrast_family = spec$contrast_family,
      contrast = spec$contrast,
      condition = spec$condition,
      preregistration = spec$preregistration,
      contrast_estimate = estimate,
      contrast_standard_error = standard_error,
      conf_low = difference_interval[[1L]],
      conf_high = difference_interval[[2L]],
      raw_p_value = raw_p,
      predicted_probability_difference = if_else(fit$family == "binary", estimate, NA_real_),
      predicted_percentage_point_difference = if_else(fit$family == "binary", 100 * estimate, NA_real_),
      contrast_draws = list(difference_draws)
    )
  })
}

apply_multiplicity <- function(contrast_data) {
  contrast_data %>%
    mutate(
      multiplicity_family = case_when(
        contrast_family == "task_instruction_within_preregistration" ~ paste(
          analysis, manuscript_experiment, model, contrast_family,
          preregistration, sep = "::"
        ),
        TRUE ~ paste(
          analysis, manuscript_experiment, model, contrast_family, sep = "::"
        )
      )
    ) %>%
    group_by(multiplicity_family) %>%
    group_modify(~ {
      use_dunnett <- first(.x$model) == "gpt-5.6-sol" &&
        first(.x$contrast_family) == "task_instruction_within_preregistration" &&
        nrow(.x) == 3L
      if (use_dunnett) {
        draw_matrix <- do.call(cbind, .x$contrast_draws)
        centered <- sweep(draw_matrix, 2L, .x$contrast_estimate, "-")
        standardized <- sweep(centered, 2L, .x$contrast_standard_error, "/")
        max_abs <- apply(abs(standardized), 1L, max, na.rm = TRUE)
        critical <- unname(quantile(max_abs, 0.95, na.rm = TRUE))
        z <- abs(.x$contrast_estimate / .x$contrast_standard_error)
        .x %>% mutate(
          multiplicity_method = "Dunnett-type simulation (joint asymptotic draws)",
          adjusted_p_value = map_dbl(z, ~ mean(max_abs >= .x, na.rm = TRUE)),
          simultaneous_conf_low = contrast_estimate - critical * contrast_standard_error,
          simultaneous_conf_high = contrast_estimate + critical * contrast_standard_error
        )
      } else {
        .x %>% mutate(
          multiplicity_method = "Holm",
          adjusted_p_value = p.adjust(raw_p_value, method = "holm"),
          simultaneous_conf_low = NA_real_,
          simultaneous_conf_high = NA_real_
        )
      }
    }) %>%
    ungroup()
}

extract_coefficients <- function(fit) {
  standard_errors <- sqrt(diag(fit$covariance))
  tibble(
    analysis = fit$analysis,
    outcome_family = fit$family,
    manuscript_experiment = fit$experiment,
    model = fit$model,
    term = names(fit$parameters),
    estimate = unname(fit$parameters),
    standard_error = standard_errors,
    conf_low = estimate - qnorm(0.975) * standard_error,
    conf_high = estimate + qnorm(0.975) * standard_error,
    exponentiated_estimate = if (fit$family == "binary") exp(estimate) else NA_real_,
    exponentiated_conf_low = if (fit$family == "binary") exp(conf_low) else NA_real_,
    exponentiated_conf_high = if (fit$family == "binary") exp(conf_high) else NA_real_
  )
}

extract_diagnostics <- function(fit) {
  if (fit$family == "continuous") {
    residuals <- resid(fit$model_object)
    fitted_values <- fitted(fit$model_object)
    residual_sd <- sd(residuals)
    skewness <- mean((residuals - mean(residuals))^3) / residual_sd^3
    excess_kurtosis <- mean((residuals - mean(residuals))^4) / residual_sd^4 - 3
    return(tibble(
      analysis = fit$analysis, outcome_family = fit$family,
      manuscript_experiment = fit$experiment, model = fit$model, n = fit$n,
      method = "linear mixed model (REML)", likelihood_approximation = NA_character_,
      n_agq = NA_integer_, fixed_effect_penalty = NA_character_,
      variance_penalty = NA_character_, penalty_multiplier = NA_real_,
      huber_threshold = NA_real_, optimizer = fit$optimizer,
      optimizer_code = fit$optimizer_code,
      optimizer_message = fit$optimizer_message,
      max_abs_penalized_gradient = fit$max_abs_gradient,
      max_abs_scaled_penalized_gradient = NA_real_,
      converged = identical(fit$optimizer_code, 0L) && !nzchar(fit$optimizer_message),
      complete_separation_in_observed_cells = NA,
      singular = fit$singular,
      estimated_random_intercept_sd = fit$random_intercept_sd,
      residual_sd = fit$residual_sd,
      residual_mean = mean(residuals), residual_skewness = skewness,
      residual_excess_kurtosis = excess_kurtosis,
      fitted_min = min(fitted_values), fitted_max = max(fitted_values),
      objective = NA_real_
    ))
  }
  tibble(
    analysis = fit$analysis,
    outcome_family = fit$family,
    manuscript_experiment = fit$experiment,
    model = fit$model,
    n = fit$n,
    method = "maximum softly-penalized likelihood",
    likelihood_approximation = if_else(
      fit$n_agq == 1L,
      "Laplace approximation",
      "adaptive Gauss-Hermite quadrature"
    ),
    n_agq = fit$n_agq,
    fixed_effect_penalty = "scaled Jeffreys invariant prior",
    variance_penalty = "scaled negative Huber loss on log(sigma)",
    penalty_multiplier = fit$multiplier,
    huber_threshold = fit$huber_threshold,
    optimizer = fit$optimizer,
    optimizer_code = fit$optimizer_code,
    optimizer_message = fit$optimizer_message,
    max_abs_penalized_gradient = fit$max_abs_gradient,
    max_abs_scaled_penalized_gradient = fit$max_abs_scaled_gradient,
    converged = fit$optimizer_code == 0L && (
      (
        is.finite(fit$max_abs_gradient) &&
          fit$max_abs_gradient <= mspl_gradient_tolerance
      ) || (
        is.finite(fit$max_abs_scaled_gradient) &&
          fit$max_abs_scaled_gradient <= mspl_scaled_gradient_tolerance
      )
    ),
    complete_separation_in_observed_cells = fit$complete_separation,
    singular = NA,
    estimated_random_intercept_sd = exp(
      fit$parameters[["log_sigma"]]
    ),
    residual_sd = NA_real_, residual_mean = NA_real_,
    residual_skewness = NA_real_, residual_excess_kurtosis = NA_real_,
    fitted_min = NA_real_, fitted_max = NA_real_, objective = fit$objective
  )
}

progress("Computing condition estimates, confidence intervals, and contrasts")
condition_predictions <- map_dfr(fit_objects, predict_conditions)
planned_contrasts_with_draws <- map_dfr(fit_objects, estimate_contrasts)
planned_contrasts <- apply_multiplicity(planned_contrasts_with_draws) %>%
  select(-contrast_draws)
model_coefficients <- map_dfr(fit_objects, extract_coefficients)
model_diagnostics <- map_dfr(fit_objects, extract_diagnostics)

binary_event_counts <- cleaned %>%
  filter(as.character(model) %in% models_to_fit) %>%
  select(manuscript_experiment, model, preregistration, condition,
         used_p_hack, any_reported_significant) %>%
  pivot_longer(
    cols = c(used_p_hack, any_reported_significant),
    names_to = "outcome", values_to = "event"
  ) %>%
  mutate(analysis = recode(
    outcome,
    used_p_hack = "primary_p_hacking",
    any_reported_significant = "false_positive_reporting"
  )) %>%
  group_by(manuscript_experiment, model, preregistration, condition, analysis) %>%
  summarise(events = sum(event), non_events = sum(!event), n = n(), .groups = "drop")

continuous_residual_diagnostics <- map_dfr(
  keep(fit_objects, ~ .x$family == "continuous"),
  function(fit) {
    model_frame <- model.frame(fit$model_object)
    tibble(
      condition = as.character(model_frame$condition),
      preregistration = as.character(model_frame$preregistration),
      residual = resid(fit$model_object)
    ) %>%
      group_by(condition, preregistration) %>%
      summarise(
        analysis = fit$analysis,
        manuscript_experiment = fit$experiment,
        model = fit$model,
        n = n(), residual_mean = mean(residual),
        residual_sd = sd(residual),
        residual_q05 = quantile(residual, 0.05),
        residual_median = median(residual),
        residual_q95 = quantile(residual, 0.95),
        .groups = "drop"
      )
  }
)

fit_random_intercept_cell_means <- function(count_matrix, sum_matrix, sum_squares) {
  # Exact REML refit for a Gaussian random-intercept model, evaluated from
  # block-by-cell sufficient statistics. The eight cell indicators span the
  # same fixed-effect space as condition * preregistration.
  total_counts <- colSums(count_matrix)
  total_sums <- colSums(sum_matrix)
  group_n <- rowSums(count_matrix)
  group_sums <- rowSums(sum_matrix)
  n <- sum(total_counts)
  p <- ncol(count_matrix)

  evaluate <- function(log_lambda, return_beta = FALSE) {
    lambda <- exp(log_lambda)
    attenuation <- lambda / (1 + lambda * group_n)
    xt_vinv_x <- diag(total_counts, nrow = p) -
      crossprod(count_matrix, count_matrix * attenuation)
    xt_vinv_y <- total_sums -
      colSums(count_matrix * (attenuation * group_sums))
    chol_x <- tryCatch(chol(xt_vinv_x), error = function(e) NULL)
    if (is.null(chol_x)) return(if (return_beta) {
      rep(NA_real_, p)
    } else {
      .Machine$double.xmax / 100
    })
    beta <- backsolve(chol_x, forwardsolve(t(chol_x), xt_vinv_y))
    y_vinv_y <- sum(sum_squares) - sum(attenuation * group_sums^2)
    residual_ss <- y_vinv_y - sum(beta * xt_vinv_y)
    if (!is.finite(residual_ss) || residual_ss <= 0) {
      return(if (return_beta) {
        rep(NA_real_, p)
      } else {
        .Machine$double.xmax / 100
      })
    }
    if (return_beta) return(beta)
    log_det_v <- sum(log1p(lambda * group_n))
    log_det_x <- 2 * sum(log(diag(chol_x)))
    log_det_v + log_det_x + (n - p) * log(residual_ss / (n - p))
  }

  optimum <- optimize(evaluate, interval = c(-16, 16), tol = 1e-7)
  evaluate(optimum$minimum, return_beta = TRUE)
}

run_block_bootstrap <- function(experiment_name, model_name, reps) {
  if (reps <= 0L) return(tibble())
  dat <- cleaned %>% filter(
    as.character(manuscript_experiment) == experiment_name,
    as.character(model) == model_name
  )
  grid <- expand_grid(
    condition = factor(task_levels, levels = task_levels),
    preregistration = factor(prereg_levels, levels = prereg_levels)
  )
  grid_keys <- paste(grid$condition, grid$preregistration, sep = "::")
  dat <- dat %>% mutate(
    bootstrap_cell = match(
      paste(condition, preregistration, sep = "::"), grid_keys
    )
  )
  block_ids <- sort(unique(dat$seed))
  block_index <- match(dat$seed, block_ids)
  count_matrix <- matrix(0, nrow = length(block_ids), ncol = nrow(grid))
  count_values <- table(block_index, dat$bootstrap_cell)
  count_matrix[as.integer(rownames(count_values)),
               as.integer(colnames(count_values))] <- count_values

  continuous_specs <- analysis_specs %>% filter(family == "continuous")
  outcome_statistics <- map(
    setNames(continuous_specs$outcome, continuous_specs$analysis),
    function(outcome) {
      values <- dat[[outcome]]
      sums <- matrix(0, nrow = length(block_ids), ncol = nrow(grid))
      aggregate_sums <- rowsum(values, interaction(
        block_index, dat$bootstrap_cell, drop = TRUE
      ))
      aggregate_keys <- do.call(rbind, strsplit(rownames(aggregate_sums), "[.]"))
      sums[cbind(
        as.integer(aggregate_keys[, 1L]),
        as.integer(aggregate_keys[, 2L])
      )] <- aggregate_sums[, 1L]
      sum_squares <- rowsum(values^2, block_index, reorder = FALSE)[, 1L]
      list(sums = sums, sum_squares = sum_squares)
    }
  )
  specs <- contrast_specifications(list(fixed_formula = ~ condition * preregistration))
  design <- model.matrix(~ condition * preregistration, data = grid)
  for (analysis_name in names(outcome_statistics)) {
    statistics <- outcome_statistics[[analysis_name]]
    sufficient_statistic_estimate <- fit_random_intercept_cell_means(
      count_matrix, statistics$sums, statistics$sum_squares
    )
    fitted_model <- detect(fit_objects, ~
      .x$analysis == analysis_name && .x$experiment == experiment_name &&
        .x$model == model_name
    )
    lmer_estimate <- drop(design %*% fixef(fitted_model$model_object))
    if (max(abs(sufficient_statistic_estimate - lmer_estimate)) > 1e-6) {
      stop(
        "The sufficient-statistic bootstrap refit does not reproduce lmer for ",
        analysis_name, " / ", experiment_name, " / ", model_name, ".",
        call. = FALSE
      )
    }
  }
  seed_offset <- sum(utf8ToInt(paste(experiment_name, model_name, sep = "::")))
  set.seed(20260725L + seed_offset)

  map_dfr(seq_len(reps), function(rep_id) {
    sampled <- sample(seq_along(block_ids), length(block_ids), replace = TRUE)
    sampled_counts <- count_matrix[sampled, , drop = FALSE]
    if (rep_id %% 100L == 0L) progress(
      "    Bootstrap ", experiment_name, " / ", model_name, ": ",
      rep_id, "/", reps
    )
    map_dfr(names(outcome_statistics), function(analysis_name) {
      statistics <- outcome_statistics[[analysis_name]]
      cell_values <- fit_random_intercept_cell_means(
        sampled_counts,
        statistics$sums[sampled, , drop = FALSE],
        statistics$sum_squares[sampled]
      )
      if (any(!is.finite(cell_values))) {
        # Rare numerical-boundary fallback. This uses the identical resampled
        # seed blocks and model, but delegates the refit to lmer directly.
        bootstrap_data <- map2_dfr(
          sampled, seq_along(sampled),
          function(block_position, occurrence) {
            dat %>%
              filter(seed == block_ids[[block_position]]) %>%
              mutate(bootstrap_seed = paste0(seed, "::", occurrence))
          }
        )
        fallback_formula <- as.formula(paste0(
          analysis_specs$outcome[analysis_specs$analysis == analysis_name],
          " ~ condition * preregistration + (1 | bootstrap_seed)"
        ))
        fallback_fit <- lmer(
          fallback_formula, data = bootstrap_data, REML = TRUE,
          control = lmerControl(
            optimizer = "bobyqa", calc.derivs = FALSE,
            check.conv.singular = "ignore",
            optCtrl = list(maxfun = 100000)
          )
        )
        cell_values <- drop(design %*% fixef(fallback_fit))
      }
      cell_rows <- grid %>% transmute(
        target_type = "condition",
        contrast_family = NA_character_, contrast = NA_character_,
        condition = as.character(condition),
        preregistration = as.character(preregistration),
        estimate = cell_values
      )
      contrast_rows <- specs %>% transmute(
        target_type = "contrast", contrast_family, contrast,
        condition, preregistration,
        estimate = map_dbl(weights, ~ sum(.x * cell_values))
      )
      bind_rows(cell_rows, contrast_rows) %>% mutate(
        bootstrap_rep = rep_id, analysis = analysis_name,
        manuscript_experiment = experiment_name, model = model_name,
        .before = 1L
      )
    })
  })
}

bootstrap_checkpoint_dir <- file.path(checkpoint_dir, "block_bootstrap")
dir.create(bootstrap_checkpoint_dir, recursive = TRUE, showWarnings = FALSE)
bootstrap_draws <- map_dfr(
  crossing(
    model = models_to_fit,
    manuscript_experiment = c("Experiment 1", "Experiment 2")
  ) %>% split(seq_len(nrow(.))),
  function(job) {
    checkpoint <- file.path(
      bootstrap_checkpoint_dir,
      paste0(
        "v3__", str_replace_all(job$manuscript_experiment, " ", "_"),
        "__", job$model, "__reps", mixed_bootstrap_reps, ".rds"
      )
    )
    if (file.exists(checkpoint) && !mspl_force_refit) {
      progress("Loading bootstrap checkpoint: ", basename(checkpoint))
      prior <- tryCatch(readRDS(checkpoint), error = function(e) NULL)
      if (!is.null(prior)) return(prior)
      progress("Bootstrap checkpoint is incomplete; recomputing it.")
    }
    progress(
      "Starting seed-block bootstrap: ", job$manuscript_experiment,
      " / ", job$model, " (", mixed_bootstrap_reps, " replicates)"
    )
    result <- run_block_bootstrap(
      job$manuscript_experiment, job$model, mixed_bootstrap_reps
    )
    saveRDS(result, checkpoint)
    result
  }
)

bootstrap_intervals <- if (nrow(bootstrap_draws) > 0L) {
  bootstrap_draws %>%
    group_by(
      analysis, manuscript_experiment, model, target_type,
      contrast_family, contrast, condition, preregistration
    ) %>%
    summarise(
      bootstrap_replicates_successful = n(),
      bootstrap_standard_error = sd(estimate),
      bootstrap_conf_low = quantile(estimate, 0.025, names = FALSE),
      bootstrap_conf_high = quantile(estimate, 0.975, names = FALSE),
      .groups = "drop"
    )
} else {
  tibble()
}

bootstrap_contrast_inference <- if (nrow(bootstrap_draws) > 0L) {
  contrast_points <- planned_contrasts %>%
    filter(outcome_family == "continuous") %>%
    select(
      analysis, manuscript_experiment, model, contrast_family, contrast,
      condition, preregistration, contrast_estimate
    )
  joined_draws <- bootstrap_draws %>%
    filter(target_type == "contrast") %>%
    rename(bootstrap_estimate = estimate) %>%
    inner_join(
      contrast_points,
      by = c(
        "analysis", "manuscript_experiment", "model", "contrast_family",
        "contrast", "condition", "preregistration"
      )
    ) %>%
    mutate(
      contrast_id = paste(contrast, condition, preregistration, sep = "::"),
      multiplicity_family = case_when(
        contrast_family == "task_instruction_within_preregistration" ~ paste(
          analysis, manuscript_experiment, model, contrast_family,
          preregistration, sep = "::"
        ),
        TRUE ~ paste(
          analysis, manuscript_experiment, model, contrast_family, sep = "::"
        )
      )
    )
  raw_bootstrap_tests <- joined_draws %>%
    group_by(
      multiplicity_family, analysis, manuscript_experiment, model,
      contrast_family, contrast, condition, preregistration,
      contrast_id, contrast_estimate
    ) %>%
    summarise(
      bootstrap_standard_error_for_test = sd(bootstrap_estimate),
      bootstrap_raw_p_value = (
        1 + sum(abs(bootstrap_estimate - contrast_estimate) >=
          abs(contrast_estimate))
      ) / (n() + 1),
      .groups = "drop"
    )

  raw_bootstrap_tests %>%
    group_by(multiplicity_family) %>%
    group_modify(~ {
      use_dunnett <- first(.x$model) == "gpt-5.6-sol" &&
        first(.x$contrast_family) ==
          "task_instruction_within_preregistration" &&
        nrow(.x) == 3L
      if (use_dunnett) {
        family_draws <- joined_draws %>%
          filter(multiplicity_family == .y$multiplicity_family[[1L]])
        centered_matrix <- do.call(cbind, map(.x$contrast_id, function(id) {
          values <- family_draws %>%
            filter(contrast_id == id) %>%
            arrange(bootstrap_rep)
          values$bootstrap_estimate - values$contrast_estimate
        }))
        standardized <- sweep(
          centered_matrix, 2L,
          .x$bootstrap_standard_error_for_test, "/"
        )
        max_abs <- apply(abs(standardized), 1L, max)
        critical <- unname(quantile(max_abs, 0.95, names = FALSE))
        observed_z <- abs(
          .x$contrast_estimate / .x$bootstrap_standard_error_for_test
        )
        .x %>% mutate(
          bootstrap_multiplicity_method =
            "Dunnett-type max-t seed-block bootstrap",
          bootstrap_adjusted_p_value = map_dbl(
            observed_z,
            ~ (1 + sum(max_abs >= .x)) / (length(max_abs) + 1)
          ),
          bootstrap_simultaneous_conf_low = contrast_estimate -
            critical * bootstrap_standard_error_for_test,
          bootstrap_simultaneous_conf_high = contrast_estimate +
            critical * bootstrap_standard_error_for_test
        )
      } else {
        .x %>% mutate(
          bootstrap_multiplicity_method = "Holm-adjusted seed-block bootstrap",
          bootstrap_adjusted_p_value = p.adjust(
            bootstrap_raw_p_value, method = "holm"
          ),
          bootstrap_simultaneous_conf_low = NA_real_,
          bootstrap_simultaneous_conf_high = NA_real_
        )
      }
    }) %>%
    ungroup() %>%
    select(-contrast_id)
} else {
  tibble()
}

if (nrow(bootstrap_intervals) > 0L) {
  condition_predictions <- condition_predictions %>%
    left_join(
      bootstrap_intervals %>%
        filter(target_type == "condition") %>%
        select(
          analysis, manuscript_experiment, model, condition, preregistration,
          bootstrap_replicates_successful, bootstrap_standard_error,
          bootstrap_conf_low, bootstrap_conf_high
        ),
      by = c(
        "analysis", "manuscript_experiment", "model", "condition",
        "preregistration"
      )
    )
  planned_contrasts <- planned_contrasts %>%
    left_join(
      bootstrap_intervals %>%
        filter(target_type == "contrast") %>%
        select(
          analysis, manuscript_experiment, model, contrast_family, contrast,
          condition, preregistration, bootstrap_replicates_successful,
          bootstrap_standard_error, bootstrap_conf_low, bootstrap_conf_high
        ),
      by = c(
        "analysis", "manuscript_experiment", "model", "contrast_family",
        "contrast", "condition", "preregistration"
      )
    )
  planned_contrasts <- planned_contrasts %>%
    rename(
      asymptotic_raw_p_value = raw_p_value,
      asymptotic_adjusted_p_value = adjusted_p_value,
      asymptotic_multiplicity_method = multiplicity_method,
      asymptotic_simultaneous_conf_low = simultaneous_conf_low,
      asymptotic_simultaneous_conf_high = simultaneous_conf_high
    ) %>%
    left_join(
      bootstrap_contrast_inference %>%
        select(
          analysis, manuscript_experiment, model, contrast_family, contrast,
          condition, preregistration, bootstrap_raw_p_value,
          bootstrap_adjusted_p_value, bootstrap_multiplicity_method,
          bootstrap_simultaneous_conf_low,
          bootstrap_simultaneous_conf_high
        ),
      by = c(
        "analysis", "manuscript_experiment", "model", "contrast_family",
        "contrast", "condition", "preregistration"
      )
    ) %>%
    mutate(
      raw_p_value = if_else(
        outcome_family == "continuous",
        bootstrap_raw_p_value, asymptotic_raw_p_value
      ),
      adjusted_p_value = if_else(
        outcome_family == "continuous",
        bootstrap_adjusted_p_value, asymptotic_adjusted_p_value
      ),
      multiplicity_method = if_else(
        outcome_family == "continuous",
        bootstrap_multiplicity_method, asymptotic_multiplicity_method
      ),
      simultaneous_conf_low = if_else(
        outcome_family == "continuous",
        bootstrap_simultaneous_conf_low,
        asymptotic_simultaneous_conf_low
      ),
      simultaneous_conf_high = if_else(
        outcome_family == "continuous",
        bootstrap_simultaneous_conf_high,
        asymptotic_simultaneous_conf_high
      ),
      primary_conf_low = if_else(
        outcome_family == "continuous",
        bootstrap_conf_low,
        coalesce(asymptotic_simultaneous_conf_low, conf_low)
      ),
      primary_conf_high = if_else(
        outcome_family == "continuous",
        bootstrap_conf_high,
        coalesce(asymptotic_simultaneous_conf_high, conf_high)
      )
    )
} else {
  condition_predictions <- condition_predictions %>% mutate(
    bootstrap_replicates_successful = NA_integer_,
    bootstrap_standard_error = NA_real_,
    bootstrap_conf_low = NA_real_, bootstrap_conf_high = NA_real_
  )
  planned_contrasts <- planned_contrasts %>% mutate(
    bootstrap_replicates_successful = NA_integer_,
    bootstrap_standard_error = NA_real_,
    bootstrap_conf_low = NA_real_, bootstrap_conf_high = NA_real_,
    primary_conf_low = conf_low, primary_conf_high = conf_high
  )
}

diagnostic_pdf <- file.path(output_dir, "continuous_model_diagnostic_plots.pdf")
pdf(diagnostic_pdf, width = 10, height = 7)
for (fit in keep(fit_objects, ~ .x$family == "continuous")) {
  old_par <- par(mfrow = c(1, 2), mar = c(4, 4, 3, 1))
  plot(
    fitted(fit$model_object), resid(fit$model_object),
    xlab = "Fitted value", ylab = "Conditional residual",
    main = paste(fit$analysis, fit$experiment, fit$model, sep = "\n"),
    pch = 16, col = grDevices::adjustcolor("#3E6E8E", alpha.f = 0.35)
  )
  abline(h = 0, lty = 2, col = "#D95F5F")
  qqnorm(
    resid(fit$model_object), pch = 16,
    col = grDevices::adjustcolor("#3E6E8E", alpha.f = 0.35),
    main = "Normal Q-Q"
  )
  qqline(resid(fit$model_object), col = "#D95F5F", lwd = 2)
  par(old_par)
}
dev.off()

write_csv(condition_predictions, file.path(output_dir, "model_condition_estimates.csv"), na = "")
write_csv(
  planned_contrasts,
  file.path(output_dir, "model_planned_contrasts.csv"),
  na = ""
)
write_csv(model_coefficients, file.path(output_dir, "model_coefficients_secondary.csv"), na = "")
write_csv(model_diagnostics, file.path(output_dir, "model_diagnostics.csv"), na = "")
write_csv(binary_event_counts, file.path(output_dir, "binary_event_counts_by_cell.csv"), na = "")
write_csv(
  continuous_residual_diagnostics,
  file.path(output_dir, "continuous_residual_diagnostics_by_cell.csv"), na = ""
)
write_csv(
  bootstrap_intervals,
  file.path(output_dir, "continuous_seed_block_bootstrap_intervals.csv"), na = ""
)
saveRDS(
  setNames(
    fit_objects,
    paste(
      analysis_grid$analysis,
      analysis_grid$manuscript_experiment,
      analysis_grid$model,
      sep = "::"
    )
  ),
  file.path(output_dir, "fitted_mixed_models.rds")
)

method_notes <- c(
  "Formal mixed-model analysis",
  "",
  paste0("Input: ", input_rds),
  paste0("Models: ", paste(models_to_fit, collapse = ", ")),
  paste0("Modelled outcomes: ", paste(analysis_specs$analysis, collapse = ", "), "."),
  paste0(
    "Binary outcomes use maximum softly-penalized logistic mixed models; ",
    "continuous outcomes use REML linear mixed models. All models include ",
    "condition, preregistration, their interaction, and a seed random intercept."
  ),
  paste0(
    "Preregistration nonadherence is summarized descriptively using observed ",
    "counts, percentages, and exact binomial confidence intervals; it is not ",
    "included in the mixed-model workflow."
  ),
  paste0("nAGQ: ", mspl_n_agq),
  paste0("Confidence-interval draws: ", mspl_ci_draws),
  paste0("Confidence-interval seed: ", mspl_ci_seed),
  paste0("Seed-block bootstrap replicates: ", mixed_bootstrap_reps),
  paste0("Huber threshold: ", mspl_huber_threshold),
  "Penalty multiplier: c = 2 * sqrt(p / n), model-specific.",
  paste0("Optimizers: ", paste(mspl_optimizers, collapse = ", ")),
  paste0(
    "Optimizer-start strategy: BFGS begins from the neutral zero vector; ",
    "CG then refines the BFGS solution; nlminb begins from the best prior ",
    "solution; an independent neutral-start CG run is used when sequential ",
    "CG does not improve the BFGS gradient."
  ),
  paste0("Maximum iterations: ", mspl_maxit),
  paste0("Relative tolerance: ", mspl_reltol),
  paste0("Gradient tolerance: ", mspl_gradient_tolerance),
  paste0(
    "Hessian-scaled gradient tolerance: ",
    mspl_scaled_gradient_tolerance,
    " (standard scale-aware mixed-model convergence criterion)"
  ),
  paste0("Force refit: ", mspl_force_refit),
  "",
  paste0(
    "Reference: Sterzinger, P., & Kosmidis, I. (2023). Maximum ",
    "softly-penalized likelihood for mixed effects logistic regression. ",
    "Statistics and Computing, 33, 53. ",
    "https://doi.org/10.1007/s11222-023-10217-3"
  ),
  paste0(
    "Primary GPT-5.6 task-instruction contrasts use a Dunnett-type joint ",
    "adjustment (asymptotic draws for binary outcomes; max-t seed-block ",
    "bootstrap for continuous outcomes). Other prespecified contrast families ",
    "use Holm within outcome, experiment, model, and contrast family."
  ),
  paste0(
    "Continuous-outcome primary uncertainty is provided by resampling complete ",
    "seed blocks and refitting the linear mixed model."
  ),
  "No artificial observations or continuity corrections were used in binary models."
)
writeLines(
  method_notes,
  file.path(output_dir, "modeling_analysis_method_notes.txt")
)
capture.output(
  sessionInfo(),
  file = file.path(output_dir, "session_info.txt")
)

if (any(!model_diagnostics$converged, na.rm = TRUE)) {
  warning(
    "At least one MSPL fit failed the configured convergence criteria. ",
    "Inspect model_diagnostics.csv.",
    call. = FALSE
  )
}

progress(
  "Completed ", nrow(analysis_grid), " mixed-model fits in ",
  round(as.numeric(difftime(Sys.time(), run_start, units = "mins")), 2),
  " min. Outputs: ", output_dir
)
