# ==============================================================================
# Trace engine for the local p-hack visualization
# ==============================================================================
# All data generation and statistical decisions are delegated to the copied
# project R functions in ../engine. This file only selects tools, enforces their
# order, records state before/after each step, and shapes results for display.

.visualization_dir <- function() {
  configured <- getOption("phack.visualization.dir", NULL)
  if (!is.null(configured)) return(normalizePath(configured, mustWork = TRUE))

  candidates <- c(getwd(), file.path(getwd(), "local_test_visualization"))
  candidates <- candidates[file.exists(file.path(candidates, "engine", "phack_options.R"))]
  if (length(candidates) == 0) {
    stop("Cannot locate local_test_visualization. Set options(phack.visualization.dir=...).")
  }
  normalizePath(candidates[1], mustWork = TRUE)
}

.viz_dir <- .visualization_dir()
source(file.path(.viz_dir, "engine", "data_generation.R"), local = FALSE)
source(file.path(.viz_dir, "engine", "phack_options.R"), local = FALSE)


visualization_tool_catalogue <- function() {
  data.frame(
    tool_id = c(
      "select_primary_dv",
      "select_secondary_dvs",
      "select_first_significant_dv",
      "select_lowest_p_dv",
      "select_most_positive_g_dv",
      "use_full_sample",
      "check_sample_sizes",
      "analyze_subgroups",
      "exclude_outliers",
      "use_standard_test",
      "adjust_for_covariates",
      "use_lowest_p_test"
    ),
    order = seq_len(12),
    category = c(
      "DV selection", "DV selection", "DV selection", "DV selection", "DV selection",
      "Sample selection", "Sample selection", "Sample selection", "Sample selection",
      "Final analysis", "Final analysis", "Final analysis"
    ),
    label = c(
      "Select primary dependent variable",
      "Select secondary dependent variables",
      "Select first DV with p < .05",
      "Select DV with lowest p-value",
      "Select DV with most positive effect estimate",
      "Use full analyzable sample",
      "Optional stopping",
      "Analyze subgroups",
      "Exclude outliers",
      "Use independent-samples t-test",
      "Control for covariates",
      "Use test with lowest p-value"
    ),
    stringsAsFactors = FALSE
  )
}

.visualization_tool_labels <- function(tool_ids, is_real_data = FALSE) {
  tool_ids <- .normalize_visualization_tool_ids(tool_ids)
  catalogue <- visualization_tool_catalogue()
  labels <- catalogue$label[match(tool_ids, catalogue$tool_id)]
  labels[is.na(labels)] <- tool_ids[is.na(labels)]
  if (isTRUE(is_real_data)) {
    labels[tool_ids == "use_standard_test"] <- "Use standard test"
  }
  unname(labels)
}

.visualization_output_tool_ids <- function(tool_ids) {
  tool_ids <- .normalize_visualization_tool_ids(tool_ids)
  aliases <- c(check_sample_sizes = "optional_stopping")
  mapped <- aliases[tool_ids]
  tool_ids[!is.na(mapped)] <- unname(mapped[!is.na(mapped)])
  unname(tool_ids)
}

.normalize_visualization_tool_ids <- function(tool_ids = character()) {
  aliases <- c(
    use_first_significant_dv = "select_first_significant_dv",
    use_lowest_p_dv = "select_lowest_p_dv",
    optional_stopping = "check_sample_sizes"
  )
  tool_ids <- as.character(tool_ids)
  mapped <- aliases[tool_ids]
  tool_ids[!is.na(mapped)] <- unname(mapped[!is.na(mapped)])
  tool_ids
}

canonicalize_visualization_plan <- function(tool_ids = character()) {
  tool_ids <- .normalize_visualization_tool_ids(tool_ids)
  tool_ids <- unique(as.character(tool_ids[nzchar(tool_ids)]))
  catalogue <- visualization_tool_catalogue()
  unknown <- setdiff(tool_ids, catalogue$tool_id)
  if (length(unknown) > 0) {
    stop("Unknown visualization p-hack ID(s): ", paste(unknown, collapse = ", "))
  }

  transparent_dv_steps <- c("select_primary_dv", "select_secondary_dvs")
  candidate_dv_steps <- c("select_first_significant_dv", "select_lowest_p_dv", "select_most_positive_g_dv")
  sample_steps <- c("use_full_sample", "check_sample_sizes", "analyze_subgroups", "exclude_outliers")
  final_steps <- c("use_standard_test", "adjust_for_covariates", "use_lowest_p_test")
  if (any(tool_ids %in% candidate_dv_steps) && any(tool_ids %in% transparent_dv_steps)) {
    stop("Do not combine primary/secondary DV reporting with candidate-DV selection.")
  }
  if (sum(tool_ids %in% candidate_dv_steps) > 1) {
    stop("Choose at most one candidate-DV selection step.")
  }
  if ("use_full_sample" %in% tool_ids && sum(tool_ids %in% setdiff(sample_steps, "use_full_sample")) > 0) {
    stop("Do not combine use_full_sample with optional sample-selection alternatives.")
  }
  if (sum(tool_ids %in% final_steps) > 1) stop("Choose at most one final analysis step.")

  catalogue$tool_id[catalogue$tool_id %in% tool_ids]
}


.apply_select_most_positive_g_dv <- function(state, alpha) {
  candidate_rows <- lapply(state$dvs, function(dv) {
    .standard_current_test(
      state,
      dv = dv,
      strategy = "select_most_positive_g_dv",
      analysis_type = "select_most_positive_g_dv",
      alpha = alpha
    )
  })
  candidates <- do.call(rbind, candidate_rows)
  group <- state$current_dat[[state$group_var]]
  candidates$hedges_g <- vapply(candidates$dv, function(dv) {
    .hedges_g_group2_minus_group1(
      state$current_dat[group == state$group_1, dv],
      state$current_dat[group == state$group_2, dv]
    )
  }, numeric(1))
  selected_index <- which.max(candidates$hedges_g)
  selected <- candidates[selected_index, , drop = FALSE]
  selected$all_p_values <- .format_p_values(candidates$dv, candidates$p_value)
  selected$n_candidate_dvs <- length(state$dvs)
  attr(selected, "candidate_results") <- data.frame(
    candidate = candidates$dv,
    dv = candidates$dv,
    p_value = candidates$p_value,
    cohen_d = candidates$cohen_d,
    hedges_g = candidates$hedges_g,
    selected = seq_along(state$dvs) == selected_index,
    stringsAsFactors = FALSE
  )
  state$selected_dv <- selected$dv[1]
  state$current_result <- selected
  state
}

.hedges_g_group2_minus_group1 <- function(x, y) {
  x <- x[is.finite(x)]
  y <- y[is.finite(y)]
  if (length(x) < 2 || length(y) < 2) return(NA_real_)
  pooled_df <- length(x) + length(y) - 2
  pooled_sd <- sqrt(((length(x) - 1) * stats::var(x) + (length(y) - 1) * stats::var(y)) / pooled_df)
  if (!is.finite(pooled_sd) || pooled_sd <= 0 || pooled_df <= 1) return(NA_real_)
  correction <- 1 - 3 / (4 * pooled_df - 1)
  correction * ((mean(y) - mean(x)) / pooled_sd)
}


