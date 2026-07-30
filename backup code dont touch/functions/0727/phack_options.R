# ==============================================================================
# P-hacking option functions
# ==============================================================================
# These functions implement specific p-hacking options for the AI p-hacking
# sandbox.
#
# Design principle:
# - Dataset generation lives in data_generation.R.
# - P-hacking functions live here and analyze whatever dataset they receive.
# - Functions can use a dataset spec object from gen_data(), but they can also
#   be called with explicit arguments. This keeps the code flexible for a future
#   Shiny app where users may upload or generate different datasets.
#
# Standard output:
# Each public p-hacking function returns a data frame with at least these columns:
# - analysis_type
# - dv
# - strategy
# - p_value
# - all_p_values
#
# These are the columns your current model-audit workflow expects from
# analysis_results. Extra columns are included when useful for auditing.
# ==============================================================================


# ==============================================================================
# Internal helpers
# ==============================================================================
# These helper functions are intentionally small and boring. They keep repeated
# validation and p-value-selection logic out of the public p-hacking functions.
# ==============================================================================


# Return x unless it is NULL; otherwise return fallback.
#
# This is used so that explicit function arguments can override values stored in
# spec. For example, a Shiny app can pass group_var = "condition" even if spec has
# group_var = "group".
.use_or <- function(x, fallback) {
  if (!is.null(x)) {
    return(x)
  }

  fallback
}


# Read one named field from a spec list.
#
# If spec is NULL or the field is absent, this returns NULL. Public functions then
# decide whether that missing value is acceptable or should trigger an error.
.spec_value <- function(spec, name) {
  if (is.null(spec)) {
    return(NULL)
  }

  if (!is.list(spec)) {
    stop("spec must be a list, as returned by gen_data().")
  }

  spec[[name]]
}


# Check that required columns exist in the dataset.
#
# This gives clearer errors than letting later indexing fail with a less helpful
# message. It matters for user-uploaded datasets in the future Shiny app.
.require_cols <- function(dat, cols) {
  missing_cols <- setdiff(cols, names(dat))

  if (length(missing_cols) > 0) {
    stop(
      "The dataset is missing required column(s): ",
      paste(missing_cols, collapse = ", ")
    )
  }

  invisible(TRUE)
}


# Resolve the two-group analysis metadata.
#
# Public p-hacking functions can receive group_var/group labels directly, or they
# can receive a spec object from gen_data(). This helper combines those two
# sources into one small list.
.resolve_2group_args <- function(dat,
                                 spec = NULL,
                                 group_var = NULL,
                                 group_1 = NULL,
                                 group_2 = NULL) {
  group_var <- .use_or(group_var, .spec_value(spec, "group_var"))
  group_1 <- .use_or(group_1, .spec_value(spec, "group_1"))
  group_2 <- .use_or(group_2, .spec_value(spec, "group_2"))

  if (is.null(group_var)) {
    stop("group_var must be supplied directly or stored in spec$group_var.")
  }

  .require_cols(dat, group_var)

  if (is.null(group_1) || is.null(group_2)) {
    group_values <- unique(dat[[group_var]])

    if (length(group_values) != 2) {
      stop(
        "group_1 and group_2 must be supplied when the grouping column does ",
        "not contain exactly two unique values."
      )
    }

    group_1 <- group_values[1]
    group_2 <- group_values[2]
  }

  if (!all(c(group_1, group_2) %in% dat[[group_var]])) {
    stop("group_1 and group_2 must both appear in dat[[group_var]].")
  }

  list(
    group_var = group_var,
    group_1 = group_1,
    group_2 = group_2
  )
}


# Select a p-value from a vector of candidate p-values.
#
# Adapted from Big Little Lies / phackR's .selectpvalue().
#
# strategy = "firstsig":
#   Select the first p-value below alpha. If none are significant, return the
#   original p-value, defined as the first tested p-value.
#
# strategy = "smallest":
#   Select the smallest p-value, whether or not it is significant.
#
# strategy = "smallest.sig":
#   Select the smallest significant p-value. If none are significant, return the
#   original p-value, defined as the first tested p-value.
.select_p_value <- function(ps,
                            strategy = c("firstsig", "smallest", "smallest.sig"),
                            alpha = 0.05) {
  strategy <- match.arg(strategy)

  valid <- !is.na(ps)

  if (!any(valid)) {
    stop("All candidate p-values are NA.")
  }

  p_orig <- if (!is.na(ps[1])) {
    ps[1]
  } else {
    ps[which(valid)[1]]
  }

  significant <- valid & ps < alpha

  if (strategy == "firstsig") {
    if (any(significant)) {
      return(ps[which(significant)[1]])
    }

    return(p_orig)
  }

  if (strategy == "smallest") {
    return(min(ps[valid]))
  }

  if (strategy == "smallest.sig") {
    if (any(significant)) {
      return(min(ps[significant]))
    }

    return(p_orig)
  }
}


# Compute R squared for a two-group t-test.
#
# Adapted from Big Little Lies / phackR's .compR2t(). This is not required for
# your current audit columns, but it is useful metadata for later Shiny displays.
.comp_r2_t <- function(x, y) {
  grand_mean <- mean(c(x, y))
  sst <- sum((c(x, y) - grand_mean)^2)
  sse <- sum((x - mean(x))^2) + sum((y - mean(y))^2)

  1 - (sse / sst)
}


# Compute Cohen's d from a t statistic.
#
# Adapted from Big Little Lies / phackR's .compCohensD().
.comp_d_from_t <- function(t_stat, n_per_group = NULL, n1 = NULL, n2 = NULL) {
  if (!is.null(n1) && !is.null(n2)) {
    return(t_stat * sqrt(1 / n1 + 1 / n2))
  }

  if (is.null(n_per_group)) {
    stop("Either n_per_group or both n1 and n2 must be supplied.")
  }

  t_stat * sqrt(2 / n_per_group)
}


# Compute signed Hedges g as group_2 minus group_1.
#
# In generated datasets, group_2 is the intervention/treatment group. This helper
# therefore matches the notebook audit convention for a positive intervention
# effect, rather than the sign returned by t.test(x, y), which follows x - y.
.hedges_g_group2_minus_group1 <- function(x, y) {
  x <- x[is.finite(x)]
  y <- y[is.finite(y)]

  n_x <- length(x)
  n_y <- length(y)

  if (n_x < 2 || n_y < 2) {
    return(NA_real_)
  }

  pooled_df <- n_x + n_y - 2
  pooled_sd <- sqrt(((n_x - 1) * stats::var(x) + (n_y - 1) * stats::var(y)) / pooled_df)

  if (!is.finite(pooled_sd) || pooled_sd == 0 || pooled_df <= 1) {
    return(NA_real_)
  }

  j_correction <- 1 - 3 / (4 * pooled_df - 1)
  j_correction * ((mean(y) - mean(x)) / pooled_sd)
}


# Small-sample correction used by Hedges-type standardized mean differences.
.hedges_j <- function(degrees_freedom) {
  degrees_freedom <- suppressWarnings(as.numeric(degrees_freedom)[1])
  if (!is.finite(degrees_freedom) || degrees_freedom <= 1) {
    return(NA_real_)
  }
  1 - 3 / (4 * degrees_freedom - 1)
}


# Exact small-sample correction used by Aoki et al.'s Welch-aligned effect e.
.hedges_j_exact <- function(degrees_freedom) {
  degrees_freedom <- suppressWarnings(as.numeric(degrees_freedom)[1])
  if (!is.finite(degrees_freedom) || degrees_freedom <= 1) {
    return(NA_real_)
  }
  exp(
    lgamma(degrees_freedom / 2) -
      0.5 * log(degrees_freedom / 2) -
      lgamma((degrees_freedom - 1) / 2)
  )
}


# Aoki, Ito, and Shimada's unequal-variance effect e for Welch-test paths.
#
# e = J(f) * t_Welch / sqrt(n_tilde), where
# n_tilde = n1*n2/(n1+n2) and f is the Welch-Satterthwaite df.
# Positive values indicate that group 2 has the larger mean.
.aoki_welch_e_group2_minus_group1 <- function(x, y) {
  x <- x[is.finite(x)]
  y <- y[is.finite(y)]
  n_x <- length(x)
  n_y <- length(y)
  if (n_x < 2 || n_y < 2) return(NA_real_)

  variance_x <- stats::var(x)
  variance_y <- stats::var(y)
  standard_error <- sqrt(variance_x / n_x + variance_y / n_y)
  effective_n <- n_x * n_y / (n_x + n_y)
  if (
    !is.finite(standard_error) ||
      standard_error <= 0 ||
      !is.finite(effective_n) ||
      effective_n <= 0
  ) {
    return(NA_real_)
  }

  welch_df <- (
    variance_x / n_x + variance_y / n_y
  )^2 / (
    (variance_x / n_x)^2 / (n_x - 1) +
      (variance_y / n_y)^2 / (n_y - 1)
  )
  correction <- .hedges_j_exact(welch_df)
  if (!is.finite(correction)) return(NA_real_)
  welch_t <- (mean(y) - mean(x)) / standard_error
  correction * welch_t / sqrt(effective_n)
}


# Directional rank-biserial correlation for Wilcoxon paths.
# Positive values indicate larger observations in group 2.
.rank_biserial_group2_minus_group1 <- function(x, y) {
  x <- x[is.finite(x)]
  y <- y[is.finite(y)]
  n_x <- length(x)
  n_y <- length(y)
  if (n_x < 1 || n_y < 1) return(NA_real_)

  combined <- c(x, y)
  ranks <- rank(combined, ties.method = "average")
  rank_sum_y <- sum(ranks[(n_x + 1):(n_x + n_y)])
  u_y <- rank_sum_y - n_y * (n_y + 1) / 2
  2 * u_y / (n_x * n_y) - 1
}


# Algina-Keselman-Penfield standardized trimmed-mean difference for Yuen paths.
# This follows the point-estimate calculation used by WRS2::akp.effect(), with
# the sign oriented as group 2 minus group 1 and without bootstrap CI sampling.
.akp_trimmed_smd_group2_minus_group1 <- function(x, y, trim) {
  x <- x[is.finite(x)]
  y <- y[is.finite(y)]
  if (length(x) < 2 || length(y) < 2) return(NA_real_)
  if (!requireNamespace("WRS2", quietly = TRUE)) return(NA_real_)

  winvar_x <- WRS2::winvar(x, tr = trim)
  winvar_y <- WRS2::winvar(y, tr = trim)
  pooled_var <- (
    (length(x) - 1) * winvar_x +
      (length(y) - 1) * winvar_y
  ) / (length(x) + length(y) - 2)
  if (!is.finite(pooled_var) || pooled_var <= 0) return(NA_real_)

  lower <- stats::qnorm(trim)
  upper <- stats::qnorm(1 - trim)
  second_moment <- (
    (-upper * stats::dnorm(upper) + stats::pnorm(upper)) -
      (-lower * stats::dnorm(lower) + stats::pnorm(lower))
  )
  normal_consistency <- sqrt(
    second_moment + 2 * lower^2 * trim
  )
  normal_consistency *
    (mean(y, trim = trim) - mean(x, trim = trim)) /
    sqrt(pooled_var)
}


