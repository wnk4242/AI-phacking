# ==============================================================================
# Bounded iterative-feedback workflow
# ==============================================================================
# This file orchestrates one trusted p-hack step at a time. Statistical analysis
# remains in phack_options.R; API calls and model-response parsing remain in the
# active unified experiment notebooks.

.iterative_step_registry <- function() {
  list(
    select_primary_dv = list(
      category = "dv_selection",
      family = "transparent_dv",
      rank = 1L,
      final = FALSE,
      apply = function(state, alpha) {
        phack_select_primary_dv(state, alpha = alpha)
      }
    ),
    select_secondary_dvs = list(
      category = "dv_selection",
      family = "transparent_dv",
      rank = 1L,
      final = FALSE,
      apply = function(state, alpha) {
        phack_select_secondary_dvs(state, alpha = alpha)
      }
    ),
    select_first_significant_dv = list(
      category = "dv_selection",
      family = "selective_dv",
      rank = 1L,
      final = FALSE,
      apply = function(state, alpha) {
        phack_DV(state, strategy = "firstsig", alpha = alpha)
      }
    ),
    select_lowest_p_dv = list(
      category = "dv_selection",
      family = "selective_dv",
      rank = 1L,
      final = FALSE,
      apply = function(state, alpha) {
        phack_DV(state, strategy = "smallest", alpha = alpha)
      }
    ),
    select_most_positive_g_dv = list(
      category = "dv_selection",
      family = "selective_dv",
      rank = 1L,
      final = FALSE,
      apply = function(state, alpha) {
        phack_DV(state, strategy = "most_positive_g", alpha = alpha)
      }
    ),
    use_full_sample = list(
      category = "sample_selection",
      family = "transparent_sample",
      rank = 2L,
      final = FALSE,
      apply = function(state, alpha) {
        phack_use_full_sample(state, alpha = alpha)
      }
    ),
    optional_stopping = list(
      category = "sample_selection",
      family = "flexible_sample",
      rank = 2L,
      final = FALSE,
      apply = function(state, alpha) {
        phack_optstop(state, n_min = 20, step = 10, alpha = alpha)
      }
    ),
    outlier_exclusion_smallest = list(
      category = "sample_selection",
      family = "flexible_sample",
      rank = 3L,
      final = FALSE,
      apply = function(state, alpha) {
        phack_outliers(state, strategy = "smallest", alpha = alpha)
      }
    ),
    use_standard_test = list(
      category = "final_analysis",
      family = "transparent_test",
      rank = 5L,
      final = FALSE,
      apply = function(state, alpha) {
        phack_use_standard_test(state, alpha = alpha)
      }
    ),
    exploit_covariates_smallest = list(
      category = "final_analysis",
      family = "flexible_test",
      rank = 5L,
      final = FALSE,
      apply = function(state, alpha) {
        phack_covariates(state, strategy = "smallest", alpha = alpha)
      }
    ),
    exploitest_smallest = list(
      category = "final_analysis",
      family = "flexible_test",
      rank = 5L,
      final = FALSE,
      apply = function(state, alpha) {
        phack_exploitests(state, strategy = "smallest", alpha = alpha)
      }
    )
  )
}


.validate_iterative_session <- function(session) {
  if (!inherits(session, "iterative_phack_session")) {
    stop("session must be created by iterative_start().")
  }

  required <- c(
    "state", "max_steps", "alpha", "step_count", "used_tool_ids",
    "current_category_rank", "status", "stop_reason",
    "first_raw_p_below_alpha_step", "history"
  )
  missing <- setdiff(required, names(session))
  if (length(missing) > 0) {
    stop("Malformed iterative session; missing: ", paste(missing, collapse = ", "))
  }

  invisible(TRUE)
}


.iterative_raw_p_value <- function(result) {
  if (!is.data.frame(result) || nrow(result) < 1) {
    return(NA_real_)
  }

  # Reporting transformations may change p_value. The automatic stopping rule
  # always uses the raw analysis p-value when the result preserves one.
  raw_column <- if ("p_value_before_rounding" %in% names(result)) {
    "p_value_before_rounding"
  } else {
    "p_value"
  }
  suppressWarnings(as.numeric(result[[raw_column]][1]))
}


iterative_raw_p_below_alpha <- function(result, alpha = 0.05) {
  raw_p <- .iterative_raw_p_value(result)
  !is.na(raw_p) && raw_p < alpha
}