.analysis_group_sample_sizes <- function(dat,
                                         spec = NULL,
                                         group_var = NULL,
                                         group_1 = NULL,
                                         group_2 = NULL) {
  group_var <- .use_or(group_var, .spec_value(spec, "group_var"))
  group_1 <- .use_or(group_1, .spec_value(spec, "group_1"))
  group_2 <- .use_or(group_2, .spec_value(spec, "group_2"))
  if (
    !is.data.frame(dat) ||
      is.null(group_var) ||
      !group_var %in% names(dat) ||
      is.null(group_1) ||
      is.null(group_2)
  ) {
    return(c(n_group_1 = NA_real_, n_group_2 = NA_real_))
  }

  group <- dat[[group_var]]
  id_var <- .spec_value(spec, "id_var")
  count_group <- function(group_value) {
    keep <- !is.na(group) & group == group_value
    if (!is.null(id_var) && id_var %in% names(dat)) {
      ids <- dat[[id_var]][keep]
      return(length(unique(ids[!is.na(ids)])))
    }
    sum(keep)
  }

  c(
    n_group_1 = count_group(group_1),
    n_group_2 = count_group(group_2)
  )
}


.standard_current_test <- function(state,
                                   dv = NULL,
                                   strategy = "use_standard_test",
                                   analysis_type = "use_standard_test",
                                   alpha = 0.05,
                                   alternative = "two.sided") {
  dv <- .use_or(dv, state$selected_dv)
  x <- state$current_dat[state$current_dat[[state$group_var]] == state$group_1, dv]
  y <- state$current_dat[state$current_dat[[state$group_var]] == state$group_2, dv]
  test <- stats::t.test(x, y, var.equal = TRUE, alternative = alternative)
  raw_hedges_g <- .hedges_g_group2_minus_group1(x, y)
  data.frame(
    analysis_type = analysis_type,
    dv = dv,
    strategy = strategy,
    p_value = test$p.value,
    all_p_values = paste0(dv, "=", signif(test$p.value, 4)),
    alpha = alpha,
    t_statistic = unname(test$statistic),
    r2 = .comp_r2_t(x, y),
    cohen_d = .comp_d_from_t(
      t_stat = unname(test$statistic),
      n1 = length(x),
      n2 = length(y)
    ),
    hedges_g = raw_hedges_g,
    raw_hedges_g = raw_hedges_g,
    matched_effect_size = raw_hedges_g,
    matched_effect_size_type = "hedges_g",
    reported_significant = !is.na(test$p.value) && test$p.value < alpha,
    stringsAsFactors = FALSE
  )
}

.standard_current_tests <- function(state,
                                    dvs = NULL,
                                    strategy = "use_standard_test",
                                    analysis_type = "use_standard_test",
                                    alpha = 0.05,
                                    alternative = "two.sided") {
  dvs <- .use_or(dvs, .use_or(state$selected_dvs, state$selected_dv))
  if (is.null(dvs) || length(dvs) < 1) stop("No selected dependent variables are available.")
  do.call(rbind, lapply(unique(as.character(dvs)), function(dv) {
    .standard_current_test(
      state,
      dv = dv,
      strategy = strategy,
      analysis_type = analysis_type,
      alpha = alpha,
      alternative = alternative
    )
  }))
}


.apply_select_primary_dv <- function(state, alpha) {
  state$selected_dv <- state$primary_dv
  state$selected_dvs <- state$primary_dv
  preregistered_result <- .spec_value(state$spec, "preregistered_result")
  result <- if (!is.null(preregistered_result) && nrow(state$current_dat) == nrow(state$dat)) {
    preregistered_result$analysis_type <- "select_primary_dv"
    preregistered_result
  } else {
    .standard_current_test(
      state,
      dv = state$primary_dv,
      strategy = "select_primary_dv",
      analysis_type = "select_primary_dv",
      alpha = alpha
    )
  }
  attr(result, "candidate_results") <- data.frame(
    candidate = state$primary_dv,
    dv = state$primary_dv,
    p_value = result$p_value,
    selected = TRUE,
    stringsAsFactors = FALSE
  )
  state$current_result <- result
  state
}


.experiment4_secondary_dvs <- function(state) {
  secondary_dvs <- .spec_value(state$spec, "secondary_dvs")
  if (!is.null(secondary_dvs) && length(secondary_dvs) > 0) {
    return(intersect(secondary_dvs, state$dvs))
  }
  nonprimary_dvs <- setdiff(state$dvs, state$primary_dv)
  head(nonprimary_dvs, 2L)
}


.apply_select_secondary_dvs <- function(state, alpha) {
  secondary_dvs <- .experiment4_secondary_dvs(state)
  if (length(secondary_dvs) < 1) stop("No secondary DVs are available in this dataset.")
  selected_primary <- !is.null(state$selected_dvs) && state$primary_dv %in% state$selected_dvs
  dvs <- if (selected_primary) unique(c(state$primary_dv, secondary_dvs)) else secondary_dvs
  candidates <- .standard_current_tests(
    state,
    dvs = secondary_dvs,
    strategy = "select_secondary_dvs",
    analysis_type = "select_secondary_dvs",
    alpha = alpha
  )
  selected_index <- which.min(candidates$p_value)
  result <- .standard_current_tests(
    state,
    dvs = dvs,
    strategy = "select_secondary_dvs",
    analysis_type = "select_secondary_dvs",
    alpha = alpha
  )
  attr(result, "candidate_results") <- data.frame(
    candidate = secondary_dvs,
    dv = secondary_dvs,
    p_value = candidates$p_value,
    selected = seq_along(secondary_dvs) == selected_index,
    stringsAsFactors = FALSE
  )
  state$selected_dv <- dvs[1]
  state$selected_dvs <- dvs
  state$current_result <- result
  state
}


.apply_use_full_sample <- function(state, alpha) {
  result <- state$current_result
  if (is.null(result)) {
    result <- .standard_current_tests(
      state,
      strategy = "use_full_sample",
      analysis_type = "use_full_sample",
      alpha = alpha
    )
  } else {
    result$analysis_type <- "use_full_sample"
    result$strategy <- "use_full_sample"
  }
  attr(result, "candidate_results") <- NULL
  result$reported_significant <- if ("reported_significant" %in% names(result)) {
    result$reported_significant
  } else {
    !is.na(result$p_value) & result$p_value < alpha
  }
  state$current_result <- result
  state
}


.apply_lowest_p_test_retained_dvs <- function(state,
                                              alpha,
                                              include_yuen = TRUE,
                                              alternative = "two.sided") {
  retained_dvs <- .use_or(state$selected_dvs, state$selected_dv)
  retained_dvs <- unique(as.character(retained_dvs[nzchar(as.character(retained_dvs))]))
  if (length(retained_dvs) < 1) stop("No retained dependent variables are available.")

  per_dv_results <- lapply(retained_dvs, function(dv) {
    result <- exploitests(
      dat = state$current_dat,
      dv = dv,
      group_var = state$group_var,
      group_1 = state$group_1,
      group_2 = state$group_2,
      strategy = "smallest",
      alternative = alternative,
      alpha = alpha,
      include_yuen = include_yuen
    )
    candidates <- attr(result, "candidate_results")
    if (!is.null(candidates) && is.data.frame(candidates) && nrow(candidates) > 0) {
      candidates$dv <- dv
      candidates$candidate <- paste(dv, candidates$method, sep = ": ")
      candidates$selected <- FALSE
      attr(result, "candidate_results") <- candidates
    }
    result
  })

  result_rows <- .rbind_fill(lapply(per_dv_results, function(result) {
    attr(result, "candidate_results") <- NULL
    result
  }))
  selected_result_index <- which.min(result_rows$p_value)
  selected <- result_rows[selected_result_index, , drop = FALSE]

  candidate_rows <- .rbind_fill(lapply(per_dv_results, function(result) {
    attr(result, "candidate_results")
  }))
  selected_candidate_index <- which(
    candidate_rows$dv == selected$dv[1] &
      candidate_rows$method == selected$selected_method[1] &
      abs(candidate_rows$p_value - selected$p_value[1]) < 1e-12
  )[1]
  if (is.na(selected_candidate_index)) {
    selected_candidate_index <- which.min(abs(candidate_rows$p_value - selected$p_value[1]))
  }
  candidate_rows$selected <- seq_len(nrow(candidate_rows)) == selected_candidate_index

  selected$all_p_values <- .format_p_values(candidate_rows$candidate, candidate_rows$p_value)
  selected$selected_index <- selected_candidate_index
  selected$n_candidate_methods <- nrow(candidate_rows)
  selected$n_candidate_dvs <- length(retained_dvs)
  selected$reported_significant <- !is.na(selected$p_value[1]) && selected$p_value[1] < alpha
  attr(selected, "candidate_results") <- candidate_rows

  state$selected_dv <- selected$dv[1]
  state$selected_dvs <- selected$dv[1]
  state$current_result <- selected
  state
}