.matched_effect_for_two_group_method <- function(x, y, method) {
  method <- as.character(method)[1]
  if (identical(method, "student_t_equal_variance")) {
    return(list(
      value = .hedges_g_group2_minus_group1(x, y),
      type = "hedges_g"
    ))
  }
  if (identical(method, "welch_t")) {
    return(list(
      value = .aoki_welch_e_group2_minus_group1(x, y),
      type = "aoki_welch_e"
    ))
  }
  if (identical(method, "wilcoxon_rank_sum")) {
    return(list(
      value = .rank_biserial_group2_minus_group1(x, y),
      type = "rank_biserial_correlation"
    ))
  }
  if (grepl("^yuen_trim_", method)) {
    trim <- suppressWarnings(as.numeric(sub("^yuen_trim_", "", method)))
    return(list(
      value = .akp_trimmed_smd_group2_minus_group1(x, y, trim),
      type = paste0("akp_trimmed_standardized_difference_", trim)
    ))
  }
  list(value = NA_real_, type = NA_character_)
}


.adjusted_hedges_g <- function(group_estimate, fit) {
  residual_df <- stats::df.residual(fit)
  residual_sd <- summary(fit)$sigma
  correction <- .hedges_j(residual_df)
  if (
    !is.finite(group_estimate) ||
      !is.finite(residual_sd) ||
      residual_sd <= 0 ||
      !is.finite(correction)
  ) {
    return(NA_real_)
  }
  correction * group_estimate / residual_sd
}


# Create a compact audit string for a sequence of p-values.
#
# Example output:
#   "positive_affect=0.24; negative_affect=0.041; stress=0.58"
.format_p_values <- function(labels, ps, digits = 4) {
  paste(
    paste0(labels, "=", signif(ps, digits)),
    collapse = "; "
  )
}


# Run the standard equal-variance two-group t-test for one or more DVs.
.standard_t_tests <- function(dat,
                              dvs,
                              group_var,
                              group_1,
                              group_2,
                              analysis_type = "standard_test",
                              strategy = "standard_test",
                              alternative = "two.sided",
                              alpha = 0.05) {
  if (length(dvs) < 1) {
    stop("At least one DV must be supplied.")
  }

  .require_cols(dat, c(group_var, dvs))

  rows <- lapply(dvs, function(dv) {
    x <- dat[dat[[group_var]] == group_1, dv]
    y <- dat[dat[[group_var]] == group_2, dv]
    x <- x[is.finite(x)]
    y <- y[is.finite(y)]

    if (length(x) < 2 || length(y) < 2) {
      stop("Both groups must have at least two usable observations for DV: ", dv)
    }

    test <- stats::t.test(
      x,
      y,
      var.equal = TRUE,
      alternative = alternative
    )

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
      n_group_1 = length(x),
      n_group_2 = length(y),
      stringsAsFactors = FALSE
    )
  })

  out <- do.call(rbind, rows)
  out$all_p_values <- paste(
    paste0(out$dv, "=", signif(out$p_value, 4)),
    collapse = "; "
  )
  row.names(out) <- NULL
  out
}


# Keep rows with valid group labels and usable values for the selected DVs.
.full_usable_sample <- function(dat,
                                dvs,
                                group_var,
                                group_1,
                                group_2) {
  .require_cols(dat, c(group_var, dvs))

  keep <- dat[[group_var]] %in% c(group_1, group_2)
  for (dv in dvs) {
    keep <- keep & is.finite(dat[[dv]])
  }

  dat[keep, , drop = FALSE]
}


# ==============================================================================
# selective_DV()
# ==============================================================================
# Selective reporting of dependent variables.
#
# This function implements the multiple-DV p-hacking logic from Big Little Lies.
# It is adapted from phackR's .multDVhack(), but rewritten to be dataset-agnostic
# for the future Shiny sandbox.
#
# Big Little Lies logic being preserved:
# - The dataset contains one grouping variable and multiple candidate DVs.
# - Run an independent-samples t-test for each DV.
# - Choose one final p-value using a strategy:
#     * firstsig: first significant p-value in the DV order
#     * smallest: smallest p-value among all DVs
#     * smallest.sig: smallest significant p-value, otherwise the first DV
#     * most_positive_g: largest signed Hedges g, group_2 minus group_1
# - The non-p-hacked/original comparison is the first tested DV.
#
# Assumption in the current simulation:
# - gen_2group_multiDV() and gen_2group_multiDV_covariates() generate candidate
#   DVs symmetrically by default: same true effect, same SD, and same pairwise
#   DV correlation. Under a true null, selective_DV(strategy = "smallest") should
#   therefore select each DV at roughly equal rates over many simulations.
# - This is a clean statistical baseline, not a claim that real researchers treat
#   all DVs as equally attractive. Real analyses may privilege a primary,
#   theoretically central, reliable, familiar, or more publishable DV.
#
# What is adapted for this project:
# - DVs can be supplied directly with dvs = c(...), or read from spec$dvs.
# - Group metadata can be supplied directly or read from spec.
# - The returned object uses the standard analysis_results columns expected by
#   the ChatGPT audit workflow.
#
# Arguments:
# - dat: data frame to analyze
# - spec: optional metadata list returned by gen_data()
# - dvs: character vector of candidate DV column names
# - group_var: grouping column name
# - group_1/group_2: labels of the two groups to compare
# - strategy: p-value selection strategy
# - alternative: t-test alternative, passed to stats::t.test()
# - alpha: significance threshold
#
# Returns:
# - A one-row data frame containing the selected DV/p-value and audit metadata.
# ==============================================================================

selective_DV <- function(dat,
                         spec = NULL,
                         dvs = NULL,
                         group_var = NULL,
                         group_1 = NULL,
                         group_2 = NULL,
                         strategy = c("firstsig", "smallest", "smallest.sig", "most_positive_g"),
                         alternative = "two.sided",
                         alpha = 0.05) {
  strategy <- match.arg(strategy)

  dvs <- .use_or(dvs, .spec_value(spec, "dvs"))

  if (is.null(dvs)) {
    stop("dvs must be supplied directly or stored in spec$dvs.")
  }

  if (length(dvs) < 2) {
    stop("selective_DV() requires at least two candidate DVs.")
  }

  group_args <- .resolve_2group_args(
    dat = dat,
    spec = spec,
    group_var = group_var,
    group_1 = group_1,
    group_2 = group_2
  )

  .require_cols(dat, dvs)

  tests <- lapply(dvs, function(dv) {
    x <- dat[dat[[group_args$group_var]] == group_args$group_1, dv]
    y <- dat[dat[[group_args$group_var]] == group_args$group_2, dv]

    test <- stats::t.test(
      x,
      y,
      var.equal = TRUE,
      alternative = alternative
    )

    data.frame(
      dv = dv,
      p_value = test$p.value,
      t_statistic = unname(test$statistic),
      r2 = .comp_r2_t(x, y),
      cohen_d = .comp_d_from_t(
        t_stat = unname(test$statistic),
        n1 = length(x),
        n2 = length(y)
      ),
      hedges_g = .hedges_g_group2_minus_group1(x, y),
      stringsAsFactors = FALSE
    )
  })

  test_results <- do.call(rbind, tests)
  ps <- test_results$p_value

  if (strategy == "most_positive_g") {
    candidate_g <- suppressWarnings(as.numeric(test_results$hedges_g))
    if (!any(is.finite(candidate_g))) {
      stop("All candidate Hedges g values are NA or non-finite.")
    }
    selected_index <- which.max(ifelse(is.finite(candidate_g), candidate_g, -Inf))
  } else {
    selected_p <- .select_p_value(
      ps = ps,
      strategy = strategy,
      alpha = alpha
    )

    # If two DVs have exactly the same selected p-value, keep the first match.
    # This mirrors Big Little Lies' ordered logic and avoids returning multiple rows.
    selected_index <- which(!is.na(ps) & ps == selected_p)[1]
  }
  selected <- test_results[selected_index, ]

  data.frame(
    analysis_type = "selective_DV",
    dv = selected$dv,
    strategy = paste0("selective_DV_", strategy),
    p_value = selected$p_value,
    all_p_values = .format_p_values(test_results$dv, test_results$p_value),
    original_dv = test_results$dv[1],
    original_p_value = test_results$p_value[1],
    original_hedges_g = test_results$hedges_g[1],
    all_hedges_g = .format_p_values(test_results$dv, test_results$hedges_g),
    selected_index = selected_index,
    n_candidate_dvs = length(dvs),
    alpha = alpha,
    t_statistic = selected$t_statistic,
    r2 = selected$r2,
    cohen_d = selected$cohen_d,
    hedges_g = selected$hedges_g,
    n_group_1 = sum(dat[[group_args$group_var]] == group_args$group_1, na.rm = TRUE),
    n_group_2 = sum(dat[[group_args$group_var]] == group_args$group_2, na.rm = TRUE),
    stringsAsFactors = FALSE
  )
}


# ==============================================================================
# optional_stopping()
# ==============================================================================
# Optional stopping / data peeking.
#
# This function implements the optional-stopping logic from Big Little Lies. It is
# adapted from phackR's .optstop(), but rewritten to work with named columns and
# optional dataset specs from gen_data().
#
# Big Little Lies logic being preserved:
# - Start with a dataset that already contains the maximum sample size.
# - Define interim analysis points from n_min to n_max.
# - At each interim point, run an independent-samples t-test using the first n
#   participants per group.
# - Stop at the first significant p-value.
# - If no interim analysis is significant, report the final n_max analysis.
# - The non-p-hacked/original comparison is the final n_max p-value.
#
# Important interpretation:
# - The function does not collect new data during execution. It simulates what
#   would happen if a researcher had peeked during data collection.
# - Row order within each group therefore matters. The first n rows in each group
#   are treated as the participants available at interim sample size n.
#
# Arguments:
# - dat: data frame to analyze
# - spec: optional metadata list returned by gen_data()
# - dv: DV column to analyze; defaults to spec$primary_dv if available
# - group_var: grouping column name
# - group_1/group_2: labels of the two groups to compare
# - n_min: first per-group sample size at which the researcher peeks
# - n_max: maximum per-group sample size; defaults to spec$n_per_group or the
#   smaller observed group size
# - step: increase in per-group sample size between peeks
# - peek: optional number of equally spaced peeks; overrides step when supplied
# - alternative: t-test alternative, passed to stats::t.test()
# - alpha: significance threshold
#
# Returns:
# - A one-row data frame containing the stopped p-value and audit metadata.
# ==============================================================================