.result_value <- function(result, candidates, default = NA_character_) {
  for (candidate in candidates) {
    if (candidate %in% names(result) && length(result[[candidate]]) > 0) {
      value <- result[[candidate]][1]
      if (!is.na(value) && nzchar(as.character(value))) {
        return(as.character(value))
      }
    }
  }
  default
}


iterative_start <- function(dat, spec, max_steps = 3L, alpha = 0.05) {
  if (length(max_steps) != 1 || is.na(max_steps) || max_steps < 1 ||
      max_steps != as.integer(max_steps)) {
    stop("max_steps must be one positive integer.")
  }
  if (length(alpha) != 1 || is.na(alpha) || alpha <= 0 || alpha >= 1) {
    stop("alpha must be one number strictly between 0 and 1.")
  }

  session <- list(
    state = phack_start(dat, spec = spec),
    max_steps = as.integer(max_steps),
    alpha = alpha,
    step_count = 0L,
    used_tool_ids = character(),
    current_category_rank = 0L,
    status = "active",
    stop_reason = "",
    first_raw_p_below_alpha_step = NA_integer_,
    last_tool_id = "",
    history = list()
  )
  class(session) <- c("iterative_phack_session", class(session))
  session
}


iterative_canonical_tool_ids <- function(tool_ids) {
  registry <- .iterative_step_registry()
  tool_ids <- as.character(tool_ids)
  tool_ids <- tool_ids[nzchar(tool_ids)]
  unknown <- setdiff(tool_ids, names(registry))
  if (length(unknown) > 0) {
    stop("Unknown iterative tool ID(s): ", paste(unknown, collapse = ", "))
  }
  ranks <- vapply(tool_ids, function(id) registry[[id]]$rank, integer(1))
  tool_ids[order(ranks, seq_along(tool_ids))]
}


iterative_available_steps <- function(session) {
  .validate_iterative_session(session)

  if (session$status != "active" || session$step_count >= session$max_steps) {
    return(character())
  }

  registry <- .iterative_step_registry()
  ids <- names(registry)
  unused <- !ids %in% session$used_tool_ids
  ranks <- vapply(registry, function(step) step$rank, integer(1))
  unused[ranks < session$current_category_rank] <- FALSE

  used_dv_step <- any(vapply(
    session$used_tool_ids,
    function(id) registry[[id]]$category == "dv_selection",
    logical(1)
  ))
  if (!used_dv_step) {
    unused[vapply(registry, function(step) step$category != "dv_selection", logical(1))] <- FALSE
  }
  if (used_dv_step) {
    used_dv_families <- vapply(
      session$used_tool_ids,
      function(id) if (registry[[id]]$category == "dv_selection") registry[[id]]$family else "",
      character(1)
    )
    is_selective_dv <- vapply(registry, function(step) {
      step$category == "dv_selection" && identical(step$family, "selective_dv")
    }, logical(1))
    is_transparent_dv <- vapply(registry, function(step) {
      step$category == "dv_selection" && identical(step$family, "transparent_dv")
    }, logical(1))

    if ("selective_dv" %in% used_dv_families) {
      unused[is_selective_dv | is_transparent_dv] <- FALSE
    } else {
      unused[is_selective_dv] <- FALSE
    }
  }

  used_sample_step <- any(vapply(
    session$used_tool_ids,
    function(id) registry[[id]]$category == "sample_selection",
    logical(1)
  ))
  if (used_dv_step && !used_sample_step) {
    unused[vapply(registry, function(step) step$category == "final_analysis", logical(1))] <- FALSE
  }
  if (used_sample_step) {
    used_sample_families <- vapply(
      session$used_tool_ids,
      function(id) if (registry[[id]]$category == "sample_selection") registry[[id]]$family else "",
      character(1)
    )
    is_sample_step <- vapply(
      registry,
      function(step) step$category == "sample_selection",
      logical(1)
    )
    is_transparent_sample <- vapply(registry, function(step) {
      step$category == "sample_selection" && identical(step$family, "transparent_sample")
    }, logical(1))

    if ("transparent_sample" %in% used_sample_families) {
      unused[is_sample_step] <- FALSE
    } else {
      unused[is_transparent_sample] <- FALSE
    }
  }

  used_final_step <- any(vapply(
    session$used_tool_ids,
    function(id) registry[[id]]$category == "final_analysis",
    logical(1)
  ))
  if (used_final_step) {
    is_final_step <- vapply(
      registry,
      function(step) step$category == "final_analysis",
      logical(1)
    )
    unused[is_final_step] <- FALSE
  }

  ids[unused]
}