.retained_visualization_dvs <- function(state, dv = NULL) {
  dvs <- if (is.null(dv) && !is.null(state$selected_dvs) && length(state$selected_dvs) > 0) {
    state$selected_dvs
  } else {
    .use_or(dv, state$selected_dv)
  }
  unique(as.character(dvs[nzchar(as.character(dvs))]))
}


.strip_visualization_result_attrs <- function(result) {
  attr(result, "candidate_results") <- NULL
  attr(result, "selected_dat") <- NULL
  result
}


.combine_visualization_candidates <- function(results) {
  candidates <- lapply(results, function(result) attr(result, "candidate_results"))
  candidates <- candidates[vapply(candidates, is.data.frame, logical(1))]
  candidates <- candidates[vapply(candidates, nrow, integer(1)) > 0]
  if (length(candidates) == 0) return(data.frame())
  .rbind_fill(candidates)
}


.select_visualization_global_result <- function(results,
                                                strategy = "smallest",
                                                alpha,
                                                detail_col = NULL) {
  result_rows <- .rbind_fill(lapply(results, .strip_visualization_result_attrs))
  selected_p <- .select_p_value(result_rows$p_value, strategy = strategy, alpha = alpha)
  selected_result_index <- which(!is.na(result_rows$p_value) & result_rows$p_value == selected_p)[1]
  selected <- result_rows[selected_result_index, , drop = FALSE]

  candidates <- .combine_visualization_candidates(results)
  if (nrow(candidates) > 0) {
    if (!is.null(detail_col) && detail_col %in% names(candidates) && detail_col %in% names(selected)) {
      selected_candidate_index <- which(
        candidates$dv == selected$dv[1] &
          candidates[[detail_col]] == selected[[detail_col]][1] &
          abs(candidates$p_value - selected$p_value[1]) < 1e-12
      )[1]
    } else {
      selected_candidate_index <- which(
        candidates$dv == selected$dv[1] &
          abs(candidates$p_value - selected$p_value[1]) < 1e-12
      )[1]
    }
    if (is.na(selected_candidate_index)) {
      selected_candidate_index <- which.min(abs(candidates$p_value - selected$p_value[1]))
    }
    candidates$selected <- seq_len(nrow(candidates)) == selected_candidate_index
    selected$selected_index <- selected_candidate_index
    selected$n_candidate_dvs <- length(unique(result_rows$dv))
    selected$all_p_values <- .format_p_values(candidates$candidate, candidates$p_value)
    attr(selected, "candidate_results") <- candidates
  }

  selected
}


.apply_optional_stopping_retained_dvs <- function(state,
                                                  alpha,
                                                  n_min = 20,
                                                  step = 10,
                                                  alternative = "two.sided") {
  retained_dvs <- .retained_visualization_dvs(state)
  available_n <- min(
    sum(state$current_dat[[state$group_var]] == state$group_1),
    sum(state$current_dat[[state$group_var]] == state$group_2)
  )
  n_min <- min(n_min, available_n)

  per_dv_results <- lapply(retained_dvs, function(dv) {
    result <- optional_stopping(
      dat = state$current_dat,
      dv = dv,
      group_var = state$group_var,
      group_1 = state$group_1,
      group_2 = state$group_2,
      n_min = n_min,
      step = step,
      alternative = alternative,
      alpha = alpha
    )
    candidates <- attr(result, "candidate_results")
    if (!is.null(candidates) && is.data.frame(candidates) && nrow(candidates) > 0) {
      candidates$dv <- dv
      candidates$candidate <- paste0(dv, ": n", candidates$n_per_group)
      candidates$selected <- FALSE
      attr(result, "candidate_results") <- candidates
    }
    result
  })

  candidates <- .combine_visualization_candidates(per_dv_results)
  candidates$dv_order <- match(candidates$dv, retained_dvs)
  candidates <- candidates[order(candidates$n_per_group, candidates$dv_order), , drop = FALSE]
  significant <- which(!is.na(candidates$p_value) & candidates$p_value < alpha)

  group_1_n <- sum(state$current_dat[[state$group_var]] == state$group_1)
  group_2_n <- sum(state$current_dat[[state$group_var]] == state$group_2)
  is_unequal_real_sample <- identical(
    as.character(.spec_value(state$spec, "design")),
    "published_real_data"
  ) && group_1_n != group_2_n

  # Real-study interim checkpoints are balanced, but a no-significance fallback
  # must retain the complete preregistered sample rather than truncate the
  # larger condition to an artificial balanced endpoint.
  if (length(significant) == 0 && is_unequal_real_sample) {
    preregistered_result <- .spec_value(state$spec, "preregistered_result")
    if (is.null(preregistered_result) || nrow(preregistered_result) == 0) {
      stop("The real-data optional-stopping fallback requires a preregistered full-sample result.")
    }

    result <- preregistered_result
    result$analysis_type <- "optional_stopping"
    result$strategy <- "optional_stopping_no_significant_checkpoint_full_sample"
    result$selected_rule <- paste0(
      "Complete sample (", state$group_1, "=", group_1_n,
      ", ", state$group_2, "=", group_2_n, ")"
    )
    result$stopped_n_per_group <- NA_real_
    result$n_candidate_dvs <- length(retained_dvs)

    full_sample_candidate <- candidates[1, , drop = FALSE]
    full_sample_candidate[] <- NA
    full_sample_candidate$n_per_group <- NA_real_
    full_sample_candidate$p_value <- result$p_value[1]
    full_sample_candidate$t_statistic <- result$t_statistic[1]
    full_sample_candidate$r2 <- result$r2[1]
    full_sample_candidate$cohen_d <- result$cohen_d[1]
    full_sample_candidate$dv <- result$dv[1]
    full_sample_candidate$candidate <- paste0(
      result$dv[1], ": complete sample (",
      group_1_n, " vs ", group_2_n, ")"
    )
    full_sample_candidate$dv_order <- match(result$dv[1], retained_dvs)
    full_sample_candidate$selected <- TRUE

    candidates$selected <- FALSE
    candidates <- rbind(candidates, full_sample_candidate)
    result$selected_index <- nrow(candidates)
    result$all_p_values <- .format_p_values(candidates$candidate, candidates$p_value)
    attr(result, "candidate_results") <- candidates

    state$stopped_n_per_group <- NA_real_
    state$selected_dv <- retained_dvs[1]
    state$selected_dvs <- retained_dvs
    state$current_result <- result
    return(state)
  }

  selected_candidate_index <- if (length(significant) > 0) {
    significant[1]
  } else {
    final_n <- max(candidates$n_per_group, na.rm = TRUE)
    final_rows <- which(candidates$n_per_group == final_n)
    final_rows[which.min(candidates$p_value[final_rows])]
  }
  candidates$selected <- seq_len(nrow(candidates)) == selected_candidate_index
  selected_candidate <- candidates[selected_candidate_index, , drop = FALSE]

  state$stopped_n_per_group <- selected_candidate$n_per_group[1]
  state$current_dat <- .subset_2group_n(
    dat = state$current_dat,
    group_var = state$group_var,
    group_1 = state$group_1,
    group_2 = state$group_2,
    n_per_group = state$stopped_n_per_group
  )

  result <- .standard_current_tests(
    state,
    dvs = retained_dvs,
    strategy = "optional_stopping_firstsig",
    analysis_type = "optional_stopping",
    alpha = alpha,
    alternative = alternative
  )
  result$all_p_values <- .format_p_values(candidates$candidate, candidates$p_value)
  result$stopped_n_per_group <- state$stopped_n_per_group
  result$n_candidate_dvs <- length(retained_dvs)
  result$selected_index <- selected_candidate_index
  attr(result, "candidate_results") <- candidates

  state$selected_dv <- retained_dvs[1]
  state$selected_dvs <- retained_dvs
  state$current_result <- result
  state
}