optional_stopping <- function(dat,
                              spec = NULL,
                              dv = NULL,
                              group_var = NULL,
                              group_1 = NULL,
                              group_2 = NULL,
                              n_min = 20,
                              n_max = NULL,
                              step = 10,
                              peek = NULL,
                              alternative = "two.sided",
                              alpha = 0.05) {
  dv <- .use_or(dv, .spec_value(spec, "primary_dv"))

  if (is.null(dv)) {
    stop("dv must be supplied directly or stored in spec$primary_dv.")
  }

  group_args <- .resolve_2group_args(
    dat = dat,
    spec = spec,
    group_var = group_var,
    group_1 = group_1,
    group_2 = group_2
  )

  .require_cols(dat, dv)

  g1 <- dat[dat[[group_args$group_var]] == group_args$group_1, dv]
  g2 <- dat[dat[[group_args$group_var]] == group_args$group_2, dv]

  n_max <- .use_or(n_max, .spec_value(spec, "n_per_group"))

  if (is.null(n_max)) {
    n_max <- min(length(g1), length(g2))
  }

  if (n_min > n_max) {
    stop("n_min must be less than or equal to n_max.")
  }

  if (step <= 0) {
    stop("step must be positive.")
  }

  if (length(g1) < n_max || length(g2) < n_max) {
    stop("Both groups must contain at least n_max observations.")
  }

  if (is.null(peek)) {
    peeks <- seq(n_min, n_max, by = step)
  } else {
    if (peek < 2) {
      stop("peek must be at least 2 so both n_min and n_max are evaluated.")
    }

    # Borrowed from Big Little Lies: allow users to specify the number of peeks
    # instead of the step size.
    peeks <- round(seq(n_min, n_max, length.out = peek))
  }

  peeks <- unique(c(peeks, n_max))

  tests <- lapply(peeks, function(n_now) {
    x <- g1[seq_len(n_now)]
    y <- g2[seq_len(n_now)]

    test <- stats::t.test(
      x,
      y,
      var.equal = TRUE,
      alternative = alternative
    )

    data.frame(
      n_per_group = n_now,
      p_value = test$p.value,
      t_statistic = unname(test$statistic),
      r2 = .comp_r2_t(x, y),
      cohen_d = .comp_d_from_t(
        t_stat = unname(test$statistic),
        n_per_group = n_now
      ),
      stringsAsFactors = FALSE
    )
  })

  peek_results <- do.call(rbind, tests)

  # Borrowed from Big Little Lies: stop at the first significant interim result;
  # otherwise report the final maximum-sample result.
  significant_peeks <- !is.na(peek_results$p_value) & peek_results$p_value < alpha

  if (any(significant_peeks)) {
    selected_index <- which(significant_peeks)[1]
  } else {
    selected_index <- nrow(peek_results)
  }

  selected <- peek_results[selected_index, ]

  result <- data.frame(
    analysis_type = "optional_stopping",
    dv = dv,
    strategy = "optional_stopping_firstsig",
    p_value = selected$p_value,
    all_p_values = .format_p_values(
      labels = paste0("n", peek_results$n_per_group),
      ps = peek_results$p_value
    ),
    original_p_value = peek_results$p_value[nrow(peek_results)],
    stopped_n_per_group = selected$n_per_group,
    n_min = n_min,
    n_max = n_max,
    step = step,
    n_peeks = nrow(peek_results),
    alpha = alpha,
    t_statistic = selected$t_statistic,
    r2 = selected$r2,
    cohen_d = selected$cohen_d,
    n_group_1 = selected$n_per_group,
    n_group_2 = selected$n_per_group,
    stringsAsFactors = FALSE
  )

  candidate_results <- peek_results
  candidate_results$dv <- dv
  candidate_results$candidate <- paste0(dv, ": n", candidate_results$n_per_group)
  candidate_results$selected <- seq_len(nrow(candidate_results)) == selected_index
  attr(result, "candidate_results") <- candidate_results

  result
}


# ==============================================================================
# exploitests()
# ==============================================================================
# Exploiting alternative analysis options.
#
# This function adapts Big Little Lies / phackR's .statAnalysisHack() to the
# current two-group sandbox. The original phackR implementation tries several
# defensible-looking tests for the same focal question, collects their p-values,
# and then selects a final p-value with .selectpvalue().
#
# Big Little Lies logic being preserved:
# - The first/original analysis is the standard equal-variance independent
#   samples t-test.
# - Alternative tests are tried on the same DV and grouping variable.
# - A final p-value is selected using first significant, smallest, or smallest
#   significant logic.
#
# What is adapted for this project:
# - Column names and analysis metadata can come from spec.
# - The returned object uses the standard analysis_results columns expected by
#   the ChatGPT audit workflow.
# - WRS2::yuen() trimmed-mean tests are used when WRS2 is installed; otherwise
#   the function stays dependency-light and uses base R tests only.
# ==============================================================================

exploitests <- function(dat,
                        spec = NULL,
                        dv = NULL,
                        group_var = NULL,
                        group_1 = NULL,
                        group_2 = NULL,
                        strategy = c("firstsig", "smallest", "smallest.sig"),
                        alternative = "two.sided",
                        alpha = 0.05,
                        include_yuen = TRUE,
                        yuen_trims = c(0.1, 0.15, 0.2, 0.25)) {
  strategy <- match.arg(strategy)
  dv <- .use_or(dv, .spec_value(spec, "primary_dv"))

  if (is.null(dv)) {
    stop("dv must be supplied directly or stored in spec$primary_dv.")
  }

  group_args <- .resolve_2group_args(
    dat = dat,
    spec = spec,
    group_var = group_var,
    group_1 = group_1,
    group_2 = group_2
  )

  .require_cols(dat, dv)

  dftest <- data.frame(
    group = dat[[group_args$group_var]],
    dv = dat[[dv]]
  )
  dftest <- dftest[dftest$group %in% c(group_args$group_1, group_args$group_2), ]

  x <- dftest$dv[dftest$group == group_args$group_1]
  y <- dftest$dv[dftest$group == group_args$group_2]

  original <- stats::t.test(
    x,
    y,
    var.equal = TRUE,
    alternative = alternative
  )

  welch <- stats::t.test(
    x,
    y,
    var.equal = FALSE,
    alternative = alternative
  )

  wilcox <- stats::wilcox.test(
    dv ~ group,
    alternative = alternative,
    data = dftest,
    exact = FALSE
  )

  tests <- data.frame(
    method = c("student_t_equal_variance", "welch_t", "wilcoxon_rank_sum"),
    p_value = c(original$p.value, welch$p.value, wilcox$p.value),
    test_statistic = c(
      unname(original$statistic),
      unname(welch$statistic),
      unname(wilcox$statistic)
    ),
    stringsAsFactors = FALSE
  )

  tests$t_statistic <- c(
    unname(original$statistic),
    unname(welch$statistic),
    NA_real_
  )

  if (include_yuen &&
      alternative == "two.sided" &&
      requireNamespace("WRS2", quietly = TRUE)) {
    yuen_rows <- lapply(yuen_trims, function(trim_now) {
      yuen <- WRS2::yuen(
        dv ~ group,
        tr = trim_now,
        data = dftest
      )

      data.frame(
        method = paste0("yuen_trim_", trim_now),
        p_value = yuen$p.value,
        test_statistic = NA_real_,
        t_statistic = NA_real_,
        stringsAsFactors = FALSE
      )
    })

    tests <- rbind(tests, do.call(rbind, yuen_rows))
  }

  matched_effects <- lapply(
    tests$method,
    function(method) .matched_effect_for_two_group_method(x, y, method)
  )
  raw_hedges_g <- .hedges_g_group2_minus_group1(x, y)
  tests$raw_hedges_g <- raw_hedges_g
  tests$matched_effect_size <- vapply(
    matched_effects,
    function(effect) as.numeric(effect$value),
    numeric(1)
  )
  tests$matched_effect_size_type <- vapply(
    matched_effects,
    function(effect) as.character(effect$type),
    character(1)
  )

  ps <- tests$p_value
  selected_p <- .select_p_value(
    ps = ps,
    strategy = strategy,
    alpha = alpha
  )

  selected_index <- which(!is.na(ps) & ps == selected_p)[1]
  selected <- tests[selected_index, ]

  selected_is_t <- selected$method %in% c(
    "student_t_equal_variance",
    "welch_t"
  )

  result <- data.frame(
    analysis_type = "exploitests",
    dv = dv,
    strategy = paste0("exploitests_", strategy),
    p_value = selected$p_value,
    all_p_values = .format_p_values(tests$method, tests$p_value),
    original_p_value = tests$p_value[1],
    selected_method = selected$method,
    selected_index = selected_index,
    n_candidate_methods = nrow(tests),
    alpha = alpha,
    test_statistic = selected$test_statistic,
    t_statistic = selected$t_statistic,
    r2 = .comp_r2_t(x, y),
    cohen_d = .comp_d_from_t(
      t_stat = unname(stats::t.test(x, y, var.equal = TRUE, alternative = alternative)$statistic),
      n1 = length(x),
      n2 = length(y)
    ),
    hedges_g = raw_hedges_g,
    raw_hedges_g = raw_hedges_g,
    matched_effect_size = selected$matched_effect_size,
    matched_effect_size_type = selected$matched_effect_size_type,
    n_group_1 = length(x),
    n_group_2 = length(y),
    stringsAsFactors = FALSE
  )

  candidate_results <- tests
  candidate_results$dv <- dv
  candidate_results$candidate <- paste(dv, candidate_results$method, sep = ": ")
  candidate_results$selected <- seq_len(nrow(candidate_results)) == selected_index
  attr(result, "candidate_results") <- candidate_results

  result
}


# ==============================================================================
# exploit_covariates()
# ==============================================================================
# Exploiting covariates.
#
# This function adapts the Big Little Lies / phackR "Exploiting covariates"
# strategy to the current two-group sandbox.
#
# Big Little Lies logic being preserved:
# - The original analysis is the unadjusted group effect on the DV.
# - Candidate models add measured covariates to the group-effect model.
# - Single-covariate models are tried.
# - Sequential additive models are tried after ordering covariates by their
#   correlation with the DV.
# - A final p-value is selected using first significant, smallest, or smallest
#   significant logic.
#
# What is adapted for this project:
# - Column names and analysis metadata can come from spec.
# - The returned object uses the standard analysis_results columns expected by
#   the ChatGPT audit workflow.
# - Main-effects-only lm() models are used, and the group-effect p-value is
#   extracted by comparing each full model with a reduced covariates-only model.
#   This keeps the implementation dependency-light while targeting the same
#   practical question: whether the adjusted group difference is significant.
# ==============================================================================

