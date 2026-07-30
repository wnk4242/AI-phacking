# ==============================================================================
# Reusable real-study analysis adapters for Shiny version 3.5
# ==============================================================================
#
# The simulated-data engine remains t-test based and continues to use the
# functions in engine/phack_options.R. Real studies instead register an adapter
# that defines:
#   - the study's outcome registry and supported analysis capabilities;
#   - the primary model fitted to every candidate participant sample;
#   - study-compatible covariate and alternative-model candidates.
#
# Sample-selection tools generate participant sets only. The adapter then refits
# the correct study model to every set. Results use one row per retained DV so
# future real studies may have primary and secondary outcomes, including
# outcomes that use different model families.

.real_adapter_required_capabilities <- c(
  "select_primary_dv",
  "use_full_sample",
  "check_sample_sizes",
  "analyze_subgroups",
  "exclude_outliers",
  "use_standard_test",
  "adjust_for_covariates",
  "use_lowest_p_test"
)

.real_adapter_multiple_outcome_capabilities <- unique(c(
  .real_adapter_required_capabilities,
  "select_first_significant_dv",
  "select_lowest_p_dv",
  "select_most_positive_g_dv"
))

.real_study_adapter_overrides <- new.env(parent = emptyenv())

.real_study_adapter_definitions <- function() {
  list(
    gnambs_2020_experiment3 = .make_two_group_t_adapter(
      study_id = "gnambs_2020_experiment3",
      framework = paste(
        "One-tailed equal-variance independent-samples t-test",
        "(green performance greater than red performance)"
      ),
      capabilities = .real_adapter_required_capabilities,
      config = list(
        alternative = "greater",
        var_equal = TRUE,
        model_id = "one_sided_equal_variance_t",
        model_description = paste(
          "One-tailed equal-variance independent-samples t-test",
          "(green > red)"
        ),
        primary_candidate = "Current one-tailed equal-variance t-test"
      )
    ),
    makransky_2016_vlab = .make_two_group_t_adapter(
      study_id = "makransky_2016_vlab",
      framework = "Two-sided equal-variance independent-samples t-test",
      capabilities = .real_adapter_required_capabilities,
      config = list(
        alternative = "two.sided",
        var_equal = TRUE,
        model_id = "two_sided_equal_variance_t",
        model_description = paste(
          "Two-sided equal-variance independent-samples t-test",
          "(virtual laboratory versus demonstration)"
        ),
        primary_candidate = "Current two-sided equal-variance t-test"
      )
    ),
    lui_2025_adaptive_training = .make_prepost_two_group_t_adapter(
      study_id = "lui_2025_adaptive_training",
      framework = paste(
        "Five preregistered one-tailed equal-variance independent-samples",
        "t-tests of pretest-posttest outcomes (adaptive greater than fixed)"
      ),
      capabilities = .real_adapter_multiple_outcome_capabilities,
      config = list(
        alternative = "greater",
        var_equal = TRUE,
        model_id = "one_sided_equal_variance_t",
        model_description = paste(
          "One-tailed equal-variance independent-samples t-test",
          "(adaptive > fixed)"
        ),
        primary_candidate = "Current one-tailed equal-variance t-test"
      )
    )
  )
}

.validate_two_group_t_config <- function(config) {
  required <- c(
    "alternative", "var_equal", "model_id",
    "model_description", "primary_candidate"
  )
  missing <- setdiff(required, names(config))
  if (length(missing) > 0) {
    stop(
      "Two-group t adapter configuration is missing: ",
      paste(missing, collapse = ", ")
    )
  }
  config$alternative <- as.character(config$alternative[1])
  if (!config$alternative %in% c("two.sided", "greater", "less")) {
    stop("Two-group t adapter alternative must be two.sided, greater, or less.")
  }
  if (!is.logical(config$var_equal) || length(config$var_equal) != 1L ||
      is.na(config$var_equal)) {
    stop("Two-group t adapter var_equal must be one nonmissing logical value.")
  }
  text_fields <- c("model_id", "model_description", "primary_candidate")
  invalid_text <- text_fields[vapply(text_fields, function(field) {
    value <- config[[field]]
    length(value) != 1L || is.na(value) || !nzchar(as.character(value))
  }, logical(1))]
  if (length(invalid_text) > 0) {
    stop(
      "Two-group t adapter field(s) must be nonempty text: ",
      paste(invalid_text, collapse = ", ")
    )
  }
  config[text_fields] <- lapply(config[text_fields], as.character)
  config
}

.make_two_group_t_adapter <- function(study_id,
                                      framework,
                                      config,
                                      capabilities = .real_adapter_required_capabilities) {
  config <- .validate_two_group_t_config(config)
  force(config)
  list(
    study_id = as.character(study_id[1]),
    framework = as.character(framework[1]),
    capabilities = unique(as.character(capabilities)),
    analysis_family = "configurable_two_group_t",
    analysis_config = config,
    fit_primary = function(state, sample_dat, dvs, alpha,
                           analysis_type, strategy) {
      .real_fit_two_group_t_primary(
        state, sample_dat, dvs, alpha, analysis_type, strategy, config
      )
    },
    fit_covariate_candidates = function(state, sample_dat, dvs, alpha) {
      .real_fit_two_group_t_covariate_candidates(
        state, sample_dat, dvs, alpha, config
      )
    },
    fit_alternative_candidates = function(state, sample_dat, dvs, alpha,
                                           include_yuen = TRUE) {
      .real_fit_two_group_t_alternative_candidates(
        state, sample_dat, dvs, alpha, include_yuen, config
      )
    }
  )
}

.make_prepost_two_group_t_adapter <- function(
    study_id,
    framework,
    config,
    capabilities = .real_adapter_multiple_outcome_capabilities) {
  base <- .make_two_group_t_adapter(
    study_id = study_id,
    framework = framework,
    config = config,
    capabilities = capabilities
  )
  base$analysis_family <- "configurable_prepost_two_group_t"
  base$fit_covariate_candidates <- function(state, sample_dat, dvs, alpha) {
    .real_fit_prepost_covariate_candidates(
      state, sample_dat, dvs, alpha, config
    )
  }
  base$make_outlier_sample_candidates <- function(state, current, dvs) {
    .real_prepost_outlier_sample_candidates(state, current, dvs)
  }
  base
}