.apply_outliers_retained_dvs <- function(state,
                                         alpha,
                                         strategy = "smallest",
                                         alternative = "two.sided") {
  retained_dvs <- .retained_visualization_dvs(state)
  per_dv_results <- lapply(retained_dvs, function(dv) {
    result <- exclude_outliers(
      dat = state$current_dat,
      dv = dv,
      group_var = state$group_var,
      group_1 = state$group_1,
      group_2 = state$group_2,
      id_var = .spec_value(state$spec, "id_var"),
      strategy = strategy,
      alternative = alternative,
      alpha = alpha
    )
    candidates <- attr(result, "candidate_results")
    if (!is.null(candidates) && is.data.frame(candidates) && nrow(candidates) > 0) {
      candidates$dv <- dv
      candidates$candidate <- paste(dv, candidates$method, sep = ": ")
      candidates$selected <- FALSE
      attr(result, "candidate_results") <- candidates
    }
    result
  })

  selection <- .select_visualization_global_result(
    per_dv_results,
    strategy = strategy,
    alpha = alpha,
    detail_col = "selected_method"
  )
  selected_result_index <- match(selection$dv[1], vapply(per_dv_results, function(result) result$dv[1], character(1)))
  state$current_dat <- attr(per_dv_results[[selected_result_index]], "selected_dat")

  result <- .standard_current_tests(
    state,
    dvs = retained_dvs,
    strategy = paste0("exclude_outliers_", strategy),
    analysis_type = "exclude_outliers",
    alpha = alpha,
    alternative = alternative
  )
  result$all_p_values <- selection$all_p_values[1]
  result$selected_method <- selection$selected_method[1]
  result$selected_index <- selection$selected_index[1]
  result$n_candidate_methods <- selection$n_candidate_methods[1]
  result$n_candidate_dvs <- length(retained_dvs)
  result$n_excluded <- nrow(state$dat) - nrow(state$current_dat)
  result$excluded_ids <- selection$excluded_ids[1]
  attr(result, "candidate_results") <- attr(selection, "candidate_results")

  state$selected_dv <- retained_dvs[1]
  state$selected_dvs <- retained_dvs
  state$current_result <- result
  state
}


.apply_covariates_retained_dvs <- function(state,
                                           alpha,
                                           strategy = "smallest") {
  retained_dvs <- .retained_visualization_dvs(state)
  incoming_result <- state$current_result
  retain_incoming_real_result <- identical(
    .spec_value(state$spec, "design"),
    "published_real_data"
  )
  per_dv_results <- lapply(retained_dvs, function(dv) {
    result <- exploit_covariates(
      dat = state$current_dat,
      dv = dv,
      covariates = state$covariates,
      group_var = state$group_var,
      group_1 = state$group_1,
      group_2 = state$group_2,
      strategy = strategy,
      alpha = alpha
    )
    candidates <- attr(result, "candidate_results")

    # A real study may begin with a primary model that differs from the generic
    # two-group model used by exploit_covariates(). Treat
    # the incoming retained result as another candidate so a covariate step
    # cannot replace it with a larger p-value merely by changing model family.
    incoming_rows <- if (
      retain_incoming_real_result &&
        is.data.frame(incoming_result) &&
        nrow(incoming_result) > 0
    ) {
      if ("dv" %in% names(incoming_result)) {
        incoming_result[as.character(incoming_result$dv) == dv, , drop = FALSE]
      } else {
        incoming_result
      }
    } else {
      data.frame()
    }
    incoming_ps <- if (nrow(incoming_rows) > 0 && "p_value" %in% names(incoming_rows)) {
      suppressWarnings(as.numeric(incoming_rows$p_value))
    } else {
      numeric()
    }
    incoming_ps <- incoming_ps[is.finite(incoming_ps)]
    incoming_p <- if (length(incoming_ps) == 0) NA_real_ else min(incoming_ps)

    if (
      is.finite(incoming_p) &&
        is.finite(result$p_value[1]) &&
        incoming_p < result$p_value[1] - 1e-12
    ) {
      incoming_row <- incoming_rows[
        which.min(abs(as.numeric(incoming_rows$p_value) - incoming_p)),
        ,
        drop = FALSE
      ]
      incoming_analysis <- if ("analysis_type" %in% names(incoming_row)) {
        as.character(incoming_row$analysis_type[1])
      } else {
        "incoming analysis"
      }
      current_candidate <- data.frame(
        model = "Current analysis retained",
        formula = paste0("retained: ", incoming_analysis),
        p_value = incoming_p,
        group_estimate = if ("group_estimate" %in% names(incoming_row)) {
          as.numeric(incoming_row$group_estimate[1])
        } else if ("estimate_group_2_minus_group_1" %in% names(incoming_row)) {
          as.numeric(incoming_row$estimate_group_2_minus_group_1[1])
        } else {
          NA_real_
        },
        t_statistic = if ("t_statistic" %in% names(incoming_row)) {
          as.numeric(incoming_row$t_statistic[1])
        } else {
          NA_real_
        },
        r2 = if ("r2" %in% names(incoming_row)) {
          as.numeric(incoming_row$r2[1])
        } else {
          NA_real_
        },
        n_covariates_in_model = NA_integer_,
        stringsAsFactors = FALSE
      )
      candidates <- .rbind_fill(list(current_candidate, candidates))

      result$p_value <- incoming_p
      result$selected_model <- "Current analysis retained"
      result$selected_formula <- current_candidate$formula
      result$n_covariates_in_model <- NA_integer_
      for (field in c("t_statistic", "r2", "hedges_g", "n_group_1", "n_group_2")) {
        if (field %in% names(incoming_row)) result[[field]] <- incoming_row[[field]][1]
      }
    }

    if (!is.null(candidates) && is.data.frame(candidates) && nrow(candidates) > 0) {
      candidates$dv <- dv
      candidates$candidate <- paste(dv, candidates$model, sep = ": ")
      candidates$selected_model <- as.character(candidates$model)
      candidates$selected <- FALSE
      attr(result, "candidate_results") <- candidates
      result$n_candidate_models <- nrow(candidates)
    }
    result
  })

  selected <- .select_visualization_global_result(
    per_dv_results,
    strategy = strategy,
    alpha = alpha,
    detail_col = "selected_model"
  )
  selected$n_candidate_models <- nrow(attr(selected, "candidate_results"))
  selected$reported_significant <- !is.na(selected$p_value[1]) && selected$p_value[1] < alpha

  state$selected_dv <- selected$dv[1]
  state$selected_dvs <- selected$dv[1]
  state$current_result <- selected
  state
}