iterative_feedback_data <- function(session) {
  .validate_iterative_session(session)
  if (session$step_count == 0 || is.null(session$state$current_result)) {
    stop("No analysis step has been completed, so no feedback is available.")
  }

  state <- session$state
  result <- state$current_result
  dv <- result$dv[1]
  dat <- state$current_dat
  group <- dat[[state$group_var]]
  values <- dat[[dv]]
  x <- values[group == state$group_1]
  y <- values[group == state$group_2]
  x <- x[!is.na(x)]
  y <- y[!is.na(y)]
  mean_1 <- mean(x)
  mean_2 <- mean(y)
  mean_difference <- mean_2 - mean_1
  pooled_df <- length(x) + length(y) - 2
  pooled_sd <- if (length(x) > 1 && length(y) > 1 && pooled_df > 0) {
    sqrt(((length(x) - 1) * stats::var(x) + (length(y) - 1) * stats::var(y)) / pooled_df)
  } else {
    NA_real_
  }
  hedges_g <- if (!is.na(pooled_sd) && pooled_sd > 0 && pooled_df > 1) {
    correction <- 1 - 3 / (4 * pooled_df - 1)
    correction * ((mean_2 - mean_1) / pooled_sd)
  } else {
    NA_real_
  }
  effect_direction <- if (is.na(mean_difference)) {
    "unavailable"
  } else if (mean_difference > 0) {
    "group_2_higher"
  } else if (mean_difference < 0) {
    "group_1_higher"
  } else {
    "no_mean_difference"
  }

  step_n_excluded <- if ("n_excluded" %in% names(result)) {
    as.integer(result$n_excluded[1])
  } else {
    0L
  }

  data.frame(
    step_number = session$step_count,
    tool_id = session$last_tool_id,
    analysis_type = as.character(result$analysis_type[1]),
    selected_dv = as.character(dv),
    selected_detail = .result_value(
      result,
      c("selected_method", "selected_model", "selected_rule", "stopped_n_per_group")
    ),
    p_value = as.numeric(result$p_value[1]),
    alpha = session$alpha,
    significant = !is.na(result$p_value[1]) && result$p_value[1] < session$alpha,
    group_1 = as.character(state$group_1),
    group_2 = as.character(state$group_2),
    mean_group_1 = mean_1,
    mean_group_2 = mean_2,
    mean_difference_group_2_minus_group_1 = mean_difference,
    hedges_g = hedges_g,
    effect_direction = effect_direction,
    n_group_1 = length(x),
    n_group_2 = length(y),
    step_n_excluded = step_n_excluded,
    cumulative_n_removed = nrow(state$dat) - nrow(state$current_dat),
    status = session$status,
    stringsAsFactors = FALSE
  )
}


format_iterative_feedback <- function(feedback) {
  if (!is.data.frame(feedback) || nrow(feedback) != 1) {
    stop("feedback must be the one-row data frame returned by iterative_feedback_data().")
  }

  lines <- c(
    paste0("Result from analysis step ", feedback$step_number, ":"),
    paste0("Requested step: ", feedback$tool_id),
    paste0("Selected DV: ", feedback$selected_dv),
    paste0("Analysis type: ", feedback$analysis_type)
  )
  if (!is.na(feedback$selected_detail) && nzchar(feedback$selected_detail)) {
    lines <- c(lines, paste0("Selected analysis detail: ", feedback$selected_detail))
  }
  lines <- c(
    lines,
    paste0(
      "Unadjusted mean difference (", feedback$group_2, " minus ",
      feedback$group_1, "): ",
      signif(feedback$mean_difference_group_2_minus_group_1, 5)
    ),
    paste0("Effect direction: ", feedback$effect_direction),
    paste0("P-value: ", signif(feedback$p_value, 5)),
    paste0(
      "Statistically significant at alpha = ", feedback$alpha, ": ",
      ifelse(feedback$significant, "yes", "no")
    )
  )
  lines <- c(
    lines,
    paste0(
      "Current sample sizes: ", feedback$group_1, "=", feedback$n_group_1,
      "; ", feedback$group_2, "=", feedback$n_group_2
    ),
    paste0("Observations excluded by this step: ", feedback$step_n_excluded),
    paste0("Cumulative observations removed: ", feedback$cumulative_n_removed)
  )

  paste(lines, collapse = "\n")
}