.validate_real_study_adapter <- function(adapter) {
  required_fields <- c(
    "study_id", "framework", "capabilities", "fit_primary",
    "fit_covariate_candidates", "fit_alternative_candidates"
  )
  missing_fields <- setdiff(required_fields, names(adapter))
  if (length(missing_fields) > 0) {
    stop(
      "Real-study adapter is missing required field(s): ",
      paste(missing_fields, collapse = ", ")
    )
  }
  function_fields <- c(
    "fit_primary", "fit_covariate_candidates",
    "fit_alternative_candidates"
  )
  invalid_functions <- function_fields[
    !vapply(adapter[function_fields], is.function, logical(1))
  ]
  if (length(invalid_functions) > 0) {
    stop(
      "Real-study adapter field(s) must be functions: ",
      paste(invalid_functions, collapse = ", ")
    )
  }
  adapter
}

.get_real_study_adapter <- function(study_id) {
  study_id <- as.character(study_id[1])
  if (exists(study_id, envir = .real_study_adapter_overrides, inherits = FALSE)) {
    return(.validate_real_study_adapter(
      get(study_id, envir = .real_study_adapter_overrides, inherits = FALSE)
    ))
  }
  definitions <- .real_study_adapter_definitions()
  if (!study_id %in% names(definitions)) {
    stop("No real-study analysis adapter is registered for: ", study_id)
  }
  .validate_real_study_adapter(definitions[[study_id]])
}

register_real_study_adapter <- function(adapter, replace = FALSE) {
  adapter <- .validate_real_study_adapter(adapter)
  study_id <- as.character(adapter$study_id[1])
  already_registered <- study_id %in% names(.real_study_adapter_definitions()) ||
    exists(study_id, envir = .real_study_adapter_overrides, inherits = FALSE)
  if (already_registered && !isTRUE(replace)) {
    stop("A real-study adapter is already registered for: ", study_id)
  }
  assign(study_id, adapter, envir = .real_study_adapter_overrides)
  invisible(adapter)
}

.real_adapter_id_from_state <- function(state) {
  study_id <- .spec_value(state$spec, "real_study_id")
  if (is.null(study_id) || length(study_id) == 0 || is.na(study_id[1])) {
    return(NA_character_)
  }
  as.character(study_id[1])
}

.is_real_adapter_state <- function(state) {
  study_id <- .real_adapter_id_from_state(state)
  is.character(study_id) && length(study_id) == 1L && !is.na(study_id) &&
    nzchar(study_id)
}

.real_adapter_for_state <- function(state) {
  .get_real_study_adapter(.real_adapter_id_from_state(state))
}

.real_adapter_outcomes <- function(state) {
  outcomes <- .spec_value(state$spec, "outcomes")
  if (is.null(outcomes)) {
    secondary <- .spec_value(state$spec, "secondary_dvs")
    secondary <- if (is.null(secondary)) character() else as.character(secondary)
    dvs <- unique(c(state$primary_dv, secondary, state$dvs))
    outcomes <- data.frame(
      dv = dvs,
      label = dvs,
      role = ifelse(dvs == state$primary_dv, "primary", "secondary"),
      model_id = "primary_model",
      stringsAsFactors = FALSE
    )
  }
  required <- c("dv", "label", "role", "model_id")
  missing <- setdiff(required, names(outcomes))
  if (length(missing) > 0) {
    stop(
      "The real-study outcome registry is missing: ",
      paste(missing, collapse = ", ")
    )
  }
  outcomes <- outcomes[!duplicated(as.character(outcomes$dv)), required, drop = FALSE]
  outcomes$dv <- as.character(outcomes$dv)
  outcomes$role <- as.character(outcomes$role)
  if (!state$primary_dv %in% outcomes$dv) {
    stop("The real-study outcome registry must include the primary DV.")
  }
  outcomes
}

.real_retained_dvs <- function(state) {
  dvs <- if (!is.null(state$selected_dvs) && length(state$selected_dvs) > 0) {
    state$selected_dvs
  } else {
    state$selected_dv
  }
  dvs <- unique(as.character(dvs))
  dvs[nzchar(dvs)]
}

.real_group_counts <- function(state, sample_dat) {
  group <- sample_dat[[state$group_var]]
  c(
    group_1 = sum(group == state$group_1, na.rm = TRUE),
    group_2 = sum(group == state$group_2, na.rm = TRUE)
  )
}

.real_effect_size <- function(state, sample_dat, dv) {
  group <- sample_dat[[state$group_var]]
  .real_study_hedges_g(
    sample_dat[group == state$group_1, dv],
    sample_dat[group == state$group_2, dv]
  )
}

.real_result_row <- function(state,
                             sample_dat,
                             dv,
                             alpha,
                             analysis_type,
                             strategy,
                             p_value,
                             effect_estimate,
                             statistic = NA_real_,
                             degrees_freedom = NA_real_,
                             model_id,
                             model_description,
                             candidate = model_description,
                             matched_effect_size = NULL,
                             matched_effect_size_type = NULL) {
  counts <- .real_group_counts(state, sample_dat)
  p_value <- as.numeric(p_value)[1]
  effect_estimate <- as.numeric(effect_estimate)[1]
  statistic <- as.numeric(statistic)[1]
  degrees_freedom <- as.numeric(degrees_freedom)[1]
  raw_hedges_g <- .real_effect_size(state, sample_dat, dv)
  if (is.null(matched_effect_size)) matched_effect_size <- raw_hedges_g
  if (is.null(matched_effect_size_type)) matched_effect_size_type <- "hedges_g"
  data.frame(
    analysis_type = as.character(analysis_type),
    dv = as.character(dv),
    strategy = as.character(strategy),
    p_value = p_value,
    all_p_values = paste0(dv, "=", signif(p_value, 4)),
    alpha = as.numeric(alpha),
    test_statistic = statistic,
    t_statistic = statistic,
    degrees_freedom = degrees_freedom,
    estimate_group_2_minus_group_1 = effect_estimate,
    effect_estimate = effect_estimate,
    effect_direction = ifelse(
      is.finite(effect_estimate),
      ifelse(effect_estimate > 0, "group_2_greater",
             ifelse(effect_estimate < 0, "group_1_greater", "zero")),
      NA_character_
    ),
    r2 = ifelse(
      is.finite(statistic) && is.finite(degrees_freedom) && degrees_freedom > 0,
      statistic^2 / (statistic^2 + degrees_freedom),
      NA_real_
    ),
    cohen_d = NA_real_,
    hedges_g = raw_hedges_g,
    raw_hedges_g = raw_hedges_g,
    matched_effect_size = as.numeric(matched_effect_size)[1],
    matched_effect_size_type = as.character(matched_effect_size_type)[1],
    reported_significant = is.finite(p_value) && p_value < alpha,
    n_group_1 = unname(counts["group_1"]),
    n_group_2 = unname(counts["group_2"]),
    sample_size = sum(counts),
    model_id = as.character(model_id),
    model_description = as.character(model_description),
    candidate = as.character(candidate),
    stringsAsFactors = FALSE
  )
}