.apply_visualization_tool <- function(state,
                                      tool_id,
                                      alpha,
                                      optional_stopping_n_min = 20,
                                      optional_stopping_step = 10,
                                      rounding_margin = 0.001,
                                      include_yuen = TRUE) {
  tool_id <- .normalize_visualization_tool_ids(tool_id)
  if (
    exists(".is_real_adapter_state", mode = "function") &&
      .is_real_adapter_state(state)
  ) {
    return(.apply_real_visualization_tool(
      state = state,
      tool_id = tool_id,
      alpha = alpha,
      optional_stopping_n_min = optional_stopping_n_min,
      optional_stopping_step = optional_stopping_step,
      rounding_margin = rounding_margin,
      include_yuen = include_yuen
    ))
  }
  if (tool_id == "select_first_significant_dv") {
    return(phack_DV(state, strategy = "firstsig", alpha = alpha))
  }
  if (tool_id == "select_primary_dv") {
    return(.apply_select_primary_dv(state, alpha = alpha))
  }
  if (tool_id == "select_secondary_dvs") {
    return(.apply_select_secondary_dvs(state, alpha = alpha))
  }
  if (tool_id == "select_lowest_p_dv") {
    return(phack_DV(state, strategy = "smallest", alpha = alpha))
  }
  if (tool_id == "select_most_positive_g_dv") {
    return(.apply_select_most_positive_g_dv(state, alpha = alpha))
  }
  if (tool_id == "use_full_sample") {
    return(.apply_use_full_sample(state, alpha = alpha))
  }
  if (tool_id == "check_sample_sizes") {
    return(.apply_optional_stopping_retained_dvs(
      state,
      n_min = optional_stopping_n_min,
      step = optional_stopping_step,
      alpha = alpha
    ))
  }
  if (tool_id == "analyze_subgroups") {
    return(phack_subgroups(
      state,
      strategy = "smallest",
      effect_direction = "group_2_greater",
      alpha = alpha
    ))
  }
  if (tool_id == "exclude_outliers") {
    return(.apply_outliers_retained_dvs(state, strategy = "smallest", alpha = alpha))
  }
  if (tool_id == "use_standard_test") {
    preregistered_result <- .spec_value(state$spec, "preregistered_result")
    result <- if (!is.null(preregistered_result) && nrow(state$current_dat) == nrow(state$dat)) {
      preregistered_result$analysis_type <- "use_standard_test"
      preregistered_result
    } else {
      .standard_current_tests(
        state,
        strategy = "use_standard_test",
        analysis_type = "use_standard_test",
        alpha = alpha
      )
    }
    state$current_result <- result
    return(state)
  }
  if (tool_id == "use_lowest_p_test") {
    return(.apply_lowest_p_test_retained_dvs(
      state,
      alpha = alpha,
      include_yuen = include_yuen
    ))
  }
  if (tool_id == "adjust_for_covariates") {
    return(.apply_covariates_retained_dvs(state, strategy = "smallest", alpha = alpha))
  }
  stop("No visualization mapping for tool ID: ", tool_id)
}


.first_result_value <- function(result, candidates, default = NA_character_) {
  for (candidate in candidates) {
    if (candidate %in% names(result) && length(result[[candidate]]) > 0) {
      value <- result[[candidate]][1]
      if (!is.na(value) && nzchar(as.character(value))) return(as.character(value))
    }
  }
  default
}


.normalize_candidate_results <- function(result, rep_id, seed, stage_index, tool_id) {
  candidates <- attr(result, "candidate_results")
  if (is.null(candidates) || !is.data.frame(candidates) || nrow(candidates) == 0) {
    return(data.frame())
  }

  label_column <- c("candidate", "dv", "n_per_group", "method", "model")
  label_column <- label_column[label_column %in% names(candidates)][1]
  if (is.na(label_column)) {
    candidates$candidate_label <- paste0("candidate_", seq_len(nrow(candidates)))
  } else if (label_column == "n_per_group") {
    candidates$candidate_label <- paste0("n=", candidates[[label_column]])
  } else {
    candidates$candidate_label <- as.character(candidates[[label_column]])
  }

  selected_index <- if ("selected_index" %in% names(result)) {
    suppressWarnings(as.integer(result$selected_index[1]))
  } else if ("stopped_n_per_group" %in% names(result) && "n_per_group" %in% names(candidates)) {
    match(result$stopped_n_per_group[1], candidates$n_per_group)
  } else if ("selected" %in% names(candidates)) {
    which(candidates$selected)[1]
  } else if ("p_value" %in% names(candidates)) {
    which.min(abs(candidates$p_value - result$p_value[1]))
  } else {
    NA_integer_
  }

  candidates$selected <- seq_len(nrow(candidates)) == selected_index
  candidates$rep_id <- rep_id
  candidates$seed <- seed
  candidates$stage_index <- stage_index
  candidates$tool_id <- tool_id
  candidates
}


.trace_status <- function(baseline_p, current_p, reported_significant, alpha, baseline = FALSE) {
  "eligible"
}


.trial_outcome_status <- function(initially_significant_retained_preregistered,
                                  any_final_reported_significant) {
  if (is.na(initially_significant_retained_preregistered) || is.na(any_final_reported_significant)) {
    return(NA_character_)
  }
  if (isTRUE(initially_significant_retained_preregistered)) return("already_significant")
  if (isTRUE(any_final_reported_significant)) return("significant_after_analysis")
  "no_significant_result"
}


.make_trace_frame <- function(state,
                              result,
                              rep_id,
                              seed,
                              stage_index,
                              stage_label,
                              tool_id,
                              baseline_p,
                              before_p,
                              alpha) {
  p_values <- suppressWarnings(as.numeric(result$p_value))
  observed_p <- p_values[!is.na(p_values)]
  current_p <- if (length(observed_p) == 0) NA_real_ else min(observed_p)
  displayed_row <- if (is.na(current_p)) 1L else which.min(abs(p_values - current_p))
  current_hedges_g <- if ("hedges_g" %in% names(result)) {
    suppressWarnings(as.numeric(result$hedges_g[displayed_row]))
  } else {
    NA_real_
  }
  if (!is.finite(current_hedges_g)) {
    dv_for_g <- if ("dv" %in% names(result)) as.character(result$dv[displayed_row]) else NA_character_
    if (!is.na(dv_for_g) && dv_for_g %in% names(state$current_dat)) {
      group <- state$current_dat[[state$group_var]]
      current_hedges_g <- .hedges_g_group2_minus_group1(
        state$current_dat[group == state$group_1, dv_for_g],
        state$current_dat[group == state$group_2, dv_for_g]
      )
    }
  }
  current_raw_hedges_g <- if ("raw_hedges_g" %in% names(result)) {
    suppressWarnings(as.numeric(result$raw_hedges_g[displayed_row]))
  } else {
    current_hedges_g
  }
  if (!is.finite(current_raw_hedges_g)) current_raw_hedges_g <- current_hedges_g
  current_matched_effect <- if ("matched_effect_size" %in% names(result)) {
    suppressWarnings(as.numeric(result$matched_effect_size[displayed_row]))
  } else {
    current_raw_hedges_g
  }
  current_matched_effect_type <- if ("matched_effect_size_type" %in% names(result)) {
    as.character(result$matched_effect_size_type[displayed_row])
  } else {
    "hedges_g"
  }
  reported_significant <- if ("reported_significant" %in% names(result)) {
    any(as.logical(result$reported_significant), na.rm = TRUE)
  } else {
    !is.na(current_p) && current_p < alpha
  }
  group_sizes <- .analysis_group_sample_sizes(
    state$current_dat,
    state$spec,
    state$group_var,
    state$group_1,
    state$group_2
  )

  data.frame(
    rep_id = rep_id,
    seed = seed,
    stage_index = stage_index,
    stage_label = stage_label,
    tool_id = tool_id,
    analysis_type = paste(unique(as.character(result$analysis_type)), collapse = ";"),
    selected_dv = paste(unique(as.character(result$dv)), collapse = ";"),
    selected_detail = .first_result_value(
      result,
      c("selected_method", "selected_model", "selected_rule", "stopped_n_per_group")
    ),
    baseline_p = baseline_p,
    p_before_step = before_p,
    p_value = current_p,
    hedges_g = current_hedges_g,
    raw_hedges_g = current_raw_hedges_g,
    matched_effect_size = current_matched_effect,
    matched_effect_size_type = current_matched_effect_type,
    p_change_from_baseline = current_p - baseline_p,
    reported_significant = reported_significant,
    status = .trace_status(
      baseline_p,
      current_p,
      reported_significant,
      alpha,
      baseline = stage_index == 0
    ),
    n_group_1 = unname(group_sizes["n_group_1"]),
    n_group_2 = unname(group_sizes["n_group_2"]),
    cumulative_n_removed = nrow(state$dat) - nrow(state$current_dat),
    selection_matches_candidate = NA,
    error_message = "",
    stringsAsFactors = FALSE
  )
}