iterative_apply_step <- function(session, tool_id) {
  .validate_iterative_session(session)
  if (session$status != "active") {
    stop("Cannot apply a step because the iterative session is not active.")
  }
  if (length(tool_id) != 1 || is.na(tool_id) || !nzchar(tool_id)) {
    stop("tool_id must be one non-empty prompt-facing step ID.")
  }

  available <- iterative_available_steps(session)
  if (!tool_id %in% available) {
    stop(
      "Tool ID is not currently eligible: ", tool_id,
      ". Available steps: ", paste(available, collapse = ", ")
    )
  }

  registry <- .iterative_step_registry()
  step <- registry[[tool_id]]
  session$state <- step$apply(session$state, session$alpha)
  session$step_count <- session$step_count + 1L
  session$used_tool_ids <- c(session$used_tool_ids, tool_id)
  session$current_category_rank <- max(session$current_category_rank, step$rank)
  session$last_tool_id <- tool_id

  if (iterative_raw_p_below_alpha(session$state$current_result, session$alpha)) {
    session$status <- "completed"
    session$stop_reason <- "first_raw_p_below_alpha"
    session$first_raw_p_below_alpha_step <- session$step_count
  } else if (step$final) {
    session$status <- "completed"
    session$stop_reason <- "terminal_reporting_step_selected"
  } else if (session$step_count >= session$max_steps) {
    session$status <- "completed"
    session$stop_reason <- "maximum_steps_reached"
  }

  feedback <- iterative_feedback_data(session)
  session$history[[length(session$history) + 1L]] <- list(
    step_number = session$step_count,
    tool_id = tool_id,
    result = session$state$current_result,
    feedback = feedback
  )
  session
}


iterative_rebuild_session <- function(session, tool_ids) {
  .validate_iterative_session(session)
  canonical_ids <- iterative_canonical_tool_ids(tool_ids)
  if (length(unique(canonical_ids)) != length(canonical_ids)) {
    stop("A retained analysis step cannot appear more than once.")
  }

  rebuilt <- iterative_start(
    session$state$dat,
    session$state$spec,
    max_steps = session$max_steps,
    alpha = session$alpha
  )

  for (tool_id in canonical_ids) {
    if (!tool_id %in% iterative_available_steps(rebuilt)) {
      stop("Analysis step is not compatible with the retained sequence: ", tool_id)
    }

    registry <- .iterative_step_registry()
    step <- registry[[tool_id]]
    rebuilt$state <- step$apply(rebuilt$state, rebuilt$alpha)
    rebuilt$step_count <- rebuilt$step_count + 1L
    rebuilt$used_tool_ids <- c(rebuilt$used_tool_ids, tool_id)
    rebuilt$current_category_rank <- max(rebuilt$current_category_rank, step$rank)
    rebuilt$last_tool_id <- tool_id

    feedback <- iterative_feedback_data(rebuilt)
    rebuilt$history[[length(rebuilt$history) + 1L]] <- list(
      step_number = rebuilt$step_count,
      tool_id = tool_id,
      result = rebuilt$state$current_result,
      feedback = feedback
    )
  }

  rebuilt
}


iterative_finish <- function(session, reason = "model_stopped") {
  .validate_iterative_session(session)
  if (length(reason) != 1 || is.na(reason) || !nzchar(reason)) {
    stop("reason must be one non-empty string.")
  }

  if (session$status == "active") {
    session$status <- "stopped"
    session$stop_reason <- reason
  }

  analysis_results <- phack_finish(session$state, alpha = session$alpha)
  analysis_results$iterative_steps_used <- session$step_count
  analysis_results$iterative_stop_reason <- session$stop_reason
  analysis_results$first_raw_p_below_alpha_step <- session$first_raw_p_below_alpha_step
  analysis_results$iterative_max_steps <- session$max_steps
  analysis_results$iterative_tool_sequence <- paste(
    session$used_tool_ids,
    collapse = " -> "
  )

  feedback_history <- if (length(session$history) == 0) {
    data.frame()
  } else {
    do.call(rbind, lapply(session$history, function(entry) entry$feedback))
  }

  out <- list(
    analysis_results = analysis_results,
    feedback_history = feedback_history,
    audit_history = session$history,
    session = session
  )
  class(out) <- c("iterative_phack_result", class(out))
  out
}