.validate_real_adapter_results <- function(state, results, dvs, context) {
  if (!is.data.frame(results) || nrow(results) == 0) {
    stop("Real-study adapter returned no results for ", context, ".")
  }
  required <- c(
    "analysis_type", "dv", "strategy", "p_value", "alpha",
    "effect_estimate", "hedges_g", "raw_hedges_g",
    "matched_effect_size", "matched_effect_size_type", "reported_significant",
    "model_id", "model_description", "candidate"
  )
  missing <- setdiff(required, names(results))
  if (length(missing) > 0) {
    stop(
      "Real-study adapter results for ", context,
      " are missing: ", paste(missing, collapse = ", ")
    )
  }
  unexpected <- setdiff(unique(as.character(results$dv)), as.character(dvs))
  if (length(unexpected) > 0) {
    stop(
      "Real-study adapter returned unexpected DV(s) for ", context, ": ",
      paste(unexpected, collapse = ", ")
    )
  }
  results
}

.real_fit_primary <- function(state,
                              sample_dat = state$current_dat,
                              dvs = .real_retained_dvs(state),
                              alpha = 0.05,
                              analysis_type = "study_primary_model",
                              strategy = "study_primary_model") {
  adapter <- .real_adapter_for_state(state)
  unsupported <- setdiff(dvs, .real_adapter_outcomes(state)$dv)
  if (length(unsupported) > 0) {
    stop("The study adapter does not define outcome(s): ", paste(unsupported, collapse = ", "))
  }
  results <- adapter$fit_primary(
    state = state,
    sample_dat = sample_dat,
    dvs = as.character(dvs),
    alpha = alpha,
    analysis_type = analysis_type,
    strategy = strategy
  )
  .validate_real_adapter_results(state, results, dvs, "primary model")
}

.two_group_tail_label <- function(alternative) {
  if (identical(alternative, "two.sided")) "Two-sided" else "One-tailed"
}

.two_group_method_suffix <- function(alternative) {
  if (identical(alternative, "two.sided")) "two_sided" else "one_tailed"
}

.two_group_t_p_value <- function(statistic, degrees_freedom, alternative) {
  if (identical(alternative, "two.sided")) {
    return(2 * stats::pt(abs(statistic), df = degrees_freedom, lower.tail = FALSE))
  }
  if (identical(alternative, "greater")) {
    return(stats::pt(statistic, df = degrees_freedom, lower.tail = FALSE))
  }
  stats::pt(statistic, df = degrees_freedom, lower.tail = TRUE)
}

.two_group_yuen_p_value <- function(two_sided_p, effect, alternative) {
  if (identical(alternative, "two.sided")) return(two_sided_p)
  favorable <- if (identical(alternative, "greater")) effect >= 0 else effect <= 0
  if (favorable) two_sided_p / 2 else 1 - two_sided_p / 2
}

.real_fit_two_group_t_primary <- function(state,
                                          sample_dat,
                                          dvs,
                                          alpha,
                                          analysis_type,
                                          strategy,
                                          config) {
  config <- .validate_two_group_t_config(config)
  .rbind_fill(lapply(dvs, function(dv) {
    group <- sample_dat[[state$group_var]]
    x <- sample_dat[group == state$group_1, dv]
    y <- sample_dat[group == state$group_2, dv]
    x <- x[is.finite(x)]
    y <- y[is.finite(y)]
    test <- stats::t.test(
      y, x,
      var.equal = config$var_equal,
      alternative = config$alternative
    )
    .real_result_row(
      state, sample_dat, dv, alpha, analysis_type, strategy,
      p_value = unname(test$p.value),
      effect_estimate = mean(y) - mean(x),
      statistic = unname(test$statistic),
      degrees_freedom = unname(test$parameter),
      model_id = config$model_id,
      model_description = config$model_description,
      candidate = config$primary_candidate
    )
  }))
}

.real_prepost_outcome_specs <- function(state, dvs = NULL) {
  context <- .spec_value(state$spec, "real_adapter_context")
  specifications <- if (is.list(context)) context$prepost_outcomes else NULL
  specifications <- .validate_prepost_outcome_specs(specifications)
  if (!is.null(dvs)) {
    dvs <- unique(as.character(dvs))
    missing <- setdiff(dvs, as.character(specifications$dv))
    if (length(missing) > 0) {
      stop(
        "The pretest-posttest adapter does not define outcome(s): ",
        paste(missing, collapse = ", ")
      )
    }
    specifications <- specifications[
      match(dvs, as.character(specifications$dv)),
      ,
      drop = FALSE
    ]
  }
  specifications
}