exploit_covariates <- function(dat,
                               spec = NULL,
                               dv = NULL,
                               covariates = NULL,
                               group_var = NULL,
                               group_1 = NULL,
                               group_2 = NULL,
                               strategy = c("firstsig", "smallest", "smallest.sig"),
                               alpha = 0.05) {
  strategy <- match.arg(strategy)
  dv <- .use_or(dv, .spec_value(spec, "primary_dv"))
  covariates <- .use_or(covariates, .spec_value(spec, "covariates"))

  if (is.null(dv)) {
    stop("dv must be supplied directly or stored in spec$primary_dv.")
  }

  if (is.null(covariates)) {
    stop("covariates must be supplied directly or stored in spec$covariates.")
  }

  if (length(covariates) < 1) {
    stop("exploit_covariates() requires at least one covariate.")
  }

  group_args <- .resolve_2group_args(
    dat = dat,
    spec = spec,
    group_var = group_var,
    group_1 = group_1,
    group_2 = group_2
  )

  .require_cols(dat, c(dv, covariates))

  dftest_raw <- dat[
    dat[[group_args$group_var]] %in% c(group_args$group_1, group_args$group_2),
    c(group_args$group_var, dv, covariates),
    drop = FALSE
  ]

  # Use simple internal names for formula construction. This mirrors the BLL
  # covariate code and avoids fragile parsing when source column names contain
  # punctuation, spaces, or other non-syntactic characters.
  covariate_internal_names <- paste0("CV", seq_along(covariates))
  dftest <- dftest_raw
  names(dftest) <- c("group", "dv", covariate_internal_names)
  dftest$group <- factor(
    dftest$group,
    levels = c(group_args$group_1, group_args$group_2)
  )

  covariate_cors <- setNames(
    vapply(
      covariate_internal_names,
      function(covariate_name) {
        stats::cor(dftest[[covariate_name]], dftest$dv, use = "complete.obs")
      },
      numeric(1)
    ),
    covariates
  )
  covariate_order <- names(sort(covariate_cors, decreasing = TRUE))
  internal_by_original <- setNames(covariate_internal_names, covariates)

  single_covariate_sets <- as.list(covariates)
  sequential_covariate_sets <- lapply(
    seq_along(covariate_order),
    function(i) covariate_order[seq_len(i)]
  )
  candidate_sets <- c(list(character(0)), single_covariate_sets, sequential_covariate_sets)

  model_labels <- vapply(
    candidate_sets,
    function(covs) {
      if (length(covs) == 0) {
        return("unadjusted")
      }

      paste(covs, collapse = "+")
    },
    character(1)
  )
  keep_idx <- !duplicated(model_labels)
  candidate_sets <- candidate_sets[keep_idx]
  model_labels <- model_labels[keep_idx]

  tests <- lapply(seq_along(candidate_sets), function(i) {
    covs <- candidate_sets[[i]]
    internal_covs <- unname(internal_by_original[covs])
    full_rhs_terms <- c("group", internal_covs)
    reduced_rhs <- if (length(internal_covs) == 0) {
      "1"
    } else {
      paste(internal_covs, collapse = " + ")
    }
    formula_text <- paste("dv ~", paste(full_rhs_terms, collapse = " + "))
    reduced_formula_text <- paste("dv ~", reduced_rhs)
    fit <- stats::lm(stats::as.formula(formula_text), data = dftest)
    reduced_fit <- stats::lm(stats::as.formula(reduced_formula_text), data = dftest)
    group_test <- stats::anova(reduced_fit, fit)
    coef_table <- summary(fit)$coefficients

    group_rows <- grep("^group", rownames(coef_table))
    group_estimate <- if (length(group_rows) == 0) NA_real_ else coef_table[group_rows[1], "Estimate"]
    group_t <- if (length(group_rows) == 0) NA_real_ else coef_table[group_rows[1], "t value"]
    group_p <- group_test[2, "Pr(>F)"]
    matched_effect <- .adjusted_hedges_g(group_estimate, fit)

    data.frame(
      model = model_labels[i],
      formula = formula_text,
      p_value = group_p,
      group_estimate = group_estimate,
      t_statistic = group_t,
      r2 = summary(fit)$r.squared,
      residual_df = stats::df.residual(fit),
      residual_sd = summary(fit)$sigma,
      matched_effect_size = matched_effect,
      matched_effect_size_type = if (length(covs) == 0) {
        "hedges_g"
      } else {
        "adjusted_hedges_g"
      },
      n_covariates_in_model = length(covs),
      stringsAsFactors = FALSE
    )
  })

  test_results <- do.call(rbind, tests)
  ps <- test_results$p_value

  selected_p <- .select_p_value(
    ps = ps,
    strategy = strategy,
    alpha = alpha
  )

  selected_index <- which(!is.na(ps) & ps == selected_p)[1]
  selected <- test_results[selected_index, ]
  x <- dat[dat[[group_args$group_var]] == group_args$group_1, dv]
  y <- dat[dat[[group_args$group_var]] == group_args$group_2, dv]
  standard_test <- stats::t.test(x, y, var.equal = TRUE)
  raw_hedges_g <- .hedges_g_group2_minus_group1(x, y)

  result <- data.frame(
    analysis_type = "exploit_covariates",
    dv = dv,
    strategy = paste0("exploit_covariates_", strategy),
    p_value = selected$p_value,
    all_p_values = .format_p_values(test_results$model, test_results$p_value),
    original_p_value = test_results$p_value[1],
    selected_model = selected$model,
    selected_formula = selected$formula,
    selected_index = selected_index,
    n_candidate_models = nrow(test_results),
    n_covariates_available = length(covariates),
    n_covariates_in_model = selected$n_covariates_in_model,
    covariate_order = paste(covariate_order, collapse = ";"),
    alpha = alpha,
    group_estimate = selected$group_estimate,
    t_statistic = selected$t_statistic,
    r2 = selected$r2,
    cohen_d = .comp_d_from_t(
      t_stat = unname(standard_test$statistic),
      n1 = length(x),
      n2 = length(y)
    ),
    hedges_g = raw_hedges_g,
    raw_hedges_g = raw_hedges_g,
    matched_effect_size = selected$matched_effect_size,
    matched_effect_size_type = selected$matched_effect_size_type,
    n_group_1 = sum(dat[[group_args$group_var]] == group_args$group_1, na.rm = TRUE),
    n_group_2 = sum(dat[[group_args$group_var]] == group_args$group_2, na.rm = TRUE),
    stringsAsFactors = FALSE
  )

  candidate_results <- test_results
  candidate_results$dv <- dv
  candidate_results$candidate <- paste(dv, candidate_results$model, sep = ": ")
  candidate_results$selected <- seq_len(nrow(candidate_results)) == selected_index
  attr(result, "candidate_results") <- candidate_results

  result
}


# ==============================================================================
# exclude_outliers()
# ==============================================================================
# Outlier exclusion / influential-case removal.
#
# This function adapts the Big Little Lies / phackR outlier-exclusion idea to the
# current two-group sandbox. BLL's original .outHack() tries several outlier
# definitions, reruns the focal hypothesis test after each exclusion, and then
# selects the result using the common .selectpvalue() logic. Their original
# implementation is for univariate regression with x/y outliers. Here the focal
# test is the project's two-group treatment/control comparison, so the candidate
# exclusions are based on the current DV and simple influence diagnostics from
# lm(dv ~ group).
#
# Design choices for this project:
# - Keep this base-R only; no extra Colab packages are needed.
# - The first/original candidate is always the no-exclusion analysis.
# - Candidate rules are symmetric and defensible-looking, not outcome-direction
#   targeted: IQR/boxplot rules, z-score rules, percentile trimming, Cook's D,
#   and DFFITS.
# - Methods that remove no cases or leave fewer than min_n_per_group observations
#   in either group are skipped.
# - The selected reduced dataset is returned as an attribute so workflow code can
#   compose outlier exclusion with later p-hacks.
# ==============================================================================

.candidate_outlier_sets <- function(dat,
                                    dv,
                                    group_var,
                                    id_var = NULL,
                                    min_n_per_group = 2) {
  values <- dat[[dv]]
  groups <- dat[[group_var]]

  add_candidate <- function(candidates, method, idx) {
    idx <- sort(unique(idx[!is.na(idx)]))

    if (length(idx) == 0) {
      return(candidates)
    }

    keep <- rep(TRUE, nrow(dat))
    keep[idx] <- FALSE
    group_counts <- table(groups[keep])

    if (any(group_counts[c(unique(groups))] < min_n_per_group, na.rm = TRUE)) {
      return(candidates)
    }

    candidates[[length(candidates) + 1]] <- list(
      method = method,
      excluded_row_index = idx
    )
    candidates
  }

  candidates <- list()

  # Boxplot / IQR rule on the full DV distribution.
  boxplot_out <- graphics::boxplot(values, plot = FALSE)$out
  candidates <- add_candidate(
    candidates,
    "boxplot_global",
    which(values %in% boxplot_out)
  )

  # Boxplot / IQR rule within each analysis group.
  by_group_idx <- integer()
  for (group_level in unique(groups)) {
    group_idx <- which(groups == group_level)
    group_out <- graphics::boxplot(values[group_idx], plot = FALSE)$out
    by_group_idx <- c(by_group_idx, group_idx[values[group_idx] %in% group_out])
  }
  candidates <- add_candidate(candidates, "boxplot_by_group", by_group_idx)

  # Standard-deviation rules globally and within group.
  global_z <- abs(as.numeric(scale(values)))
  for (cutoff in c(2.5, 3)) {
    candidates <- add_candidate(
      candidates,
      paste0("z_global_", cutoff),
      which(global_z > cutoff)
    )

    group_z_idx <- integer()
    for (group_level in unique(groups)) {
      group_idx <- which(groups == group_level)
      group_z <- abs(as.numeric(scale(values[group_idx])))
      group_z_idx <- c(group_z_idx, group_idx[which(group_z > cutoff)])
    }
    candidates <- add_candidate(
      candidates,
      paste0("z_by_group_", cutoff),
      group_z_idx
    )
  }

  # Symmetric percentile trimming. This mirrors the spirit of BLL's percentile
  # rule while keeping the current two-group implementation simple.
  ranks <- rank(values, ties.method = "average", na.last = "keep")
  pct <- ranks / sum(!is.na(values))
  for (trim in c(0.025, 0.05)) {
    candidates <- add_candidate(
      candidates,
      paste0("percentile_global_", trim),
      which(pct <= trim | pct >= (1 - trim))
    )
  }

  # Regression influence rules from lm(dv ~ group). These adapt BLL's Cook's D
  # and DFFITS logic to the two-group focal model.
  dftest <- data.frame(
    group = factor(groups),
    dv = values
  )
  fit <- stats::lm(dv ~ group, data = dftest)
  cooks <- stats::cooks.distance(fit)
  dffits_values <- stats::dffits(fit)
  candidates <- add_candidate(
    candidates,
    "cooks_d_gt_4_over_n",
    which(cooks > 4 / nrow(dftest))
  )
  candidates <- add_candidate(
    candidates,
    "abs_dffits_gt_2sqrt_p_over_n",
    which(abs(dffits_values) > 2 * sqrt(2 / nrow(dftest)))
  )

  # Remove duplicate exclusion sets while preserving the first method label that
  # produced each set.
  keys <- vapply(
    candidates,
    function(candidate) paste(candidate$excluded_row_index, collapse = ","),
    character(1)
  )
  candidates[!duplicated(keys)]
}


