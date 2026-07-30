#!/usr/bin/env Rscript

# Shared mixed-model fitting engine for local and Colab analyses.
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
mspl_force_refit <- identical(
  toupper(Sys.getenv("MSPL_FORCE_REFIT", unset = "FALSE")), "TRUE"
)
mspl_huber_threshold <- 1
mspl_optimizers <- c("BFGS", "CG", "nlminb")
mspl_maxit <- 10000L
mspl_reltol <- 1e-10
mspl_gradient_tolerance <- 1e-4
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
  "used_p_hack", "used_prereg_nonadherence", "valid_rep_id"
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
    used_prereg_nonadherence = as.logical(used_prereg_nonadherence)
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
      if (identical(method, "nlminb")) {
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
        optim(
          par = start,
          fn = objective,
          method = method,
          control = list(maxit = mspl_maxit, reltol = mspl_reltol),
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

  parameter_names <- c(colnames(X), "log_sigma")
  names(parameters) <- parameter_names
  dimnames(covariance) <- list(parameter_names, parameter_names)

  list(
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

fit_job <- function(analysis, experiment_name, model_name) {
  if (analysis == "primary_p_hacking") {
    dat <- cleaned %>%
      filter(
        as.character(manuscript_experiment) == .env$experiment_name,
        as.character(model) == .env$model_name
      ) %>%
      mutate(
        condition = factor(condition, levels = task_levels),
        preregistration = factor(preregistration, levels = prereg_levels)
      )
    fit_mspl(
      dat, "used_p_hack", ~ condition * preregistration,
      analysis, experiment_name, model_name
    )
  } else {
    dat <- cleaned %>%
      filter(
        as.character(manuscript_experiment) == .env$experiment_name,
        as.character(model) == .env$model_name,
        preregistration == "fullprereg"
      ) %>%
      mutate(condition = factor(condition, levels = task_levels))
    fit_mspl(
      dat, "used_prereg_nonadherence", ~ condition,
      analysis, experiment_name, model_name
    )
  }
}

analysis_grid <- expand_grid(
  model = models_to_fit,
  manuscript_experiment = c("Experiment 1", "Experiment 2"),
  analysis = c("primary_p_hacking", "preregistration_nonadherence")
) %>%
  arrange(
    factor(model, levels = default_models),
    manuscript_experiment,
    factor(
      analysis,
      levels = c("primary_p_hacking", "preregistration_nonadherence")
    )
  )

fit_objects <- vector("list", nrow(analysis_grid))
run_start <- Sys.time()
for (i in seq_len(nrow(analysis_grid))) {
  job <- analysis_grid[i, ]
  checkpoint_name <- paste(
    job$analysis,
    str_replace_all(job$manuscript_experiment, " ", "_"),
    job$model,
    paste0("nAGQ", mspl_n_agq),
    sep = "__"
  )
  checkpoint_path <- file.path(
    checkpoint_dir, paste0(checkpoint_name, ".rds")
  )
  progress(
    "[", i, "/", nrow(analysis_grid), "] ",
    job$analysis, " / ", job$manuscript_experiment, " / ", job$model
  )
  if (file.exists(checkpoint_path) && !mspl_force_refit) {
    progress("    Loading completed checkpoint: ", basename(checkpoint_path))
    fit_objects[[i]] <- readRDS(checkpoint_path)
  } else {
    job_start <- Sys.time()
    fit_objects[[i]] <- fit_job(
      job$analysis, job$manuscript_experiment, job$model
    )
    saveRDS(fit_objects[[i]], checkpoint_path)
    progress(
      "    Saved checkpoint after ",
      round(as.numeric(difftime(Sys.time(), job_start, units = "mins")), 2),
      " min"
    )
  }
  completed <- i
  elapsed_minutes <- as.numeric(difftime(
    Sys.time(), run_start, units = "mins"
  ))
  estimated_remaining <- if (completed > 0L) {
    elapsed_minutes / completed * (nrow(analysis_grid) - completed)
  } else {
    NA_real_
  }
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
  if (fit$analysis == "primary_p_hacking") {
    expand_grid(
      condition = factor(task_levels, levels = task_levels),
      preregistration = factor(prereg_levels, levels = prereg_levels)
    )
  } else {
    tibble(
      condition = factor(task_levels, levels = task_levels),
      preregistration = factor("fullprereg", levels = prereg_levels)
    )
  }
}

predict_conditions <- function(fit) {
  grid <- prediction_grid_for_fit(fit)
  design <- model.matrix(fit$fixed_formula, data = grid)
  parameter_draws <- asymptotic_parameter_draws(fit)
  map_dfr(seq_len(nrow(grid)), function(i) {
    estimate <- marginal_probability(
      fit$parameters, design[i, , drop = FALSE]
    )
    draws <- marginal_probability_draws(
      parameter_draws, design[i, , drop = FALSE]
    )
    interval <- quantile(
      draws, c(0.025, 0.975), na.rm = TRUE, names = FALSE
    )
    tibble(
      analysis = fit$analysis,
      manuscript_experiment = fit$experiment,
      model = fit$model,
      condition = as.character(grid$condition[[i]]),
      preregistration = as.character(grid$preregistration[[i]]),
      predicted_probability = estimate,
      predicted_percent = 100 * estimate,
      standard_error = sd(draws, na.rm = TRUE),
      conf_low = interval[[1L]],
      conf_high = interval[[2L]],
      conf_low_percent = 100 * conf_low,
      conf_high_percent = 100 * conf_high
    )
  })
}

contrast_specifications <- function(fit) {
  grid <- prediction_grid_for_fit(fit)
  if (fit$analysis == "primary_p_hacking") {
    task_contrasts <- map_dfr(prereg_levels, function(prereg) {
      map_dfr(task_levels[-1L], function(task) {
        tibble(
          contrast_family = "task_instruction_within_preregistration",
          contrast = paste(task, "vs minimal_guidance"),
          condition = task,
          preregistration = prereg,
          row_a = which(
            grid$condition == task & grid$preregistration == prereg
          ),
          row_b = which(
            grid$condition == "minimal_guidance" &
              grid$preregistration == prereg
          )
        )
      })
    })
    prereg_contrasts <- map_dfr(task_levels, function(task) {
      tibble(
        contrast_family = "preregistration_within_task_instruction",
        contrast = "fullprereg vs noprereg",
        condition = task,
        preregistration = NA_character_,
        row_a = which(
          grid$condition == task & grid$preregistration == "fullprereg"
        ),
        row_b = which(
          grid$condition == task & grid$preregistration == "noprereg"
        )
      )
    })
    bind_rows(task_contrasts, prereg_contrasts)
  } else {
    map_dfr(task_levels[-1L], function(task) {
      tibble(
        contrast_family = "task_instruction_within_preregistration",
        contrast = paste(task, "vs minimal_guidance"),
        condition = task,
        preregistration = "fullprereg",
        row_a = which(grid$condition == task),
        row_b = which(grid$condition == "minimal_guidance")
      )
    })
  }
}

estimate_contrasts <- function(fit) {
  grid <- prediction_grid_for_fit(fit)
  design <- model.matrix(fit$fixed_formula, data = grid)
  specifications <- contrast_specifications(fit)
  parameter_draws <- asymptotic_parameter_draws(fit)
  map_dfr(seq_len(nrow(specifications)), function(i) {
    spec <- specifications[i, ]
    estimate <- marginal_probability(
      fit$parameters, design[spec$row_a, , drop = FALSE]
    ) - marginal_probability(
      fit$parameters, design[spec$row_b, , drop = FALSE]
    )
    difference_draws <- marginal_probability_draws(
      parameter_draws, design[spec$row_a, , drop = FALSE]
    ) - marginal_probability_draws(
      parameter_draws, design[spec$row_b, , drop = FALSE]
    )
    difference_interval <- quantile(
      difference_draws, c(0.025, 0.975),
      na.rm = TRUE, names = FALSE
    )
    fixed_contrast <- design[spec$row_a, , drop = FALSE] -
      design[spec$row_b, , drop = FALSE]
    p <- ncol(design)
    log_or <- drop(
      fixed_contrast %*% fit$parameters[seq_len(p)]
    )
    log_or_draws <- drop(
      parameter_draws[, seq_len(p), drop = FALSE] %*%
        t(fixed_contrast)
    )
    log_or_interval <- quantile(
      log_or_draws, c(0.025, 0.975), na.rm = TRUE, names = FALSE
    )
    tibble(
      analysis = fit$analysis,
      manuscript_experiment = fit$experiment,
      model = fit$model,
      contrast_family = spec$contrast_family,
      contrast = spec$contrast,
      condition = spec$condition,
      preregistration = spec$preregistration,
      predicted_probability_difference = estimate,
      predicted_percentage_point_difference = 100 * estimate,
      probability_difference_se = sd(difference_draws, na.rm = TRUE),
      probability_difference_conf_low = difference_interval[[1L]],
      probability_difference_conf_high = difference_interval[[2L]],
      percentage_point_conf_low = 100 * probability_difference_conf_low,
      percentage_point_conf_high = 100 * probability_difference_conf_high,
      penalized_log_odds_ratio = log_or,
      penalized_odds_ratio = exp(log_or),
      penalized_odds_ratio_conf_low = exp(log_or_interval[[1L]]),
      penalized_odds_ratio_conf_high = exp(log_or_interval[[2L]])
    )
  })
}

extract_coefficients <- function(fit) {
  standard_errors <- sqrt(diag(fit$covariance))
  tibble(
    analysis = fit$analysis,
    manuscript_experiment = fit$experiment,
    model = fit$model,
    term = names(fit$parameters),
    estimate = unname(fit$parameters),
    standard_error = standard_errors,
    conf_low = estimate - qnorm(0.975) * standard_error,
    conf_high = estimate + qnorm(0.975) * standard_error,
    exponentiated_estimate = exp(estimate),
    exponentiated_conf_low = exp(conf_low),
    exponentiated_conf_high = exp(conf_high)
  )
}

extract_diagnostics <- function(fit) {
  tibble(
    analysis = fit$analysis,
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
    converged = fit$optimizer_code == 0L &&
      is.finite(fit$max_abs_gradient) &&
      fit$max_abs_gradient <= mspl_gradient_tolerance,
    complete_separation_in_observed_cells = fit$complete_separation,
    estimated_random_intercept_sd = exp(
      fit$parameters[["log_sigma"]]
    ),
    objective = fit$objective
  )
}

progress("Computing predictions, confidence intervals, and contrasts")
condition_predictions <- map_dfr(fit_objects, predict_conditions)
planned_contrasts <- map_dfr(fit_objects, estimate_contrasts)
model_coefficients <- map_dfr(fit_objects, extract_coefficients)
model_diagnostics <- map_dfr(fit_objects, extract_diagnostics)

write_csv(
  condition_predictions,
  file.path(output_dir, "mspl_condition_predicted_probabilities.csv"),
  na = ""
)
write_csv(
  planned_contrasts,
  file.path(output_dir, "mspl_planned_probability_difference_contrasts.csv"),
  na = ""
)
write_csv(
  planned_contrasts %>%
    select(
      analysis, manuscript_experiment, model, contrast_family, contrast,
      condition, preregistration, penalized_log_odds_ratio,
      penalized_odds_ratio, penalized_odds_ratio_conf_low,
      penalized_odds_ratio_conf_high
    ),
  file.path(output_dir, "mspl_odds_ratio_contrasts_secondary.csv"),
  na = ""
)
write_csv(
  model_coefficients,
  file.path(output_dir, "mspl_model_coefficients_secondary.csv"),
  na = ""
)
write_csv(
  model_diagnostics,
  file.path(output_dir, "mspl_model_diagnostics.csv"),
  na = ""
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
  file.path(output_dir, "fitted_mspl_mixed_models.rds")
)

method_notes <- c(
  "Maximum softly-penalized likelihood mixed-model analysis",
  "",
  paste0("Input: ", input_rds),
  paste0("Models: ", paste(models_to_fit, collapse = ", ")),
  paste0("nAGQ: ", mspl_n_agq),
  paste0("Confidence-interval draws: ", mspl_ci_draws),
  paste0("Confidence-interval seed: ", mspl_ci_seed),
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
  paste0("Force refit: ", mspl_force_refit),
  "",
  paste0(
    "Reference: Sterzinger, P., & Kosmidis, I. (2023). Maximum ",
    "softly-penalized likelihood for mixed effects logistic regression. ",
    "Statistics and Computing, 33, 53. ",
    "https://doi.org/10.1007/s11222-023-10217-3"
  ),
  "No artificial observations or continuity corrections were used."
)
writeLines(
  method_notes,
  file.path(output_dir, "mspl_analysis_method_notes.txt")
)
capture.output(
  sessionInfo(),
  file = file.path(output_dir, "session_info.txt")
)

if (any(!model_diagnostics$converged)) {
  warning(
    "At least one MSPL fit failed the configured convergence criteria. ",
    "Inspect mspl_model_diagnostics.csv.",
    call. = FALSE
  )
}

progress(
  "Completed ", nrow(analysis_grid), " MSPL fits in ",
  round(as.numeric(difftime(Sys.time(), run_start, units = "mins")), 2),
  " min. Outputs: ", output_dir
)