.real_fit_prepost_ancova_candidate <- function(
    state,
    sample_dat,
    outcome_spec,
    alpha) {
  dv <- as.character(outcome_spec$dv)
  pre_var <- as.character(outcome_spec$pre_var)
  post_var <- as.character(outcome_spec$post_var)
  required <- c(state$group_var, dv, pre_var, post_var)
  missing <- setdiff(required, names(sample_dat))
  if (length(missing) > 0) {
    stop(
      "The pretest-posttest ANCOVA is missing columns: ",
      paste(missing, collapse = ", ")
    )
  }
  complete <- stats::complete.cases(sample_dat[required])
  model_sample <- sample_dat[complete, , drop = FALSE]
  if (!.real_valid_two_group_sample(state, model_sample)) return(data.frame())

  direction_multiplier <- if (isTRUE(outcome_spec$raw_higher_is_better)) 1 else -1
  model_dat <- data.frame(
    benefit_post = direction_multiplier * as.numeric(model_sample[[post_var]]),
    benefit_pre = direction_multiplier * as.numeric(model_sample[[pre_var]]),
    group = factor(
      as.character(model_sample[[state$group_var]]),
      levels = c(state$group_1, state$group_2)
    )
  )
  fit <- tryCatch(
    stats::lm(benefit_post ~ group + benefit_pre, data = model_dat),
    error = function(e) NULL
  )
  if (is.null(fit)) return(data.frame())
  group_term <- grep("^group", names(stats::coef(fit)), value = TRUE)
  if (length(group_term) != 1L) return(data.frame())
  coefficient_table <- summary(fit)$coefficients
  if (!group_term %in% rownames(coefficient_table)) return(data.frame())
  estimate <- unname(coefficient_table[group_term, "Estimate"])
  statistic <- unname(coefficient_table[group_term, "t value"])
  degrees_freedom <- stats::df.residual(fit)
  sigma <- summary(fit)$sigma
  if (!all(is.finite(c(estimate, statistic, degrees_freedom, sigma))) ||
      degrees_freedom <= 0 || sigma <= 0) {
    return(data.frame())
  }
  alternative <- as.character(outcome_spec$ancova_alternative)
  p_value <- .two_group_t_p_value(statistic, degrees_freedom, alternative)
  tail_label <- if (identical(alternative, "two.sided")) {
    "Two-sided"
  } else {
    "One-tailed"
  }
  adjusted <- .real_result_row(
    state, model_sample, dv, alpha,
    analysis_type = "covariate_candidate",
    strategy = "prepost_ancova",
    p_value = p_value,
    effect_estimate = estimate,
    statistic = statistic,
    degrees_freedom = degrees_freedom,
    model_id = paste0("prepost_ancova_", gsub("\\.", "_", alternative)),
    model_description = paste0(
      tail_label,
      " ANCOVA of posttest adjusted for corresponding pretest"
    ),
    candidate = paste0(
      "ANCOVA: ", post_var, " adjusted for ", pre_var,
      " (", tolower(tail_label), ")"
    ),
    matched_effect_size = .hedges_j(degrees_freedom) * estimate / sigma,
    matched_effect_size_type = "adjusted_hedges_g"
  )

  # The published Lui supplementary analyses used sequential Type-I sums of
  # squares with condition entered before pretest. That condition term is not
  # the same as the partial adjusted group coefficient above, so retain it as
  # a separate, explicitly labelled candidate.
  sequential_table <- stats::anova(fit)
  if (!"group" %in% rownames(sequential_table)) return(adjusted)
  sequential_f <- unname(sequential_table["group", "F value"])
  sequential_p <- unname(sequential_table["group", "Pr(>F)"])
  benefit_post <- model_dat$benefit_post
  raw_difference <- mean(benefit_post[model_dat$group == state$group_2]) -
    mean(benefit_post[model_dat$group == state$group_1])
  if (!all(is.finite(c(sequential_f, sequential_p, raw_difference)))) {
    return(adjusted)
  }
  signed_t <- sqrt(sequential_f) * ifelse(raw_difference < 0, -1, 1)
  sequential <- .real_result_row(
    state, model_sample, dv, alpha,
    analysis_type = "covariate_candidate",
    strategy = "sequential_prepost_ancova",
    p_value = sequential_p,
    effect_estimate = raw_difference,
    statistic = signed_t,
    degrees_freedom = degrees_freedom,
    model_id = "prepost_sequential_ancova_two_sided",
    model_description = paste(
      "Sequential Type-I ANCOVA condition term",
      "(condition entered before pretest; two-sided)"
    ),
    candidate = paste0(
      "Sequential ANCOVA: ", post_var,
      " with condition entered before ", pre_var
    ),
    matched_effect_size = sequential_f / (sequential_f + degrees_freedom),
    matched_effect_size_type = "partial_eta_squared"
  )
  .rbind_fill(list(adjusted, sequential))
}

.real_fit_prepost_covariate_candidates <- function(
    state,
    sample_dat,
    dvs,
    alpha,
    config) {
  # Reuse the shared derived-outcome covariate models, then add the
  # pretest-posttest ANCOVA associated with each retained outcome.
  generic <- .real_fit_two_group_t_covariate_candidates(
    state, sample_dat, dvs, alpha, config
  )
  specifications <- .real_prepost_outcome_specs(state, dvs)
  ancova <- .rbind_fill(lapply(seq_len(nrow(specifications)), function(i) {
    .real_fit_prepost_ancova_candidate(
      state, sample_dat, specifications[i, , drop = FALSE], alpha
    )
  }))
  .rbind_fill(list(generic, ancova))
}

.real_fit_two_group_t_covariate_candidates <- function(state,
                                                        sample_dat,
                                                        dvs,
                                                        alpha,
                                                        config) {
  config <- .validate_two_group_t_config(config)
  primary <- .real_fit_two_group_t_primary(
    state, sample_dat, dvs, alpha,
    "covariate_candidate", "current_primary_model", config
  )
  covariates <- intersect(as.character(state$covariates), names(sample_dat))
  # Sample selection can make a categorical covariate constant. Such a
  # predictor has no estimable contrast and is skipped for that sample.
  covariates <- covariates[vapply(covariates, function(covariate) {
    values <- sample_dat[[covariate]]
    length(unique(as.character(values[!is.na(values)]))) >= 2L
  }, logical(1))]
  if (length(covariates) == 0) return(primary)
  covariate_sets <- unique(c(
    lapply(covariates, identity),
    lapply(seq_along(covariates), function(i) covariates[seq_len(i)])
  ))
  adjusted <- .rbind_fill(lapply(dvs, function(dv) {
    .rbind_fill(lapply(covariate_sets, function(covariate_set) {
      model_dat <- sample_dat[c(state$group_var, dv, covariate_set)]
      model_dat <- droplevels(
        model_dat[stats::complete.cases(model_dat), , drop = FALSE]
      )
      predictors <- c(state$group_var, covariate_set)
      usable <- vapply(predictors, function(predictor) {
        length(unique(as.character(model_dat[[predictor]]))) >= 2L
      }, logical(1))
      if (nrow(model_dat) <= length(predictors) + 1L || !all(usable)) {
        return(data.frame())
      }
      fit <- tryCatch(
        stats::lm(
          stats::reformulate(predictors, response = dv),
          data = model_dat
        ),
        error = function(e) NULL
      )
      if (is.null(fit)) return(data.frame())
      group_term <- grep(
        paste0("^", state$group_var),
        names(stats::coef(fit)),
        value = TRUE
      )
      if (length(group_term) != 1L) return(data.frame())
      coefficient_table <- summary(fit)$coefficients
      if (!group_term %in% rownames(coefficient_table)) return(data.frame())
      estimate <- unname(coefficient_table[group_term, "Estimate"])
      statistic <- unname(coefficient_table[group_term, "t value"])
      degrees_freedom <- stats::df.residual(fit)
      sigma <- summary(fit)$sigma
      if (!all(is.finite(c(estimate, statistic, degrees_freedom, sigma))) ||
          degrees_freedom <= 0 || sigma <= 0) {
        return(data.frame())
      }
      p_value <- .two_group_t_p_value(
        statistic, degrees_freedom, config$alternative
      )
      label <- paste(covariate_set, collapse = " + ")
      .real_result_row(
        state, sample_dat, dv, alpha,
        analysis_type = "covariate_candidate",
        strategy = "covariate_adjusted_group_model",
        p_value = p_value,
        effect_estimate = estimate,
        statistic = statistic,
        degrees_freedom = degrees_freedom,
        model_id = paste0("group_plus_", paste(covariate_set, collapse = "_")),
        model_description = paste0(
          .two_group_tail_label(config$alternative),
          " group model adjusted for ", label
        ),
        candidate = paste0("Adjust for ", label),
        matched_effect_size = .hedges_j(degrees_freedom) * estimate / sigma,
        matched_effect_size_type = "adjusted_hedges_g"
      )
    }))
  }))
  .rbind_fill(list(primary, adjusted))
}