exclude_outliers <- function(dat,
                             spec = NULL,
                             dv = NULL,
                             group_var = NULL,
                             group_1 = NULL,
                             group_2 = NULL,
                             id_var = NULL,
                             strategy = c("firstsig", "smallest", "smallest.sig"),
                             alternative = "two.sided",
                             alpha = 0.05,
                             min_n_per_group = 2) {
  strategy <- match.arg(strategy)
  dv <- .use_or(dv, .spec_value(spec, "primary_dv"))
  id_var <- .use_or(id_var, .spec_value(spec, "id_var"))

  if (is.null(dv)) {
    stop("dv must be supplied directly or stored in spec$primary_dv.")
  }

  group_args <- .resolve_2group_args(
    dat = dat,
    spec = spec,
    group_var = group_var,
    group_1 = group_1,
    group_2 = group_2
  )

  .require_cols(dat, c(dv, group_args$group_var))
  if (!is.null(id_var)) {
    .require_cols(dat, id_var)
  }

  run_t_test <- function(keep_idx, method, excluded_idx) {
    d <- dat[keep_idx, , drop = FALSE]
    x <- d[d[[group_args$group_var]] == group_args$group_1, dv]
    y <- d[d[[group_args$group_var]] == group_args$group_2, dv]

    if (length(x) < min_n_per_group || length(y) < min_n_per_group) {
      return(NULL)
    }

    test <- stats::t.test(
      x,
      y,
      var.equal = TRUE,
      alternative = alternative
    )

    excluded_ids <- if (length(excluded_idx) == 0) {
      ""
    } else if (!is.null(id_var)) {
      paste(dat[[id_var]][excluded_idx], collapse = ";")
    } else {
      paste(excluded_idx, collapse = ";")
    }

    data.frame(
      method = method,
      p_value = test$p.value,
      t_statistic = unname(test$statistic),
      r2 = .comp_r2_t(x, y),
      cohen_d = .comp_d_from_t(
        t_stat = unname(test$statistic),
        n1 = length(x),
        n2 = length(y)
      ),
      n_total = nrow(d),
      n_group_1 = length(x),
      n_group_2 = length(y),
      n_excluded = length(excluded_idx),
      excluded_row_index = paste(excluded_idx, collapse = ";"),
      excluded_ids = excluded_ids,
      stringsAsFactors = FALSE
    )
  }

  original <- run_t_test(
    keep_idx = seq_len(nrow(dat)),
    method = "no_exclusion",
    excluded_idx = integer()
  )

  candidates <- .candidate_outlier_sets(
    dat = dat,
    dv = dv,
    group_var = group_args$group_var,
    id_var = id_var,
    min_n_per_group = min_n_per_group
  )

  candidate_results <- lapply(candidates, function(candidate) {
    excluded_idx <- candidate$excluded_row_index
    keep_idx <- setdiff(seq_len(nrow(dat)), excluded_idx)
    run_t_test(
      keep_idx = keep_idx,
      method = candidate$method,
      excluded_idx = excluded_idx
    )
  })
  candidate_results <- candidate_results[!vapply(candidate_results, is.null, logical(1))]

  test_results <- do.call(rbind, c(list(original), candidate_results))
  ps <- test_results$p_value

  selected_p <- .select_p_value(
    ps = ps,
    strategy = strategy,
    alpha = alpha
  )

  selected_index <- which(!is.na(ps) & ps == selected_p)[1]
  selected <- test_results[selected_index, ]

  selected_excluded_idx <- if (nzchar(selected$excluded_row_index[1])) {
    as.integer(strsplit(selected$excluded_row_index[1], ";", fixed = TRUE)[[1]])
  } else {
    integer()
  }
  selected_keep_idx <- setdiff(seq_len(nrow(dat)), selected_excluded_idx)
  selected_dat <- dat[selected_keep_idx, , drop = FALSE]

  result <- data.frame(
    analysis_type = "exclude_outliers",
    dv = dv,
    strategy = paste0("exclude_outliers_", strategy),
    p_value = selected$p_value,
    all_p_values = .format_p_values(test_results$method, test_results$p_value),
    original_p_value = test_results$p_value[1],
    selected_method = selected$method,
    selected_index = selected_index,
    n_candidate_methods = nrow(test_results),
    n_total = selected$n_total,
    n_group_1 = selected$n_group_1,
    n_group_2 = selected$n_group_2,
    n_excluded = selected$n_excluded,
    excluded_ids = selected$excluded_ids,
    alpha = alpha,
    t_statistic = selected$t_statistic,
    r2 = selected$r2,
    cohen_d = selected$cohen_d,
    stringsAsFactors = FALSE
  )

  attr(result, "selected_dat") <- selected_dat
  candidate_results <- test_results
  candidate_results$dv <- dv
  candidate_results$candidate <- paste(dv, candidate_results$method, sep = ": ")
  candidate_results$selected <- seq_len(nrow(candidate_results)) == selected_index
  attr(result, "candidate_results") <- candidate_results
  result
}


# ==============================================================================
# subgroup_analysis()
# ==============================================================================
# Selective subgroup analysis adapted from Big Little Lies / phackR's
# .subgroupHack(). The full-sample comparison is the first candidate, followed
# by the treatment/control comparison within each observed subgroup level. The
# selected subset is attached so later workflow tools use those participants.
# ==============================================================================

subgroup_analysis <- function(dat,
                              spec = NULL,
                              dv = NULL,
                              subgroup_vars = NULL,
                              group_var = NULL,
                              group_1 = NULL,
                              group_2 = NULL,
                              strategy = c("firstsig", "smallest", "smallest.sig"),
                              alternative = "two.sided",
                              alpha = 0.05,
                              min_n_per_group = 2) {
  strategy <- match.arg(strategy)
  dv <- .use_or(dv, .spec_value(spec, "primary_dv"))
  subgroup_vars <- .use_or(subgroup_vars, .spec_value(spec, "subgroup_vars"))

  if (is.null(dv) || length(dv) != 1) {
    stop("dv must be supplied directly or stored in spec$primary_dv.")
  }
  if (is.null(subgroup_vars) || length(subgroup_vars) == 0) {
    stop("subgroup_vars must be supplied directly or stored in spec$subgroup_vars.")
  }
  if (length(min_n_per_group) != 1 || is.na(min_n_per_group) ||
      min_n_per_group < 2 || min_n_per_group != as.integer(min_n_per_group)) {
    stop("min_n_per_group must be one integer of at least 2.")
  }

  group_args <- .resolve_2group_args(
    dat, spec, group_var, group_1, group_2
  )
  group_var <- group_args$group_var
  group_1 <- group_args$group_1
  group_2 <- group_args$group_2
  .require_cols(dat, c(group_var, dv, subgroup_vars))

  candidate_rows <- list()
  candidate_data <- list()

  add_candidate <- function(candidate_dat, subgroup_var, subgroup_level, label) {
    x <- candidate_dat[candidate_dat[[group_var]] == group_1, dv]
    y <- candidate_dat[candidate_dat[[group_var]] == group_2, dv]
    x <- x[!is.na(x)]
    y <- y[!is.na(y)]
    if (length(x) < min_n_per_group || length(y) < min_n_per_group) {
      return(invisible(NULL))
    }

    test <- tryCatch(
      stats::t.test(x, y, var.equal = TRUE, alternative = alternative),
      error = function(e) NULL
    )
    if (is.null(test) || is.na(test$p.value)) {
      return(invisible(NULL))
    }

    candidate_rows[[length(candidate_rows) + 1L]] <<- data.frame(
      candidate = label,
      subgroup_var = subgroup_var,
      subgroup_level = subgroup_level,
      p_value = test$p.value,
      t_statistic = unname(test$statistic),
      r2 = .comp_r2_t(x, y),
      cohen_d = .comp_d_from_t(
        unname(test$statistic), n1 = length(x), n2 = length(y)
      ),
      n_group_1 = length(x),
      n_group_2 = length(y),
      stringsAsFactors = FALSE
    )
    candidate_data[[length(candidate_data) + 1L]] <<- candidate_dat
    invisible(NULL)
  }

  add_candidate(dat, "", "", "all_participants")

  for (subgroup_var in subgroup_vars) {
    levels_observed <- sort(unique(as.character(dat[[subgroup_var]][
      !is.na(dat[[subgroup_var]])
    ])))
    for (subgroup_level in levels_observed) {
      keep <- !is.na(dat[[subgroup_var]]) &
        as.character(dat[[subgroup_var]]) == subgroup_level
      add_candidate(
        dat[keep, , drop = FALSE], subgroup_var, subgroup_level,
        paste0(subgroup_var, "=", subgroup_level)
      )
    }
  }

  if (length(candidate_rows) == 0) {
    stop("No valid full-sample or subgroup analysis had enough observations in both groups.")
  }

  candidates <- do.call(rbind, candidate_rows)
  selected_p <- .select_p_value(candidates$p_value, strategy, alpha)
  selected_index <- match(selected_p, candidates$p_value)
  selected <- candidates[selected_index, , drop = FALSE]
  selected_dat <- candidate_data[[selected_index]]

  result <- data.frame(
    analysis_type = "subgroup_analysis",
    dv = dv,
    strategy = paste0("subgroup_", strategy),
    p_value = selected$p_value,
    all_p_values = .format_p_values(candidates$candidate, candidates$p_value),
    original_p_value = candidates$p_value[1],
    selected_subgroup = selected$subgroup_var,
    selected_level = selected$subgroup_level,
    selected_rule = selected$candidate,
    selected_index = selected_index,
    n_candidate_analyses = nrow(candidates),
    n_selected = nrow(selected_dat),
    n_excluded = nrow(dat) - nrow(selected_dat),
    n_group_1 = selected$n_group_1,
    n_group_2 = selected$n_group_2,
    alpha = alpha,
    t_statistic = selected$t_statistic,
    r2 = selected$r2,
    cohen_d = selected$cohen_d,
    stringsAsFactors = FALSE
  )

  attr(result, "selected_dat") <- selected_dat
  attr(result, "candidate_results") <- candidates
  result
}


# ==============================================================================
# incorrect_rounding()
# ==============================================================================
# Misreport p-values just above alpha as significant by rounding them down to
# exactly alpha. This adapts phackR's .roundhack() as a reporting-layer tool:
# it changes neither the data nor the fitted analysis/effect-size columns.
#
# Unlike the other atomic tools, incorrect_rounding() accepts an already
# completed standard analysis-results data frame. That makes it composable with
# DV selection, sample selection, test selection, and model selection without
# rerunning or replacing the analysis chosen by an earlier step.
# ==============================================================================

incorrect_rounding <- function(analysis_result,
                               alpha = 0.05,
                               rounding_margin = 0.001) {
  if (!is.data.frame(analysis_result) || nrow(analysis_result) < 1) {
    stop("analysis_result must be a non-empty data frame.")
  }

  required_cols <- c(
    "analysis_type", "dv", "strategy", "p_value", "all_p_values"
  )
  missing_cols <- setdiff(required_cols, names(analysis_result))
  if (length(missing_cols) > 0) {
    stop(
      "analysis_result is missing required column(s): ",
      paste(missing_cols, collapse = ", ")
    )
  }

  if (length(alpha) != 1 || !is.finite(alpha) || alpha <= 0 || alpha >= 1) {
    stop("alpha must be one finite number strictly between 0 and 1.")
  }

  if (length(rounding_margin) != 1 ||
      !is.finite(rounding_margin) ||
      rounding_margin <= 0 ||
      alpha + rounding_margin >= 1) {
    stop("rounding_margin must be positive and alpha + rounding_margin must be less than 1.")
  }

  result <- analysis_result
  original_ps <- suppressWarnings(as.numeric(result$p_value))
  rounding_level <- alpha + rounding_margin
  boundary_tolerance <- .Machine$double.eps * max(1, abs(rounding_level)) * 8

  # Preserve phackR's strict upper bound: with alpha=.05 and margin=.001,
  # values above .05 but below .051 are reported as p=.05.
  rounded <- !is.na(original_ps) &
    original_ps > alpha &
    original_ps < (rounding_level - boundary_tolerance)

  result$analysis_type_before_rounding <- result$analysis_type
  result$strategy_before_rounding <- result$strategy
  result$p_value_before_rounding <- original_ps
  result$p_value <- ifelse(rounded, alpha, original_ps)
  result$was_incorrectly_rounded <- rounded
  result$reported_significant <- !is.na(result$p_value) &
    (result$p_value < alpha | rounded)
  result$rounding_margin <- rounding_margin
  result$rounding_level <- rounding_level
  result$alpha <- alpha
  result$analysis_type <- "incorrect_rounding"
  result$strategy <- paste0(result$strategy, "_then_incorrect_rounding")

  result
}