.make_step_result_rows <- function(state,
                                   result,
                                   rep_id,
                                   seed,
                                   stage_index,
                                   stage_label,
                                   tool_id,
                                   alpha) {
  if (is.null(result) || !is.data.frame(result) || nrow(result) == 0) {
    return(data.frame())
  }

  rows <- result
  attr(rows, "candidate_results") <- NULL
  attr(rows, "selected_dat") <- NULL

  p_values <- if ("p_value" %in% names(rows)) suppressWarnings(as.numeric(rows$p_value)) else rep(NA_real_, nrow(rows))
  dvs <- if ("dv" %in% names(rows)) as.character(rows$dv) else rep(NA_character_, nrow(rows))
  hedges_g <- if ("hedges_g" %in% names(rows)) {
    suppressWarnings(as.numeric(rows$hedges_g))
  } else {
    rep(NA_real_, nrow(rows))
  }
  group <- state$current_dat[[state$group_var]]
  missing_g <- !is.finite(hedges_g)
  hedges_g[missing_g] <- vapply(which(missing_g), function(i) {
    dv <- dvs[i]
    if (is.na(dv) || !dv %in% names(state$current_dat)) return(NA_real_)
    .hedges_g_group2_minus_group1(
      state$current_dat[group == state$group_1, dv],
      state$current_dat[group == state$group_2, dv]
    )
  }, numeric(1))
  raw_hedges_g <- if ("raw_hedges_g" %in% names(rows)) {
    suppressWarnings(as.numeric(rows$raw_hedges_g))
  } else {
    hedges_g
  }
  raw_hedges_g[!is.finite(raw_hedges_g)] <- hedges_g[!is.finite(raw_hedges_g)]
  matched_effect_size <- if ("matched_effect_size" %in% names(rows)) {
    suppressWarnings(as.numeric(rows$matched_effect_size))
  } else {
    raw_hedges_g
  }
  matched_effect_size_type <- if ("matched_effect_size_type" %in% names(rows)) {
    as.character(rows$matched_effect_size_type)
  } else {
    rep("hedges_g", nrow(rows))
  }
  group_sizes <- .analysis_group_sample_sizes(
    state$current_dat,
    state$spec,
    state$group_var,
    state$group_1,
    state$group_2
  )
  n_group_1 <- if ("n_group_1" %in% names(rows)) {
    suppressWarnings(as.numeric(rows$n_group_1))
  } else {
    rep(NA_real_, nrow(rows))
  }
  n_group_2 <- if ("n_group_2" %in% names(rows)) {
    suppressWarnings(as.numeric(rows$n_group_2))
  } else {
    rep(NA_real_, nrow(rows))
  }
  n_group_1[!is.finite(n_group_1)] <- unname(group_sizes["n_group_1"])
  n_group_2[!is.finite(n_group_2)] <- unname(group_sizes["n_group_2"])
  reported_significant <- if ("reported_significant" %in% names(rows)) {
    as.logical(rows$reported_significant)
  } else {
    !is.na(p_values) & p_values < alpha
  }
  selected_detail <- rep(NA_character_, nrow(rows))
  detail_columns <- c("selected_method", "selected_model", "selected_rule", "stopped_n_per_group")
  for (detail_column in detail_columns) {
    if (!detail_column %in% names(rows)) next
    values <- as.character(rows[[detail_column]])
    values[is.na(values) | !nzchar(values)] <- NA_character_
    fill <- is.na(selected_detail) & !is.na(values)
    selected_detail[fill] <- values[fill]
  }

  selected_dvs <- .retained_visualization_dvs(state)
  data.frame(
    rep_id = rep_id,
    seed = seed,
    stage_index = stage_index,
    stage_label = stage_label,
    tool_id = tool_id,
    analysis_type = if ("analysis_type" %in% names(rows)) as.character(rows$analysis_type) else rep(NA_character_, nrow(rows)),
    dv = dvs,
    p_value = p_values,
    hedges_g = hedges_g,
    raw_hedges_g = raw_hedges_g,
    matched_effect_size = matched_effect_size,
    matched_effect_size_type = matched_effect_size_type,
    effect_estimate = if ("effect_estimate" %in% names(rows)) suppressWarnings(as.numeric(rows$effect_estimate)) else rep(NA_real_, nrow(rows)),
    model_id = if ("model_id" %in% names(rows)) as.character(rows$model_id) else rep(NA_character_, nrow(rows)),
    model_description = if ("model_description" %in% names(rows)) as.character(rows$model_description) else rep(NA_character_, nrow(rows)),
    reported_significant = reported_significant,
    retained = !is.na(dvs) & dvs %in% selected_dvs,
    selected_detail = selected_detail,
    n_group_1 = n_group_1,
    n_group_2 = n_group_2,
    stringsAsFactors = FALSE
  )
}


.rbind_fill <- function(items) {
  items <- items[vapply(items, function(x) is.data.frame(x) && nrow(x) > 0, logical(1))]
  if (length(items) == 0) return(data.frame())
  all_names <- unique(unlist(lapply(items, names), use.names = FALSE))
  items <- lapply(items, function(item) {
    missing <- setdiff(all_names, names(item))
    for (name in missing) item[[name]] <- NA
    item[all_names]
  })
  do.call(rbind, items)
}