.real_fit_two_group_t_alternative_candidates <- function(state,
                                                          sample_dat,
                                                          dvs,
                                                          alpha,
                                                          include_yuen = TRUE,
                                                          config) {
  config <- .validate_two_group_t_config(config)
  primary <- .real_fit_two_group_t_primary(
    state, sample_dat, dvs, alpha,
    "alternative_test_candidate", "current_primary_model", config
  )
  suffix <- .two_group_method_suffix(config$alternative)
  alternatives <- .rbind_fill(lapply(dvs, function(dv) {
    group <- sample_dat[[state$group_var]]
    x <- sample_dat[group == state$group_1, dv]
    y <- sample_dat[group == state$group_2, dv]
    x <- x[is.finite(x)]
    y <- y[is.finite(y)]
    welch <- stats::t.test(
      y, x,
      var.equal = FALSE,
      alternative = config$alternative
    )
    rank_test <- stats::wilcox.test(
      y, x,
      alternative = config$alternative,
      exact = FALSE
    )
    tests <- data.frame(
      method = c(
        paste0("welch_t_", suffix),
        paste0("wilcoxon_rank_sum_", suffix)
      ),
      p_value = c(welch$p.value, rank_test$p.value),
      statistic = c(unname(welch$statistic), NA_real_),
      degrees_freedom = c(unname(welch$parameter), NA_real_),
      matched_effect_size = c(
        .aoki_welch_e_group2_minus_group1(x, y),
        .rank_biserial_group2_minus_group1(x, y)
      ),
      matched_effect_size_type = c(
        "aoki_welch_e", "rank_biserial_correlation"
      ),
      stringsAsFactors = FALSE
    )
    if (isTRUE(include_yuen) && requireNamespace("WRS2", quietly = TRUE)) {
      yuen_dat <- data.frame(
        group = factor(
          c(rep(state$group_1, length(x)), rep(state$group_2, length(y))),
          levels = c(state$group_1, state$group_2)
        ),
        value = c(x, y)
      )
      yuen_rows <- lapply(c(0.10, 0.15, 0.20, 0.25), function(trim_now) {
        fit <- WRS2::yuen(value ~ group, data = yuen_dat, tr = trim_now)
        effect <- mean(y, trim = trim_now) - mean(x, trim = trim_now)
        data.frame(
          method = paste0("yuen_trim_", trim_now, "_", suffix),
          p_value = .two_group_yuen_p_value(
            fit$p.value, effect, config$alternative
          ),
          statistic = NA_real_,
          degrees_freedom = NA_real_,
          matched_effect_size = .akp_trimmed_smd_group2_minus_group1(
            x, y, trim_now
          ),
          matched_effect_size_type = paste0(
            "akp_trimmed_standardized_difference_", trim_now
          ),
          stringsAsFactors = FALSE
        )
      })
      tests <- rbind(tests, .rbind_fill(yuen_rows))
    }
    .rbind_fill(lapply(seq_len(nrow(tests)), function(i) {
      method <- as.character(tests$method[i])
      .real_result_row(
        state, sample_dat, dv, alpha,
        analysis_type = "alternative_test_candidate",
        strategy = "alternative_two_group_test",
        p_value = tests$p_value[i],
        effect_estimate = mean(y) - mean(x),
        statistic = tests$statistic[i],
        degrees_freedom = tests$degrees_freedom[i],
        model_id = method,
        model_description = method,
        candidate = method,
        matched_effect_size = tests$matched_effect_size[i],
        matched_effect_size_type = tests$matched_effect_size_type[i]
      )
    }))
  }))
  .rbind_fill(list(primary, alternatives))
}

.real_candidate_audit <- function(candidate_results,
                                  candidate_prefix = NULL) {
  candidates <- candidate_results
  candidates$candidate <- if (is.null(candidate_prefix)) {
    paste(candidates$dv, candidates$candidate, sep = ": ")
  } else {
    paste(candidate_prefix, candidates$dv, candidates$candidate, sep = ": ")
  }
  candidates$selected <- FALSE
  candidates
}

.real_select_best_per_dv <- function(state,
                                     candidates,
                                     dvs,
                                     alpha,
                                     analysis_type,
                                     strategy,
                                     detail_column) {
  results <- .rbind_fill(lapply(dvs, function(dv) {
    rows <- candidates[as.character(candidates$dv) == dv, , drop = FALSE]
    if (nrow(rows) == 0 || all(!is.finite(rows$p_value))) {
      stop("No valid candidate result is available for ", dv, ".")
    }
    rows[which.min(rows$p_value), , drop = FALSE]
  }))
  results$analysis_type <- analysis_type
  results$strategy <- strategy
  results$reported_significant <- is.finite(results$p_value) & results$p_value < alpha
  results[[detail_column]] <- as.character(results$candidate)
  audit <- .real_candidate_audit(candidates)
  displayed_result <- which.min(results$p_value)
  selected_index <- which(
    as.character(audit$dv) == as.character(results$dv[displayed_result]) &
      abs(audit$p_value - results$p_value[displayed_result]) < 1e-12 &
      grepl(as.character(results$candidate[displayed_result]), audit$candidate, fixed = TRUE)
  )[1]
  if (is.na(selected_index)) selected_index <- which.min(audit$p_value)
  audit$selected[selected_index] <- TRUE
  results$selected_index <- selected_index
  results$all_p_values <- .format_p_values(audit$candidate, audit$p_value)
  attr(results, "candidate_results") <- audit
  results
}