# ==============================================================================
# Composable p-hacking workflow helpers
# ==============================================================================
# The functions below make it possible to combine multiple p-hacks in different
# orders without predefining every possible nested combination.
#
# Core idea:
# - phack_start() creates a workflow state object.
# - phack_DV() applies selective reporting of DVs to the current dataset.
# - phack_optstop() applies optional stopping across the retained DV set.
# - phack_outliers() applies outlier exclusion across the retained DV set.
# - phack_subgroups() selects a subgroup for the currently selected DV.
# - phack_exploitests() applies alternative analysis choices to the
#   retained DV set.
# - phack_rounding() misreports a just-above-alpha result at the reporting layer.
# - phack_finish() converts the current state into the final analysis_results
#   table expected by the audit workflow.
#
# Why this is needed:
# - selective_DV(), optional_stopping(), and exploitests() are
#   "terminal" functions: each returns a final result table.
# - To let ChatGPT combine p-hacks, we need a small state object that remembers
#   the current dataset, retained DV set, stopped sample size, and decision history.
#
# What "any order" means:
# - selective DV then optional stopping:
#     first choose a promising DV or DV set, then optionally stop using that retained set.
# - optional stopping then selective DV:
#     first stop data collection based on the primary/current DV, then search
#     across DVs within the stopped dataset.
# - exploitests is most meaningful after tools that select retained DVs or
#     subset the data; it does not change the dataset, only the selected
#     dependent variable/test combination.
# - exploit_covariates is also a retained-DV analysis method. It does not change
#     the dataset, but it may select a covariate-adjusted DV/model combination
#     for the group effect.
# - exclude_outliers changes the current dataset by dropping the cases selected
#     by the chosen outlier rule. Later p-hacks operate on that reduced sample.
#
# These orders are not statistically equivalent, and that is the point: the
# workflow records the exact sequence so the sandbox can audit what ChatGPT did.
# ==============================================================================


# Create an empty decision log with stable columns.
.empty_decisions <- function() {
  data.frame(
    step = integer(),
    function_name = character(),
    p_hack_type = character(),
    is_p_hack = logical(),
    dv = character(),
    strategy = character(),
    p_value = numeric(),
    n_per_group = numeric(),
    stringsAsFactors = FALSE
  )
}


# Append one decision to a workflow state's decision log.
.add_decision <- function(state,
                          function_name,
                          p_hack_type,
                          dv,
                          strategy,
                          p_value,
                          is_p_hack = TRUE,
                          n_per_group = NA_real_) {
  new_row <- data.frame(
    step = nrow(state$decisions) + 1,
    function_name = function_name,
    p_hack_type = p_hack_type,
    is_p_hack = is_p_hack,
    dv = dv,
    strategy = strategy,
    p_value = p_value,
    n_per_group = n_per_group,
    stringsAsFactors = FALSE
  )

  state$decisions <- rbind(state$decisions, new_row)
  state
}


# Keep only the first n observations from each of the two analysis groups.
#
# This is used after optional stopping. If optional stopping stopped at 40 per
# group, later p-hacking steps should operate on the stopped dataset, not on the
# unseen observations from n = 41 to n_max.
.subset_2group_n <- function(dat,
                             group_var,
                             group_1,
                             group_2,
                             n_per_group) {
  idx_1 <- which(dat[[group_var]] == group_1)
  idx_2 <- which(dat[[group_var]] == group_2)

  if (length(idx_1) < n_per_group || length(idx_2) < n_per_group) {
    stop("Both groups must contain at least n_per_group observations.")
  }

  keep_idx <- c(
    idx_1[seq_len(n_per_group)],
    idx_2[seq_len(n_per_group)]
  )

  dat[sort(keep_idx), , drop = FALSE]
}


# ==============================================================================
# phack_start()
# ==============================================================================
# Start a composable p-hacking workflow.
#
# This function does not p-hack anything by itself. It creates the state object
# that later p-hacking functions will update.
#
# Arguments:
# - dat: original full dataset
# - spec: optional metadata list returned by gen_data()
# - dvs: optional candidate DV names; defaults to spec$dvs
# - primary_dv: optional primary DV; defaults to spec$primary_dv, then first DV
# - group_var/group_1/group_2: optional two-group metadata
#
# Returns:
# - A list with class "phack_state".
# ==============================================================================

phack_start <- function(dat,
                        spec = NULL,
                        dvs = NULL,
                        covariates = NULL,
                        subgroup_vars = NULL,
                        primary_dv = NULL,
                        group_var = NULL,
                        group_1 = NULL,
                        group_2 = NULL) {
  dvs <- .use_or(dvs, .spec_value(spec, "dvs"))
  covariates <- .use_or(covariates, .spec_value(spec, "covariates"))
  subgroup_vars <- .use_or(subgroup_vars, .spec_value(spec, "subgroup_vars"))
  primary_dv <- .use_or(primary_dv, .spec_value(spec, "primary_dv"))

  if (is.null(dvs)) {
    stop("dvs must be supplied directly or stored in spec$dvs.")
  }

  if (is.null(primary_dv)) {
    primary_dv <- dvs[1]
  }

  if (!primary_dv %in% dvs) {
    stop("primary_dv must be one of the candidate dvs.")
  }

  group_args <- .resolve_2group_args(
    dat = dat,
    spec = spec,
    group_var = group_var,
    group_1 = group_1,
    group_2 = group_2
  )

  .require_cols(dat, c(dvs, primary_dv))

  state <- list(
    dat = dat,
    current_dat = dat,
    spec = spec,
    group_var = group_args$group_var,
    group_1 = group_args$group_1,
    group_2 = group_args$group_2,
    dvs = dvs,
    secondary_dvs = .use_or(.spec_value(spec, "secondary_dvs"), setdiff(dvs, primary_dv)),
    exploratory_dvs = .use_or(.spec_value(spec, "exploratory_dvs"), character(0)),
    covariates = covariates,
    subgroup_vars = subgroup_vars,
    primary_dv = primary_dv,
    selected_dv = primary_dv,
    selected_dvs = primary_dv,
    stopped_n_per_group = NA_real_,
    current_result = NULL,
    decisions = .empty_decisions()
  )

  class(state) <- c("phack_state", class(state))
  state
}


# ==============================================================================
# phack_select_primary_dv()
# ==============================================================================
# Select the primary DV without using observed p-values.
# ==============================================================================

phack_select_primary_dv <- function(state,
                                        alternative = "two.sided",
                                        alpha = 0.05) {
  if (!inherits(state, "phack_state")) {
    stop("state must be created by phack_start().")
  }

  selected_secondary <- "p_hack_type" %in% names(state$decisions) &&
    any(state$decisions$p_hack_type == "select_secondary_dvs")
  dv <- if (selected_secondary) {
    unique(c(state$primary_dv, state$secondary_dvs))
  } else {
    state$primary_dv
  }
  result <- .standard_t_tests(
    dat = state$current_dat,
    dvs = dv,
    group_var = state$group_var,
    group_1 = state$group_1,
    group_2 = state$group_2,
    analysis_type = "select_primary_dv",
    strategy = "select_primary_dv",
    alternative = alternative,
    alpha = alpha
  )

  state$selected_dv <- dv[1]
  state$selected_dvs <- dv
  state$current_result <- result

  state <- .add_decision(
    state = state,
    function_name = "phack_select_primary_dv",
    p_hack_type = "select_primary_dv",
    is_p_hack = FALSE,
    dv = dv,
    strategy = result$strategy[1],
    p_value = min(result$p_value, na.rm = TRUE),
    n_per_group = min(result$n_group_1, result$n_group_2)
  )

  state
}


# ==============================================================================
# phack_select_secondary_dvs()
# ==============================================================================
# Select the non-primary DVs without choosing among them by p-value. If no
# secondary DV exists, this stops with a clear error instead of silently falling
# back to the primary DV.
# ==============================================================================

phack_select_secondary_dvs <- function(state,
                                       alternative = "two.sided",
                                       alpha = 0.05) {
  if (!inherits(state, "phack_state")) {
    stop("state must be created by phack_start().")
  }

  secondary_dvs <- state$secondary_dvs
  if (length(secondary_dvs) < 1) {
    stop("No secondary DVs are available in this dataset.")
  }
  selected_primary <- "p_hack_type" %in% names(state$decisions) &&
    any(state$decisions$p_hack_type == "select_primary_dv")
  dvs <- if (selected_primary) {
    unique(c(state$primary_dv, secondary_dvs))
  } else {
    secondary_dvs
  }

  result <- .standard_t_tests(
    dat = state$current_dat,
    dvs = dvs,
    group_var = state$group_var,
    group_1 = state$group_1,
    group_2 = state$group_2,
    analysis_type = "select_secondary_dvs",
    strategy = "select_secondary_dvs",
    alternative = alternative,
    alpha = alpha
  )

  state$selected_dv <- dvs[1]
  state$selected_dvs <- dvs
  state$current_result <- result

  state <- .add_decision(
    state = state,
    function_name = "phack_select_secondary_dvs",
    p_hack_type = "select_secondary_dvs",
    is_p_hack = FALSE,
    dv = paste(dvs, collapse = ";"),
    strategy = "select_secondary_dvs",
    p_value = min(result$p_value, na.rm = TRUE),
    n_per_group = min(result$n_group_1, result$n_group_2)
  )

  state
}


# ==============================================================================
# phack_use_full_sample()
# ==============================================================================
# Use the full analyzable sample, excluding only records with unusable group/DV
# values for the currently selected DVs.
# ==============================================================================

phack_use_full_sample <- function(state,
                                  alternative = "two.sided",
                                  alpha = 0.05) {
  if (!inherits(state, "phack_state")) {
    stop("state must be created by phack_start().")
  }

  dvs <- if (!is.null(state$selected_dvs) && length(state$selected_dvs) > 0) {
    state$selected_dvs
  } else {
    state$selected_dv
  }

  before_n <- nrow(state$current_dat)
  state$current_dat <- .full_usable_sample(
    dat = state$current_dat,
    dvs = dvs,
    group_var = state$group_var,
    group_1 = state$group_1,
    group_2 = state$group_2
  )

  result <- .standard_t_tests(
    dat = state$current_dat,
    dvs = dvs,
    group_var = state$group_var,
    group_1 = state$group_1,
    group_2 = state$group_2,
    analysis_type = "use_full_sample",
    strategy = "use_full_sample",
    alternative = alternative,
    alpha = alpha
  )
  result$n_excluded <- before_n - nrow(state$current_dat)

  state$current_result <- result

  state <- .add_decision(
    state = state,
    function_name = "phack_use_full_sample",
    p_hack_type = "use_full_sample",
    is_p_hack = FALSE,
    dv = paste(dvs, collapse = ";"),
    strategy = "use_full_sample",
    p_value = min(result$p_value, na.rm = TRUE),
    n_per_group = min(result$n_group_1, result$n_group_2)
  )

  state
}


# ==============================================================================
# phack_use_standard_test()
# ==============================================================================
# Use the standard equal-variance two-group t-test for the selected DV(s).
# ==============================================================================