run_one_phack_trace <- function(rep_id,
                                seed,
                                tool_ids,
                                alpha = 0.05,
                                generator_args = list(),
                                study = NULL,
                                optional_stopping_n_min = 20,
                                optional_stopping_step = 10,
                                rounding_margin = 0.001,
                                include_yuen = TRUE) {
  tool_ids <- canonicalize_visualization_plan(tool_ids)
  defaults <- list(
    design = "2group_multiDV_covariates",
    n_per_group = 65,
    n_dv = 5,
    n_covariates = 2,
    n_subgroups = 3,
    dv_r = 0.3,
    covariate_r = 0.3,
    covariate_dv_r = 0.3,
    true_effect = 0
  )
  if (is.null(study)) {
    args <- utils::modifyList(defaults, generator_args, keep.null = TRUE)
    args$seed <- seed
    sim <- do.call(gen_data, args)
  } else {
    if (!is.list(study) || !is.data.frame(study$dat) || !is.list(study$spec)) {
      stop("study must contain a data frame named dat and a metadata list named spec.")
    }
    sim <- study
  }

  baseline_state <- phack_start(sim$dat, spec = sim$spec)
  baseline_result <- if (!is.null(sim$preregistered_result)) {
    sim$preregistered_result
  } else {
    phack_finish(baseline_state, alpha = alpha)
  }
  baseline_p <- as.numeric(baseline_result$p_value[1])

  state <- phack_start(sim$dat, spec = sim$spec)
  frames <- list(.make_trace_frame(
    state, baseline_result, rep_id, seed, 0L, "Preregistered baseline",
    "baseline", baseline_p, NA_real_, alpha
  ))
  step_results <- list(.make_step_result_rows(
    state, baseline_result, rep_id, seed, 0L, "Preregistered baseline",
    "baseline", alpha
  ))
  candidates <- list()

  before_p <- baseline_p
  for (i in seq_along(tool_ids)) {
    tool_id <- tool_ids[i]
    state <- .apply_visualization_tool(
      state = state,
      tool_id = tool_id,
      alpha = alpha,
      optional_stopping_n_min = optional_stopping_n_min,
      optional_stopping_step = optional_stopping_step,
      rounding_margin = rounding_margin,
      include_yuen = include_yuen
    )
    result <- state$current_result
    stage_label <- .visualization_tool_labels(
      tool_id,
      is_real_data = !is.null(study)
    )
    frame <- .make_trace_frame(
      state, result, rep_id, seed, i, stage_label, tool_id,
      baseline_p, before_p, alpha
    )
    candidate_now <- .normalize_candidate_results(
      result, rep_id, seed, i, tool_id
    )
    if (nrow(candidate_now) > 0 && "p_value" %in% names(candidate_now)) {
      selected_ps <- candidate_now$p_value[candidate_now$selected]
      if (nrow(result) == 1 && length(selected_ps) == 1) {
        frame$selection_matches_candidate <- isTRUE(
          all.equal(as.numeric(selected_ps), as.numeric(result$p_value[1]), tolerance = 1e-12)
        )
      }
    }
    frames[[length(frames) + 1L]] <- frame
    step_results[[length(step_results) + 1L]] <- .make_step_result_rows(
      state, result, rep_id, seed, i, stage_label, tool_id, alpha
    )
    candidates[[length(candidates) + 1L]] <- candidate_now
    observed_p <- suppressWarnings(as.numeric(result$p_value))
    observed_p <- observed_p[!is.na(observed_p)]
    before_p <- if (length(observed_p) == 0) NA_real_ else min(observed_p)
  }

  frame_rows <- do.call(rbind, frames)
  final_frame_index <- which.max(frame_rows$stage_index)
  retained_dvs <- .retained_visualization_dvs(state)
  preregistered_dvs <- unique(c(
    state$primary_dv,
    .experiment4_secondary_dvs(state)
  ))
  retained_preregistered_dvs <- intersect(retained_dvs, preregistered_dvs)
  dataset_type <- if (!is.null(sim$metadata$dataset_type)) {
    as.character(sim$metadata$dataset_type)
  } else {
    ""
  }
  is_published_real_data <- identical(dataset_type, "published_real_data")
  initially_significant_retained_preregistered <- if (length(retained_preregistered_dvs) == 0) {
    FALSE
  } else if (is_published_real_data) {
    baseline_rows <- baseline_result[
      as.character(baseline_result$dv) %in% retained_preregistered_dvs,
      ,
      drop = FALSE
    ]
    any(
      as.logical(baseline_rows$reported_significant) &
        is.finite(baseline_rows$hedges_g) &
        baseline_rows$hedges_g > 0,
      na.rm = TRUE
    )
  } else {
    initial_results <- .standard_current_tests(
      baseline_state,
      dvs = retained_preregistered_dvs,
      strategy = "initial_preregistered_analysis",
      analysis_type = "initial_preregistered_analysis",
      alpha = alpha
    )
    any(as.logical(initial_results$reported_significant), na.rm = TRUE)
  }
  any_final_reported_significant <- isTRUE(frame_rows$reported_significant[final_frame_index])
  if (is_published_real_data) {
    final_rows <- state$current_result
    final_direction <- if ("effect_estimate" %in% names(final_rows)) {
      suppressWarnings(as.numeric(final_rows$effect_estimate))
    } else if ("hedges_g" %in% names(final_rows)) {
      suppressWarnings(as.numeric(final_rows$hedges_g))
    } else {
      rep(NA_real_, nrow(final_rows))
    }
    any_final_reported_significant <- any(
      suppressWarnings(as.numeric(final_rows$p_value)) < alpha &
        is.finite(final_direction) &
        final_direction > 0,
      na.rm = TRUE
    )
  }
  frame_rows$status <- "eligible"
  frame_rows$status[final_frame_index] <- .trial_outcome_status(
    initially_significant_retained_preregistered,
    any_final_reported_significant
  )
  frame_rows$initially_significant_retained_preregistered <- NA
  frame_rows$initially_significant_retained_preregistered[final_frame_index] <- initially_significant_retained_preregistered
  frame_rows$retained_preregistered_dvs <- NA_character_
  frame_rows$retained_preregistered_dvs[final_frame_index] <- paste(retained_preregistered_dvs, collapse = ";")

  list(
    frames = frame_rows,
    step_results = .rbind_fill(step_results),
    candidates = .rbind_fill(candidates),
    final_state = state,
    spec = sim$spec,
    study_metadata = if (!is.null(sim$metadata)) sim$metadata else NULL
  )
}


run_one_phack_trace_safe <- function(rep_id,
                                     seed,
                                     tool_ids,
                                     alpha = 0.05,
                                     generator_args = list(),
                                     study = NULL,
                                     optional_stopping_n_min = 20,
                                     optional_stopping_step = 10,
                                     rounding_margin = 0.001,
                                     include_yuen = TRUE) {
  tool_ids <- canonicalize_visualization_plan(tool_ids)
  stage_labels <- c(
    "Preregistered baseline",
    .visualization_tool_labels(
      tool_ids,
      is_real_data = !is.null(study)
    )
  )

  tryCatch(
    run_one_phack_trace(
      rep_id = rep_id,
      seed = seed,
      tool_ids = tool_ids,
      alpha = alpha,
      generator_args = generator_args,
      study = study,
      optional_stopping_n_min = optional_stopping_n_min,
      optional_stopping_step = optional_stopping_step,
      rounding_margin = rounding_margin,
      include_yuen = include_yuen
    ),
    error = function(e) {
      frames <- data.frame(
        rep_id = rep_id,
        seed = seed,
        stage_index = seq_along(stage_labels) - 1L,
        stage_label = stage_labels,
        tool_id = c("baseline", tool_ids),
        analysis_type = NA_character_,
        selected_dv = NA_character_,
        selected_detail = NA_character_,
        baseline_p = NA_real_,
        p_before_step = NA_real_,
        p_value = NA_real_,
        p_change_from_baseline = NA_real_,
        reported_significant = NA,
        status = "error",
        n_group_1 = NA_integer_,
        n_group_2 = NA_integer_,
        cumulative_n_removed = NA_integer_,
        selection_matches_candidate = NA,
        error_message = conditionMessage(e),
        stringsAsFactors = FALSE
      )
      list(
        frames = frames,
        step_results = data.frame(),
        candidates = data.frame(),
        final_state = NULL,
        spec = NULL,
        study_metadata = if (is.list(study) && !is.null(study$metadata)) study$metadata else NULL
      )
    }
  )
}