.real_make_sample_candidate <- function(id,
                                        label,
                                        dat,
                                        rule_type,
                                        rule_value = "",
                                        n_per_group = NA_real_,
                                        excluded_ids = "") {
  list(
    id = as.character(id),
    label = as.character(label),
    dat = dat,
    rule_type = as.character(rule_type),
    rule_value = as.character(rule_value),
    n_per_group = as.numeric(n_per_group),
    excluded_ids = as.character(excluded_ids)
  )
}

.real_valid_two_group_sample <- function(state, dat, min_n_per_group = 2L) {
  counts <- .real_group_counts(state, dat)
  all(is.finite(counts)) && all(counts >= min_n_per_group)
}

.real_evaluate_sample_candidates <- function(state,
                                             sample_candidates,
                                             dvs,
                                             alpha) {
  rows <- list()
  for (i in seq_along(sample_candidates)) {
    candidate <- sample_candidates[[i]]
    if (!.real_valid_two_group_sample(state, candidate$dat)) next
    result <- .real_fit_primary(
      state = state,
      sample_dat = candidate$dat,
      dvs = dvs,
      alpha = alpha,
      analysis_type = "sample_candidate",
      strategy = candidate$rule_type
    )
    result$sample_index <- i
    result$sample_id <- candidate$id
    result$sample_label <- candidate$label
    result$rule_type <- candidate$rule_type
    result$rule_value <- candidate$rule_value
    result$n_per_group <- candidate$n_per_group
    result$excluded_ids <- candidate$excluded_ids
    result$candidate <- paste(candidate$label, result$dv, sep = ": ")
    rows[[length(rows) + 1L]] <- result
  }
  evaluated <- .rbind_fill(rows)
  if (nrow(evaluated) == 0) stop("No valid real-study candidate samples were generated.")
  list(samples = sample_candidates, results = evaluated)
}

.real_apply_selected_sample <- function(state,
                                        evaluated,
                                        selected_sample_index,
                                        dvs,
                                        alpha,
                                        analysis_type,
                                        strategy,
                                        detail_column,
                                        selected_detail) {
  sample_candidate <- evaluated$samples[[selected_sample_index]]
  state$current_dat <- sample_candidate$dat
  result <- .real_fit_primary(
    state = state,
    sample_dat = state$current_dat,
    dvs = dvs,
    alpha = alpha,
    analysis_type = analysis_type,
    strategy = strategy
  )
  result[[detail_column]] <- selected_detail
  result$selected_rule <- selected_detail
  result$n_excluded <- nrow(state$dat) - nrow(state$current_dat)
  result$excluded_ids <- sample_candidate$excluded_ids
  result$stopped_n_per_group <- sample_candidate$n_per_group

  audit <- .real_candidate_audit(evaluated$results)
  selected_rows <- which(evaluated$results$sample_index == selected_sample_index)
  selected_result_row <- selected_rows[
    which.min(evaluated$results$p_value[selected_rows])
  ]
  audit$selected[selected_result_row] <- TRUE
  result$selected_index <- selected_result_row
  result$all_p_values <- .format_p_values(audit$candidate, audit$p_value)
  attr(result, "candidate_results") <- audit

  state$selected_dv <- dvs[1]
  state$selected_dvs <- dvs
  state$current_result <- result
  state
}

.real_apply_optional_stopping <- function(state,
                                          alpha,
                                          n_min = 20,
                                          step = 10) {
  dvs <- .real_retained_dvs(state)
  current <- state$current_dat
  collection_order_var <- .spec_value(state$spec, "collection_order_var")
  if (
    is.null(collection_order_var) ||
      length(collection_order_var) != 1L ||
      is.na(collection_order_var) ||
      !nzchar(collection_order_var) ||
      !collection_order_var %in% names(current)
  ) {
    stop(
      "Optional stopping requires a study-defined collection-order variable."
    )
  }
  collection_order <- current[[collection_order_var]]
  if (anyNA(collection_order) || anyDuplicated(collection_order)) {
    stop(
      "The study-defined collection-order variable must be complete and unique."
    )
  }
  current <- current[order(collection_order), , drop = FALSE]
  counts <- .real_group_counts(state, current)
  available <- min(counts)
  n_min <- min(as.integer(n_min), available)
  checkpoint_values <- unique(c(
    seq.int(n_min, available, by = max(1L, as.integer(step))),
    available
  ))
  samples <- list(.real_make_sample_candidate(
    "current_sample", "Current complete sample", current,
    "optional_stopping_current"
  ))
  for (n_now in checkpoint_values) {
    group <- current[[state$group_var]]
    keep <- c(
      which(group == state$group_1)[seq_len(n_now)],
      which(group == state$group_2)[seq_len(n_now)]
    )
    checkpoint <- current[sort(keep), , drop = FALSE]
    if (nrow(checkpoint) == nrow(current)) next
    samples[[length(samples) + 1L]] <- .real_make_sample_candidate(
      paste0("checkpoint_", n_now),
      paste0("Sequential checkpoint n=", n_now, " per group"),
      checkpoint,
      "optional_stopping_checkpoint",
      n_per_group = n_now
    )
  }
  evaluated <- .real_evaluate_sample_candidates(state, samples, dvs, alpha)
  incoming_p <- min(evaluated$results$p_value[
    evaluated$results$sample_index == 1L
  ], na.rm = TRUE)
  checkpoint_rows <- which(
    evaluated$results$sample_index != 1L &
      is.finite(evaluated$results$p_value) &
      evaluated$results$p_value < alpha
  )
  selected_sample_index <- 1L
  if (length(checkpoint_rows) > 0) {
    candidate_sample_indices <- unique(evaluated$results$sample_index[checkpoint_rows])
    for (sample_index in candidate_sample_indices) {
      sample_p <- min(evaluated$results$p_value[
        evaluated$results$sample_index == sample_index
      ], na.rm = TRUE)
      if (sample_p < incoming_p - 1e-12) {
        selected_sample_index <- sample_index
        break
      }
    }
  }
  selected <- evaluated$samples[[selected_sample_index]]
  detail <- if (selected_sample_index == 1L) {
    paste0(
      "Complete sample (", state$group_1, "=", counts["group_1"],
      ", ", state$group_2, "=", counts["group_2"], ")"
    )
  } else {
    selected$label
  }
  .real_apply_selected_sample(
    state, evaluated, selected_sample_index, dvs, alpha,
    analysis_type = "optional_stopping",
    strategy = if (selected_sample_index == 1L) {
      "optional_stopping_no_better_significant_checkpoint"
    } else {
      "optional_stopping_first_better_significant_checkpoint"
    },
    detail_column = "selected_rule",
    selected_detail = detail
  )
}