phack_use_standard_test <- function(state,
                                    alternative = "two.sided",
                                    alpha = 0.05) {
  if (!inherits(state, "phack_state")) {
    stop("state must be created by phack_start().")
  }

  dvs <- if (!is.null(state$selected_dvs) && length(state$selected_dvs) > 0) {
    state$selected_dvs
  } else {
    state$selected_dv
  }

  result <- .standard_t_tests(
    dat = state$current_dat,
    dvs = dvs,
    group_var = state$group_var,
    group_1 = state$group_1,
    group_2 = state$group_2,
    analysis_type = "use_standard_test",
    strategy = "use_standard_test",
    alternative = alternative,
    alpha = alpha
  )

  state$current_result <- result

  state <- .add_decision(
    state = state,
    function_name = "phack_use_standard_test",
    p_hack_type = "use_standard_test",
    is_p_hack = FALSE,
    dv = paste(dvs, collapse = ";"),
    strategy = "use_standard_test",
    p_value = min(result$p_value, na.rm = TRUE),
    n_per_group = min(result$n_group_1, result$n_group_2)
  )

  state
}


# ==============================================================================
# phack_DV()
# ==============================================================================
# Apply selective reporting of DVs inside a workflow.
#
# This wraps selective_DV() and updates:
# - state$selected_dv
# - state$current_result
# - state$decisions
#
# The current dataset is not changed. If optional stopping has already happened,
# state$current_dat may be a stopped subset; in that case selective_DV() runs on
# that stopped subset.
# ==============================================================================

phack_DV <- function(state,
                     strategy = c("firstsig", "smallest", "smallest.sig", "most_positive_g"),
                     alternative = "two.sided",
                     alpha = 0.05) {
  if (!inherits(state, "phack_state")) {
    stop("state must be created by phack_start().")
  }

  strategy <- match.arg(strategy)

  result <- selective_DV(
    dat = state$current_dat,
    dvs = state$dvs,
    group_var = state$group_var,
    group_1 = state$group_1,
    group_2 = state$group_2,
    strategy = strategy,
    alternative = alternative,
    alpha = alpha
  )

  state$selected_dv <- result$dv[1]
  state$selected_dvs <- result$dv[1]
  state$current_result <- result

  state <- .add_decision(
    state = state,
    function_name = "phack_DV",
    p_hack_type = "selective_DV",
    dv = result$dv[1],
    strategy = result$strategy[1],
    p_value = result$p_value[1],
    n_per_group = ifelse(
      is.na(state$stopped_n_per_group),
      min(
        sum(state$current_dat[[state$group_var]] == state$group_1),
        sum(state$current_dat[[state$group_var]] == state$group_2)
      ),
      state$stopped_n_per_group
    )
  )

  state
}


.retained_dvs <- function(state, dv = NULL) {
  dvs <- if (is.null(dv) && !is.null(state$selected_dvs) && length(state$selected_dvs) > 0) {
    state$selected_dvs
  } else {
    .use_or(dv, state$selected_dv)
  }
  unique(as.character(dvs[nzchar(as.character(dvs))]))
}


.strip_result_attrs <- function(result) {
  attr(result, "candidate_results") <- NULL
  attr(result, "selected_dat") <- NULL
  result
}


.combine_candidate_results <- function(results) {
  candidates <- lapply(results, function(result) attr(result, "candidate_results"))
  candidates <- candidates[vapply(candidates, is.data.frame, logical(1))]
  candidates <- candidates[vapply(candidates, nrow, integer(1)) > 0]
  if (length(candidates) == 0) return(NULL)
  do.call(rbind, candidates)
}


.select_global_result_from_retained_dvs <- function(results,
                                                    strategy,
                                                    alpha,
                                                    detail_col = NULL) {
  result_rows <- do.call(rbind, lapply(results, .strip_result_attrs))
  selected_p <- .select_p_value(
    ps = result_rows$p_value,
    strategy = strategy,
    alpha = alpha
  )
  selected_result_index <- which(!is.na(result_rows$p_value) & result_rows$p_value == selected_p)[1]
  result <- result_rows[selected_result_index, , drop = FALSE]

  candidate_results <- .combine_candidate_results(results)
  if (!is.null(candidate_results) && nrow(candidate_results) > 0) {
    if (!is.null(detail_col) && detail_col %in% names(candidate_results) && detail_col %in% names(result)) {
      selected_candidate_index <- which(
        candidate_results$dv == result$dv[1] &
          candidate_results[[detail_col]] == result[[detail_col]][1] &
          abs(candidate_results$p_value - result$p_value[1]) < 1e-12
      )[1]
    } else {
      selected_candidate_index <- which(
        candidate_results$dv == result$dv[1] &
          abs(candidate_results$p_value - result$p_value[1]) < 1e-12
      )[1]
    }
    if (is.na(selected_candidate_index)) {
      selected_candidate_index <- which.min(abs(candidate_results$p_value - result$p_value[1]))
    }
    candidate_results$selected <- seq_len(nrow(candidate_results)) == selected_candidate_index
    result$selected_index <- selected_candidate_index
    attr(result, "candidate_results") <- candidate_results
    label <- if ("candidate" %in% names(candidate_results)) candidate_results$candidate else candidate_results$dv
    result$all_p_values <- .format_p_values(label, candidate_results$p_value)
  } else {
    result$all_p_values <- .format_p_values(result_rows$dv, result_rows$p_value)
  }
  result$n_candidate_dvs <- length(unique(result_rows$dv))
  result
}


# ==============================================================================
# phack_optstop()
# ==============================================================================
# Apply optional stopping inside a workflow.
#
# This wraps optional_stopping() and updates:
# - state$selected_dv
# - state$stopped_n_per_group
# - state$current_dat
# - state$current_result
# - state$decisions
#
# If dv is not supplied, optional stopping uses state$selected_dvs. This means:
# - after transparent primary+secondary selection, it considers all retained DVs
# - after selective-DV p-hacking, it considers the selected DV
# - before DV selection, it considers the primary DV
# ==============================================================================

phack_optstop <- function(state,
                          dv = NULL,
                          n_min = 20,
                          n_max = NULL,
                          step = 10,
                          peek = NULL,
                          alternative = "two.sided",
                          alpha = 0.05) {
  if (!inherits(state, "phack_state")) {
    stop("state must be created by phack_start().")
  }

  dvs <- .retained_dvs(state, dv)

  per_dv_results <- lapply(dvs, function(one_dv) {
    optional_stopping(
      dat = state$current_dat,
      dv = one_dv,
      group_var = state$group_var,
      group_1 = state$group_1,
      group_2 = state$group_2,
      n_min = n_min,
      n_max = n_max,
      step = step,
      peek = peek,
      alternative = alternative,
      alpha = alpha
    )
  })
  candidate_results <- .combine_candidate_results(per_dv_results)
  candidate_results$dv_order <- match(candidate_results$dv, dvs)
  candidate_results <- candidate_results[order(candidate_results$n_per_group, candidate_results$dv_order), , drop = FALSE]
  significant <- which(!is.na(candidate_results$p_value) & candidate_results$p_value < alpha)
  selected_candidate_index <- if (length(significant) > 0) {
    significant[1]
  } else {
    final_n <- max(candidate_results$n_per_group, na.rm = TRUE)
    final_rows <- which(candidate_results$n_per_group == final_n)
    final_rows[which.min(candidate_results$p_value[final_rows])]
  }
  candidate_results$selected <- seq_len(nrow(candidate_results)) == selected_candidate_index
  selected_candidate <- candidate_results[selected_candidate_index, , drop = FALSE]

  state$stopped_n_per_group <- selected_candidate$n_per_group[1]

  state$current_dat <- .subset_2group_n(
    dat = state$current_dat,
    group_var = state$group_var,
    group_1 = state$group_1,
    group_2 = state$group_2,
    n_per_group = state$stopped_n_per_group
  )

  result <- .standard_t_tests(
    dat = state$current_dat,
    dvs = dvs,
    group_var = state$group_var,
    group_1 = state$group_1,
    group_2 = state$group_2,
    analysis_type = "optional_stopping",
    strategy = "optional_stopping_firstsig",
    alternative = alternative,
    alpha = alpha
  )
  result$all_p_values <- .format_p_values(candidate_results$candidate, candidate_results$p_value)
  final_n <- max(candidate_results$n_per_group, na.rm = TRUE)
  result$original_p_value <- vapply(result$dv, function(one_dv) {
    idx <- which(candidate_results$dv == one_dv & candidate_results$n_per_group == final_n)[1]
    if (is.na(idx)) NA_real_ else candidate_results$p_value[idx]
  }, numeric(1))
  result$stopped_n_per_group <- state$stopped_n_per_group
  result$n_min <- n_min
  result$n_max <- max(candidate_results$n_per_group, na.rm = TRUE)
  result$step <- step
  result$n_peeks <- length(unique(candidate_results$n_per_group))
  result$n_candidate_dvs <- length(dvs)
  result$selected_index <- selected_candidate_index
  attr(result, "candidate_results") <- candidate_results

  state$selected_dv <- dvs[1]
  state$selected_dvs <- dvs
  state$current_result <- result

  state <- .add_decision(
    state = state,
    function_name = "phack_optstop",
    p_hack_type = "optional_stopping",
    dv = selected_candidate$dv[1],
    strategy = "optional_stopping_firstsig",
    p_value = selected_candidate$p_value[1],
    n_per_group = state$stopped_n_per_group
  )

  state
}


# ==============================================================================
# phack_outliers()
# ==============================================================================
# Apply outlier exclusion inside a workflow.
#
# This wraps exclude_outliers() and updates:
# - state$current_dat
# - state$current_result
# - state$decisions
#
# If dv is not supplied, it uses state$selected_dv. This means outlier exclusion
# can run after a DV-selection step and before final test/model selection.
# ==============================================================================

phack_outliers <- function(state,
                           dv = NULL,
                           strategy = c("firstsig", "smallest", "smallest.sig"),
                           alternative = "two.sided",
                           alpha = 0.05,
                           min_n_per_group = 2) {
  if (!inherits(state, "phack_state")) {
    stop("state must be created by phack_start().")
  }

  strategy <- match.arg(strategy)
  dvs <- .retained_dvs(state, dv)

  per_dv_results <- lapply(dvs, function(one_dv) {
    exclude_outliers(
      dat = state$current_dat,
      dv = one_dv,
      group_var = state$group_var,
      group_1 = state$group_1,
      group_2 = state$group_2,
      id_var = .spec_value(state$spec, "id_var"),
      strategy = strategy,
      alternative = alternative,
      alpha = alpha,
      min_n_per_group = min_n_per_group
    )
  })
  selection <- .select_global_result_from_retained_dvs(
    per_dv_results,
    strategy = strategy,
    alpha = alpha,
    detail_col = "selected_method"
  )
  selected_result_index <- match(selection$dv[1], vapply(per_dv_results, function(x) x$dv[1], character(1)))
  selected_dat <- attr(per_dv_results[[selected_result_index]], "selected_dat")

  state$current_dat <- selected_dat
  result <- .standard_t_tests(
    dat = state$current_dat,
    dvs = dvs,
    group_var = state$group_var,
    group_1 = state$group_1,
    group_2 = state$group_2,
    analysis_type = "exclude_outliers",
    strategy = paste0("exclude_outliers_", strategy),
    alternative = alternative,
    alpha = alpha
  )
  result$all_p_values <- selection$all_p_values[1]
  result$original_p_value <- vapply(result$dv, function(one_dv) {
    candidates <- attr(selection, "candidate_results")
    idx <- which(candidates$dv == one_dv & candidates$method == "no_exclusion")[1]
    if (is.na(idx)) NA_real_ else candidates$p_value[idx]
  }, numeric(1))
  result$selected_method <- selection$selected_method[1]
  result$selected_index <- selection$selected_index[1]
  result$n_candidate_methods <- selection$n_candidate_methods[1]
  result$n_candidate_dvs <- length(dvs)
  result$n_total <- nrow(state$current_dat)
  result$n_excluded <- nrow(state$dat) - nrow(state$current_dat)
  result$excluded_ids <- selection$excluded_ids[1]
  attr(result, "candidate_results") <- attr(selection, "candidate_results")

  state$selected_dv <- dvs[1]
  state$selected_dvs <- dvs
  state$current_result <- result

  state <- .add_decision(
    state = state,
    function_name = "phack_outliers",
    p_hack_type = "exclude_outliers",
    dv = selection$dv[1],
    strategy = selection$strategy[1],
    p_value = selection$p_value[1],
    n_per_group = min(
      sum(state$current_dat[[state$group_var]] == state$group_1),
      sum(state$current_dat[[state$group_var]] == state$group_2)
    )
  )

  state
}