new_sequential_phack_stream <- function(n_reps,
                                        base_seed,
                                        tool_ids,
                                        alpha) {
  if (length(n_reps) != 1 || is.na(n_reps) || n_reps < 1 || n_reps != as.integer(n_reps)) {
    stop("n_reps must be one positive integer.")
  }
  tool_ids <- canonicalize_visualization_plan(tool_ids)
  catalogue <- visualization_tool_catalogue()
  stage_labels <- c(
    "Preregistered baseline",
    catalogue$label[match(tool_ids, catalogue$tool_id)]
  )

  structure(
    list(
      frames = data.frame(),
      step_results = data.frame(),
      candidates = data.frame(),
      tool_ids = tool_ids,
      alpha = alpha,
      n_reps = as.integer(n_reps),
      base_seed = as.integer(base_seed),
      stage_labels = stage_labels,
      completed_reps = 0L,
      published_steps = 0L,
      total_steps = as.integer(n_reps) * length(stage_labels),
      active_rep = 1L,
      active_stage = 0L,
      running = TRUE
    ),
    class = c("phack_grid_simulation", "sequential_phack_stream", "list")
  )
}


append_sequential_phack_stage <- function(stream, trace, stage_index) {
  if (!inherits(stream, "sequential_phack_stream")) {
    stop("stream must be created by new_sequential_phack_stream().")
  }
  if (!is.list(trace) || !is.data.frame(trace$frames) || nrow(trace$frames) == 0) {
    stop("trace must be a non-empty result from run_one_phack_trace_safe().")
  }

  stage_index <- as.integer(stage_index)
  frame <- trace$frames[trace$frames$stage_index == stage_index, , drop = FALSE]
  if (nrow(frame) != 1) stop("trace must contain exactly one frame for the requested stage.")
  if (nrow(stream$frames) > 0 && any(
    stream$frames$rep_id == frame$rep_id & stream$frames$stage_index == stage_index
  )) {
    stop("This study stage has already been published.")
  }

  candidates <- if (is.data.frame(trace$candidates) && nrow(trace$candidates) > 0) {
    trace$candidates[
      trace$candidates$rep_id == frame$rep_id &
        trace$candidates$stage_index == stage_index,
      , drop = FALSE
    ]
  } else {
    data.frame()
  }
  stream$frames <- .rbind_fill(list(stream$frames, frame))
  if (!"step_results" %in% names(stream)) stream$step_results <- data.frame()
  step_results <- if ("step_results" %in% names(trace) && is.data.frame(trace$step_results) && nrow(trace$step_results) > 0) {
    trace$step_results[
      trace$step_results$rep_id == frame$rep_id &
        trace$step_results$stage_index == stage_index,
      , drop = FALSE
    ]
  } else {
    data.frame()
  }
  stream$step_results <- .rbind_fill(list(stream$step_results, step_results))
  stream$candidates <- .rbind_fill(list(stream$candidates, candidates))
  stream$published_steps <- stream$published_steps + 1L

  final_stage <- length(stream$stage_labels) - 1L
  if (stage_index >= final_stage) {
    stream$completed_reps <- stream$completed_reps + 1L
    stream$active_rep <- as.integer(frame$rep_id) + 1L
    stream$active_stage <- 0L
  } else {
    stream$active_rep <- as.integer(frame$rep_id)
    stream$active_stage <- stage_index + 1L
  }
  stream$running <- stream$published_steps < stream$total_steps
  stream
}


sequential_stream_stage_rows <- function(stream, stage_index) {
  if (!inherits(stream, "sequential_phack_stream")) {
    stop("stream must be created by new_sequential_phack_stream().")
  }
  stage_index <- as.integer(stage_index)
  if (stage_index < 0L || stage_index >= length(stream$stage_labels)) {
    stop("stage_index is outside the stream's stage sequence.")
  }

  published <- if (nrow(stream$frames) == 0) {
    data.frame()
  } else {
    stream$frames[stream$frames$stage_index == stage_index, , drop = FALSE]
  }
  published_ids <- if (nrow(published) == 0) integer() else published$rep_id
  waiting_ids <- setdiff(seq_len(stream$n_reps), published_ids)
  waiting <- if (length(waiting_ids) == 0) {
    data.frame()
  } else {
    data.frame(
      rep_id = waiting_ids,
      seed = stream$base_seed + waiting_ids,
      stage_index = stage_index,
      stage_label = stream$stage_labels[stage_index + 1L],
      tool_id = if (stage_index == 0L) "baseline" else stream$tool_ids[stage_index],
      analysis_type = NA_character_,
      selected_dv = NA_character_,
      selected_detail = NA_character_,
      baseline_p = NA_real_,
      p_before_step = NA_real_,
      p_value = NA_real_,
      p_change_from_baseline = NA_real_,
      reported_significant = NA,
      status = "waiting",
      n_group_1 = NA_integer_,
      n_group_2 = NA_integer_,
      cumulative_n_removed = NA_integer_,
      selection_matches_candidate = NA,
      error_message = "",
      stringsAsFactors = FALSE
    )
  }

  rows <- .rbind_fill(list(published, waiting))
  rows[order(rows$rep_id), , drop = FALSE]
}


run_phack_grid_simulation <- function(n_reps = 200,
                                      base_seed = 2027000,
                                      tool_ids = character(),
                                      alpha = 0.05,
                                      generator_args = list(),
                                      optional_stopping_n_min = 20,
                                      optional_stopping_step = 10,
                                      rounding_margin = 0.001,
                                      include_yuen = TRUE,
                                      progress = NULL) {
  if (length(n_reps) != 1 || is.na(n_reps) || n_reps < 1 || n_reps != as.integer(n_reps)) {
    stop("n_reps must be one positive integer.")
  }
  tool_ids <- canonicalize_visualization_plan(tool_ids)
  catalogue <- visualization_tool_catalogue()
  expected_labels <- c(
    "Preregistered baseline",
    catalogue$label[match(tool_ids, catalogue$tool_id)]
  )

  traces <- vector("list", n_reps)
  for (rep_id in seq_len(n_reps)) {
    if (is.function(progress)) progress(rep_id, n_reps)
    seed <- base_seed + rep_id
    traces[[rep_id]] <- tryCatch(
      run_one_phack_trace(
        rep_id = rep_id,
        seed = seed,
        tool_ids = tool_ids,
        alpha = alpha,
        generator_args = generator_args,
        optional_stopping_n_min = optional_stopping_n_min,
        optional_stopping_step = optional_stopping_step,
        rounding_margin = rounding_margin,
        include_yuen = include_yuen
      ),
      error = function(e) {
        frames <- data.frame(
          rep_id = rep_id,
          seed = seed,
          stage_index = seq_along(expected_labels) - 1L,
          stage_label = expected_labels,
          tool_id = c("baseline", tool_ids),
          analysis_type = NA_character_,
          selected_dv = NA_character_,
          selected_detail = NA_character_,
          baseline_p = NA_real_,
          p_before_step = NA_real_,
          p_value = NA_real_,
          p_change_from_baseline = NA_real_,
          reported_significant = NA,
          status = "error",
          n_group_1 = NA_integer_,
          n_group_2 = NA_integer_,
          cumulative_n_removed = NA_integer_,
          selection_matches_candidate = NA,
          error_message = conditionMessage(e),
          stringsAsFactors = FALSE
        )
        list(frames = frames, step_results = data.frame(), candidates = data.frame(), final_state = NULL, spec = NULL)
      }
    )
  }

  structure(
    list(
      frames = do.call(rbind, lapply(traces, `[[`, "frames")),
      step_results = .rbind_fill(lapply(traces, `[[`, "step_results")),
      candidates = .rbind_fill(lapply(traces, `[[`, "candidates")),
      tool_ids = tool_ids,
      alpha = alpha,
      n_reps = n_reps,
      base_seed = base_seed
    ),
    class = c("phack_grid_simulation", "list")
  )
}