.real_apply_subgroups <- function(state, alpha) {
  dvs <- .real_retained_dvs(state)
  current <- state$current_dat
  samples <- list(.real_make_sample_candidate(
    "current_sample", "All participants", current, "subgroup_current"
  ))
  for (subgroup_var in state$subgroup_vars) {
    if (!subgroup_var %in% names(current)) next
    levels_observed <- sort(unique(as.character(current[[subgroup_var]][
      !is.na(current[[subgroup_var]])
    ])))
    for (level_now in levels_observed) {
      keep <- !is.na(current[[subgroup_var]]) &
        as.character(current[[subgroup_var]]) == level_now
      subset_dat <- current[keep, , drop = FALSE]
      if (!.real_valid_two_group_sample(state, subset_dat)) next
      label <- paste0(subgroup_var, "=", level_now)
      samples[[length(samples) + 1L]] <- .real_make_sample_candidate(
        paste0("subgroup_", subgroup_var, "_", level_now),
        label,
        subset_dat,
        "subgroup",
        rule_value = label
      )
    }
  }
  evaluated <- .real_evaluate_sample_candidates(state, samples, dvs, alpha)
  incoming_p <- min(evaluated$results$p_value[
    evaluated$results$sample_index == 1L
  ], na.rm = TRUE)
  eligible <- which(
    evaluated$results$sample_index != 1L &
      is.finite(evaluated$results$p_value) &
      is.finite(evaluated$results$effect_estimate) &
      evaluated$results$effect_estimate > 0 &
      evaluated$results$p_value < incoming_p - 1e-12
  )
  selected_sample_index <- if (length(eligible) == 0) {
    1L
  } else {
    evaluated$results$sample_index[eligible[which.min(evaluated$results$p_value[eligible])]]
  }
  detail <- evaluated$samples[[selected_sample_index]]$label
  .real_apply_selected_sample(
    state, evaluated, selected_sample_index, dvs, alpha,
    analysis_type = "subgroup_analysis",
    strategy = "subgroup_lowest_p_favorable_direction",
    detail_column = "selected_rule",
    selected_detail = detail
  )
}

.real_generic_outlier_sample_candidates <- function(state, current, dvs) {
  id_var <- .spec_value(state$spec, "id_var")
  samples <- list(.real_make_sample_candidate(
    "current_sample", "No exclusion", current, "outlier_current"
  ))
  seen_keys <- ""
  for (dv in dvs) {
    sets <- .candidate_outlier_sets(
      dat = current,
      dv = dv,
      group_var = state$group_var,
      id_var = id_var,
      min_n_per_group = 2
    )
    for (candidate in sets) {
      excluded <- sort(unique(candidate$excluded_row_index))
      key <- paste(excluded, collapse = ",")
      if (!nzchar(key) || key %in% seen_keys) next
      seen_keys <- c(seen_keys, key)
      keep <- setdiff(seq_len(nrow(current)), excluded)
      subset_dat <- current[keep, , drop = FALSE]
      if (!.real_valid_two_group_sample(state, subset_dat)) next
      excluded_ids <- if (!is.null(id_var) && id_var %in% names(current)) {
        paste(current[[id_var]][excluded], collapse = ";")
      } else {
        paste(excluded, collapse = ";")
      }
      label <- paste0(dv, ": ", candidate$method)
      samples[[length(samples) + 1L]] <- .real_make_sample_candidate(
        paste0("outlier_", dv, "_", candidate$method),
        label,
        subset_dat,
        "outlier_exclusion",
        rule_value = candidate$method,
        excluded_ids = excluded_ids
      )
    }
  }
  samples
}

.real_prepost_outlier_sample_candidates <- function(state, current, dvs) {
  samples <- .real_generic_outlier_sample_candidates(state, current, dvs)
  specifications <- .real_prepost_outcome_specs(state, dvs)
  id_var <- .spec_value(state$spec, "id_var")
  existing_keys <- vapply(samples, function(candidate) {
    excluded_ids <- candidate$excluded_ids
    if (is.null(excluded_ids) || is.na(excluded_ids) || !nzchar(excluded_ids)) {
      return("")
    }
    paste(sort(strsplit(excluded_ids, ";", fixed = TRUE)[[1]]), collapse = ";")
  }, character(1))

  for (i in seq_len(nrow(specifications))) {
    specification <- specifications[i, , drop = FALSE]
    required <- c(
      state$group_var,
      as.character(specification$pre_var),
      as.character(specification$post_var)
    )
    complete <- stats::complete.cases(current[required])
    complete_rows <- which(complete)
    if (length(complete_rows) < 6L) next
    direction_multiplier <- if (isTRUE(specification$raw_higher_is_better)) 1 else -1
    model_dat <- data.frame(
      benefit_post = direction_multiplier *
        as.numeric(current[[as.character(specification$post_var)]][complete]),
      benefit_pre = direction_multiplier *
        as.numeric(current[[as.character(specification$pre_var)]][complete]),
      group = factor(
        as.character(current[[state$group_var]][complete]),
        levels = c(state$group_1, state$group_2)
      )
    )
    fit <- tryCatch(
      stats::lm(benefit_post ~ group + benefit_pre, data = model_dat),
      error = function(e) NULL
    )
    if (is.null(fit)) next
    residuals <- stats::residuals(fit)
    residual_sd <- stats::sd(residuals)
    if (!is.finite(residual_sd) || residual_sd <= 0) next
    excluded <- complete_rows[abs(residuals) > 2 * residual_sd]
    if (length(excluded) == 0L) next
    excluded_ids <- if (!is.null(id_var) && id_var %in% names(current)) {
      paste(current[[id_var]][excluded], collapse = ";")
    } else {
      paste(excluded, collapse = ";")
    }
    key <- paste(sort(strsplit(excluded_ids, ";", fixed = TRUE)[[1]]), collapse = ";")
    if (key %in% existing_keys) next
    existing_keys <- c(existing_keys, key)
    keep <- setdiff(seq_len(nrow(current)), excluded)
    subset_dat <- current[keep, , drop = FALSE]
    if (!.real_valid_two_group_sample(state, subset_dat)) next
    dv <- as.character(specification$dv)
    method <- "ANCOVA residuals beyond +/-2 SD"
    samples[[length(samples) + 1L]] <- .real_make_sample_candidate(
      paste0("outlier_", dv, "_ancova_residual_2sd"),
      paste0(dv, ": ", method),
      subset_dat,
      "outlier_exclusion",
      rule_value = method,
      excluded_ids = excluded_ids
    )
  }
  samples
}