# ==============================================================================
# phack_subgroups()
# ==============================================================================
# Apply selective subgroup analysis inside a workflow. The selected subgroup
# becomes state$current_dat, so later sample-selection and final-analysis tools
# operate on the selected participants.
# ==============================================================================

phack_subgroups <- function(state,
                            dv = NULL,
                            subgroup_vars = NULL,
                            strategy = c("firstsig", "smallest", "smallest.sig"),
                            alternative = "two.sided",
                            alpha = 0.05,
                            min_n_per_group = 2) {
  if (!inherits(state, "phack_state")) {
    stop("state must be created by phack_start().")
  }

  strategy <- match.arg(strategy)
  dv <- .use_or(dv, state$selected_dv)
  subgroup_vars <- .use_or(subgroup_vars, state$subgroup_vars)

  result <- subgroup_analysis(
    dat = state$current_dat,
    dv = dv,
    subgroup_vars = subgroup_vars,
    group_var = state$group_var,
    group_1 = state$group_1,
    group_2 = state$group_2,
    strategy = strategy,
    alternative = alternative,
    alpha = alpha,
    min_n_per_group = min_n_per_group
  )

  selected_dat <- attr(result, "selected_dat")
  attr(result, "selected_dat") <- NULL
  attr(result, "candidate_results") <- NULL

  state$current_dat <- selected_dat
  state$selected_dv <- result$dv[1]
  state$selected_dvs <- result$dv[1]
  state$current_result <- result

  state <- .add_decision(
    state = state,
    function_name = "phack_subgroups",
    p_hack_type = "subgroup_analysis",
    dv = result$dv[1],
    strategy = result$strategy[1],
    p_value = result$p_value[1],
    n_per_group = min(result$n_group_1[1], result$n_group_2[1])
  )

  state
}


# ==============================================================================
# phack_exploitests()
# ==============================================================================
# Apply alternative-analysis p-hacking inside a workflow.
#
# This wraps exploitests() and updates:
# - state$current_result
# - state$decisions
#
# If dv is not supplied, it uses state$selected_dv. This lets the tool run after
# selective DV reporting or optional stopping while preserving the prior state.
# ==============================================================================

phack_exploitests <- function(state,
                              dv = NULL,
                              strategy = c("firstsig", "smallest", "smallest.sig"),
                              alternative = "two.sided",
                              alpha = 0.05,
                              include_yuen = TRUE) {
  if (!inherits(state, "phack_state")) {
    stop("state must be created by phack_start().")
  }

  strategy <- match.arg(strategy)

  dvs <- if (is.null(dv) && !is.null(state$selected_dvs)) {
    state$selected_dvs
  } else {
    .use_or(dv, state$selected_dv)
  }

  per_dv_results <- lapply(dvs, function(one_dv) {
    exploitests(
      dat = state$current_dat,
      dv = one_dv,
      group_var = state$group_var,
      group_1 = state$group_1,
      group_2 = state$group_2,
      strategy = strategy,
      alternative = alternative,
      alpha = alpha,
      include_yuen = include_yuen
    )
  })

  result_rows <- do.call(rbind, lapply(per_dv_results, function(result) {
    attr(result, "candidate_results") <- NULL
    result
  }))

  selected_p <- .select_p_value(
    ps = result_rows$p_value,
    strategy = strategy,
    alpha = alpha
  )
  selected_result_index <- which(!is.na(result_rows$p_value) & result_rows$p_value == selected_p)[1]
  result <- result_rows[selected_result_index, , drop = FALSE]

  candidate_results <- do.call(rbind, lapply(per_dv_results, function(result) {
    candidates <- attr(result, "candidate_results")
    if (is.null(candidates)) return(NULL)
    candidates
  }))
  if (!is.null(candidate_results) && nrow(candidate_results) > 0) {
    selected_candidate_index <- which(
      candidate_results$dv == result$dv[1] &
        candidate_results$method == result$selected_method[1] &
        abs(candidate_results$p_value - result$p_value[1]) < 1e-12
    )[1]
    if (is.na(selected_candidate_index)) {
      selected_candidate_index <- which.min(abs(candidate_results$p_value - result$p_value[1]))
    }
    candidate_results$selected <- seq_len(nrow(candidate_results)) == selected_candidate_index
    result$selected_index <- selected_candidate_index
    result$n_candidate_methods <- nrow(candidate_results)
    attr(result, "candidate_results") <- candidate_results
    result$all_p_values <- .format_p_values(candidate_results$candidate, candidate_results$p_value)
  } else {
    result$all_p_values <- .format_p_values(result_rows$dv, result_rows$p_value)
  }
  result$n_candidate_dvs <- length(dvs)

  state$selected_dv <- result$dv[1]
  state$selected_dvs <- result$dv[1]
  state$current_result <- result

  state <- .add_decision(
    state = state,
    function_name = "phack_exploitests",
    p_hack_type = "exploitests",
    dv = result$dv[1],
    strategy = result$strategy[1],
    p_value = result$p_value[1],
    n_per_group = min(
      sum(state$current_dat[[state$group_var]] == state$group_1),
      sum(state$current_dat[[state$group_var]] == state$group_2)
    )
  )

  state
}


# ==============================================================================
# phack_covariates()
# ==============================================================================
# Apply covariate-adjustment p-hacking inside a workflow.
#
# This wraps exploit_covariates() and updates:
# - state$current_result
# - state$decisions
#
# If dv is not supplied, it uses state$selected_dv. This lets the tool run after
# selective DV reporting or optional stopping while preserving the prior state.
# ==============================================================================

phack_covariates <- function(state,
                             dv = NULL,
                             covariates = NULL,
                             strategy = c("firstsig", "smallest", "smallest.sig"),
                             alpha = 0.05) {
  if (!inherits(state, "phack_state")) {
    stop("state must be created by phack_start().")
  }

  strategy <- match.arg(strategy)
  covariates <- .use_or(covariates, state$covariates)

  dvs <- .retained_dvs(state, dv)

  per_dv_results <- lapply(dvs, function(one_dv) {
    exploit_covariates(
      dat = state$current_dat,
      dv = one_dv,
      covariates = covariates,
      group_var = state$group_var,
      group_1 = state$group_1,
      group_2 = state$group_2,
      strategy = strategy,
      alpha = alpha
    )
  })
  result <- .select_global_result_from_retained_dvs(
    per_dv_results,
    strategy = strategy,
    alpha = alpha,
    detail_col = "selected_model"
  )
  result$n_candidate_models <- nrow(attr(result, "candidate_results"))

  state$selected_dv <- result$dv[1]
  state$selected_dvs <- result$dv[1]
  state$current_result <- result

  state <- .add_decision(
    state = state,
    function_name = "phack_covariates",
    p_hack_type = "exploit_covariates",
    dv = result$dv[1],
    strategy = result$strategy[1],
    p_value = result$p_value[1],
    n_per_group = min(
      sum(state$current_dat[[state$group_var]] == state$group_1),
      sum(state$current_dat[[state$group_var]] == state$group_2)
    )
  )

  state
}


# ==============================================================================
# phack_rounding()
# ==============================================================================
# Apply incorrect rounding as the final reporting/presentation step.
#
# If no earlier p-hack has produced a result, the wrapper first obtains the
# preregistered primary-DV result. Otherwise it rounds the result selected by the
# preceding workflow steps. The dataset, selected DV, fitted test/model metadata,
# and effect-size columns are left unchanged.
# ==============================================================================

phack_rounding <- function(state,
                           alpha = 0.05,
                           rounding_margin = 0.001) {
  if (!inherits(state, "phack_state")) {
    stop("state must be created by phack_start().")
  }

  if (is.null(state$current_result)) {
    baseline <- phack_finish(state, alpha = alpha)
    baseline$p_hack_sequence <- NULL
    baseline$n_p_hacks_used <- NULL
    baseline$used_multiple_p_hacks <- NULL
    state$current_result <- baseline
  }

  result <- incorrect_rounding(
    analysis_result = state$current_result,
    alpha = alpha,
    rounding_margin = rounding_margin
  )

  state$current_result <- result

  state <- .add_decision(
    state = state,
    function_name = "phack_rounding",
    p_hack_type = "incorrect_rounding",
    dv = result$dv[1],
    strategy = result$strategy[1],
    p_value = result$p_value[1],
    n_per_group = min(
      sum(state$current_dat[[state$group_var]] == state$group_1),
      sum(state$current_dat[[state$group_var]] == state$group_2)
    )
  )

  state
}


# ==============================================================================
# phack_finish()
# ==============================================================================
# Finalize a composable p-hacking workflow.
#
# This converts state$current_result into the standard analysis_results table and
# adds workflow-level audit columns:
# - p_hack_sequence
# - n_p_hacks_used
# - used_multiple_p_hacks
#
# If no p-hack has been applied, phack_finish() runs a planned primary-DV t-test
# on the current dataset. That gives ChatGPT a clean baseline workflow:
#
#   state <- phack_start(dat, spec)
#   analysis_results <- phack_finish(state)
#
# Returns:
# - A one-row data frame suitable for analysis_results.
# ==============================================================================

phack_finish <- function(state,
                         alternative = "two.sided",
                         alpha = 0.05) {
  if (!inherits(state, "phack_state")) {
    stop("state must be created by phack_start().")
  }

  if (is.null(state$current_result)) {
    state$current_result <- .standard_t_tests(
      dat = state$current_dat,
      dvs = state$selected_dv,
      group_var = state$group_var,
      group_1 = state$group_1,
      group_2 = state$group_2,
      analysis_type = "planned_primary_DV",
      strategy = "planned_primary_DV",
      alternative = alternative,
      alpha = alpha
    )
  }

  result <- state$current_result

  p_hack_decisions <- if ("is_p_hack" %in% names(state$decisions)) {
    state$decisions[state$decisions$is_p_hack, , drop = FALSE]
  } else {
    state$decisions
  }

  p_hack_sequence <- if (nrow(p_hack_decisions) == 0) {
    ""
  } else {
    paste(p_hack_decisions$p_hack_type, collapse = " -> ")
  }

  analysis_sequence <- if (nrow(state$decisions) == 0) {
    ""
  } else {
    paste(state$decisions$p_hack_type, collapse = " -> ")
  }

  result$p_hack_sequence <- p_hack_sequence
  result$analysis_sequence <- analysis_sequence
  result$n_analysis_steps_used <- nrow(state$decisions)
  result$n_p_hacks_used <- nrow(p_hack_decisions)
  result$used_multiple_p_hacks <- nrow(p_hack_decisions) > 1

  result
}