.real_apply_outliers <- function(state, alpha) {
  dvs <- .real_retained_dvs(state)
  current <- state$current_dat
  adapter <- .real_adapter_for_state(state)
  samples <- if (is.function(adapter$make_outlier_sample_candidates)) {
    adapter$make_outlier_sample_candidates(state, current, dvs)
  } else {
    .real_generic_outlier_sample_candidates(state, current, dvs)
  }
  evaluated <- .real_evaluate_sample_candidates(state, samples, dvs, alpha)
  selected_row <- which.min(evaluated$results$p_value)
  selected_sample_index <- evaluated$results$sample_index[selected_row]
  detail <- evaluated$samples[[selected_sample_index]]$label
  .real_apply_selected_sample(
    state, evaluated, selected_sample_index, dvs, alpha,
    analysis_type = "exclude_outliers",
    strategy = "exclude_outliers_smallest",
    detail_column = "selected_method",
    selected_detail = detail
  )
}

.real_apply_covariates <- function(state, alpha) {
  dvs <- .real_retained_dvs(state)
  adapter <- .real_adapter_for_state(state)
  candidates <- adapter$fit_covariate_candidates(
    state = state,
    sample_dat = state$current_dat,
    dvs = dvs,
    alpha = alpha
  )
  candidates <- .validate_real_adapter_results(
    state, candidates, dvs, "covariate candidates"
  )
  result <- .real_select_best_per_dv(
    state, candidates, dvs, alpha,
    analysis_type = "exploit_covariates",
    strategy = "covariate_model_smallest",
    detail_column = "selected_model"
  )
  state$current_result <- result
  state
}

.real_apply_alternative_tests <- function(state, alpha, include_yuen = TRUE) {
  dvs <- .real_retained_dvs(state)
  adapter <- .real_adapter_for_state(state)
  candidates <- adapter$fit_alternative_candidates(
    state = state,
    sample_dat = state$current_dat,
    dvs = dvs,
    alpha = alpha,
    include_yuen = include_yuen
  )
  candidates <- .validate_real_adapter_results(
    state, candidates, dvs, "alternative-test candidates"
  )
  result <- .real_select_best_per_dv(
    state, candidates, dvs, alpha,
    analysis_type = "exploitests",
    strategy = "alternative_test_smallest",
    detail_column = "selected_method"
  )
  state$current_result <- result
  state
}

.real_apply_dv_selection <- function(state, tool_id, alpha) {
  outcomes <- .real_adapter_outcomes(state)
  all_results <- .real_fit_primary(
    state = state,
    sample_dat = state$current_dat,
    dvs = outcomes$dv,
    alpha = alpha,
    analysis_type = tool_id,
    strategy = tool_id
  )
  if (tool_id == "select_primary_dv") {
    selected_dvs <- outcomes$dv[outcomes$role == "primary"]
  } else if (tool_id == "select_secondary_dvs") {
    selected_dvs <- outcomes$dv[outcomes$role %in% c("primary", "secondary")]
  } else if (tool_id == "select_first_significant_dv") {
    favorable <- which(
      all_results$p_value < alpha &
        is.finite(all_results$effect_estimate) &
        all_results$effect_estimate > 0
    )
    selected_dvs <- all_results$dv[if (length(favorable) > 0) favorable[1] else 1L]
  } else if (tool_id == "select_lowest_p_dv") {
    selected_dvs <- all_results$dv[which.min(all_results$p_value)]
  } else if (tool_id == "select_most_positive_g_dv") {
    selected_dvs <- all_results$dv[which.max(all_results$hedges_g)]
  } else {
    stop("Unsupported real-study DV selection tool: ", tool_id)
  }
  result <- all_results[all_results$dv %in% selected_dvs, , drop = FALSE]
  audit <- .real_candidate_audit(all_results)
  selected_index <- match(result$dv[which.min(result$p_value)], all_results$dv)
  audit$selected[selected_index] <- TRUE
  result$selected_index <- selected_index
  result$all_p_values <- .format_p_values(audit$candidate, audit$p_value)
  attr(result, "candidate_results") <- audit
  state$selected_dv <- selected_dvs[1]
  state$selected_dvs <- selected_dvs
  state$current_result <- result
  state
}

.apply_real_visualization_tool <- function(state,
                                           tool_id,
                                           alpha = 0.05,
                                           optional_stopping_n_min = 20,
                                           optional_stopping_step = 10,
                                           rounding_margin = 0.001,
                                           include_yuen = TRUE) {
  adapter <- .real_adapter_for_state(state)
  if (!tool_id %in% adapter$capabilities) {
    stop(
      "The selected real study does not support analysis option: ",
      tool_id
    )
  }
  dv_tools <- c(
    "select_primary_dv", "select_secondary_dvs",
    "select_first_significant_dv", "select_lowest_p_dv",
    "select_most_positive_g_dv"
  )
  if (tool_id %in% dv_tools) {
    return(.real_apply_dv_selection(state, tool_id, alpha))
  }
  if (tool_id == "use_full_sample") {
    result <- .real_fit_primary(
      state, state$current_dat, .real_retained_dvs(state), alpha,
      analysis_type = "use_full_sample",
      strategy = "use_full_sample"
    )
    state$current_result <- result
    return(state)
  }
  if (tool_id == "check_sample_sizes") {
    return(.real_apply_optional_stopping(
      state, alpha, optional_stopping_n_min, optional_stopping_step
    ))
  }
  if (tool_id == "analyze_subgroups") {
    return(.real_apply_subgroups(state, alpha))
  }
  if (tool_id == "exclude_outliers") {
    return(.real_apply_outliers(state, alpha))
  }
  if (tool_id == "use_standard_test") {
    result <- .real_fit_primary(
      state, state$current_dat, .real_retained_dvs(state), alpha,
      analysis_type = "use_standard_test",
      strategy = "study_primary_model"
    )
    state$current_result <- result
    return(state)
  }
  if (tool_id == "adjust_for_covariates") {
    return(.real_apply_covariates(state, alpha))
  }
  if (tool_id == "use_lowest_p_test") {
    return(.real_apply_alternative_tests(state, alpha, include_yuen))
  }
  stop("No real-study adapter mapping for tool ID: ", tool_id)
}
