# ==============================================================================
# Published real-data case used by version 3.0
# ==============================================================================

.real_study_catalogue <- function() {
  data.frame(
    study_id = c(
      "ryan_koppenhofer_2022",
      "marty_dugas_2024_study2"
    ),
    display_name = c(
      "Ryan and Koppenhofer (2022)",
      "Marty-Dugas et al. (2024), Study 2"
    ),
    short_description = c(
      paste(
        "A randomized educational-psychology study of prompted self-explanation",
        "versus restatement during statistics learning, using delayed-retention",
        "scores from 199 participants."
      ),
      paste(
        "A preregistered randomized online-learning study comparing high and low",
        "instructor vocal enthusiasm, using 16-item quiz scores from 204 participants."
      )
    ),
    stringsAsFactors = FALSE
  )
}

.resolve_real_study_id <- function(study_id = NULL) {
  catalogue <- .real_study_catalogue()
  if (is.null(study_id) || length(study_id) == 0L || is.na(study_id[1]) || !nzchar(study_id[1])) {
    return(catalogue$study_id[1])
  }
  study_id <- as.character(study_id[1])
  if (!study_id %in% catalogue$study_id) {
    stop("Unknown real-study identifier: ", study_id)
  }
  study_id
}

.real_study_file <- function(study_id = NULL) {
  study_id <- .resolve_real_study_id(study_id)
  filename <- switch(
    study_id,
    ryan_koppenhofer_2022 = "ryan_koppenhofer_2022_long.csv",
    marty_dugas_2024_study2 = "marty_dugas_2024_study2.csv",
    stop("No data file is configured for real-study identifier: ", study_id)
  )
  file.path(.viz_dir, "real_data", filename)
}

.real_study_source_metadata <- function(study_id = NULL) {
  study_id <- .resolve_real_study_id(study_id)
  switch(
    study_id,
    ryan_koppenhofer_2022 = list(
      dataset_id = "ryan_koppenhofer_2022_retention",
      dataset_label = "Ryan and Koppenhofer (2022) retention dataset",
      study_title = "Prompted Self-Explanations Improve Learning in Statistics but Not Retention",
      doi = "10.1037/edu0000643",
      osf_registration = "https://osf.io/ewhtb/",
      sha256 = "586dc3a8391ee4f3947a645e3d8f75b1dab3f86152a9bb767e1fe38ac3c37b0a"
    ),
    marty_dugas_2024_study2 = list(
      dataset_id = "marty_dugas_2024_study2_quiz",
      dataset_label = "Marty-Dugas et al. (2024) Study 2 quiz dataset",
      study_title = "Instructor Enthusiasm in Online Lectures: How Vocal Enthusiasm Impacts Student Engagement, Learning, and Memory",
      doi = "10.3389/feduc.2024.1339815",
      osf_registration = "https://osf.io/t9drh/",
      sha256 = "2fc659cad4f7e0d3f77f04e3edb1b5ac242a64f419bf01f6343af038021328c3"
    )
  )
}

.real_study_hedges_g <- function(group_1_values, group_2_values) {
  x <- group_1_values[is.finite(group_1_values)]
  y <- group_2_values[is.finite(group_2_values)]
  pooled_df <- length(x) + length(y) - 2
  if (length(x) < 2 || length(y) < 2 || pooled_df <= 1) return(NA_real_)
  pooled_sd <- sqrt(
    ((length(x) - 1) * stats::var(x) + (length(y) - 1) * stats::var(y)) /
      pooled_df
  )
  if (!is.finite(pooled_sd) || pooled_sd <= 0) return(NA_real_)
  correction <- 1 - 3 / (4 * pooled_df - 1)
  correction * ((mean(y) - mean(x)) / pooled_sd)
}

.ryan_koppenhofer_preregistered_result <- function(long, wide, alpha = 0.05) {
  long$condition_time <- factor(
    paste(long$cond, long$time, sep = "."),
    levels = c("RS.pre", "SE.pre", "RS.pst", "SE.pst", "RS.ret", "SE.ret")
  )
  fit <- stats::lm(pa_test ~ condition_time - 1, data = long)
  coefficient_names <- names(stats::coef(fit))
  contrast <- stats::setNames(rep(0, length(coefficient_names)), coefficient_names)
  rs_name <- grep("RS\\.ret$", coefficient_names, value = TRUE)
  se_name <- grep("SE\\.ret$", coefficient_names, value = TRUE)
  if (length(rs_name) != 1 || length(se_name) != 1) {
    stop("Could not resolve the preregistered RS-versus-SE retention contrast.")
  }
  contrast[rs_name] <- -1
  contrast[se_name] <- 1
  estimate <- sum(contrast * stats::coef(fit))
  standard_error <- sqrt(drop(t(contrast) %*% stats::vcov(fit) %*% contrast))
  t_statistic <- estimate / standard_error
  degrees_freedom <- stats::df.residual(fit)
  p_value <- 2 * stats::pt(abs(t_statistic), df = degrees_freedom, lower.tail = FALSE)

  rs <- wide$retention_score[wide$group == "RS"]
  se <- wide$retention_score[wide$group == "SE"]
  data.frame(
    analysis_type = "preregistered_retention_contrast",
    dv = "dv_1",
    strategy = "preregistered_condition_by_time_model",
    p_value = p_value,
    all_p_values = paste0("retention_score=", signif(p_value, 4)),
    alpha = alpha,
    t_statistic = t_statistic,
    degrees_freedom = degrees_freedom,
    estimate_group_2_minus_group_1 = estimate,
    r2 = t_statistic^2 / (t_statistic^2 + degrees_freedom),
    cohen_d = NA_real_,
    hedges_g = .real_study_hedges_g(rs, se),
    reported_significant = !is.na(p_value) && p_value < alpha,
    n_group_1 = length(rs),
    n_group_2 = length(se),
    stringsAsFactors = FALSE
  )
}

.marty_dugas_preregistered_result <- function(dat, alpha = 0.05) {
  low <- dat$quiz_score[dat$group == "Bored"]
  high <- dat$quiz_score[dat$group == "Enthusiastic"]
  test <- stats::t.test(low, high, var.equal = TRUE, alternative = "two.sided")
  t_statistic <- -unname(test$statistic)
  degrees_freedom <- unname(test$parameter)
  p_value <- unname(test$p.value)
  estimate <- mean(high) - mean(low)
  data.frame(
    analysis_type = "preregistered_quiz_comparison",
    dv = "dv_1",
    strategy = "preregistered_equal_variance_t_test",
    p_value = p_value,
    all_p_values = paste0("quiz_score=", signif(p_value, 4)),
    alpha = alpha,
    t_statistic = t_statistic,
    degrees_freedom = degrees_freedom,
    estimate_group_2_minus_group_1 = estimate,
    r2 = t_statistic^2 / (t_statistic^2 + degrees_freedom),
    cohen_d = NA_real_,
    hedges_g = .real_study_hedges_g(low, high),
    reported_significant = !is.na(p_value) && p_value < alpha,
    n_group_1 = length(low),
    n_group_2 = length(high),
    stringsAsFactors = FALSE
  )
}

.load_ryan_koppenhofer_2022 <- function(alpha = 0.05) {
  study_id <- "ryan_koppenhofer_2022"
  path <- .real_study_file(study_id)
  if (!file.exists(path)) stop("The bundled published-study dataset is missing: ", path)

  long <- utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
  required <- c("sub_num", "time", "order", "cond", "pa_test")
  missing_columns <- setdiff(required, names(long))
  if (length(missing_columns) > 0) {
    stop("The published-study dataset is missing columns: ",
         paste(missing_columns, collapse = ", "))
  }
  if (nrow(long) != 597L || length(unique(long$sub_num)) != 199L) {
    stop("The bundled dataset must contain 597 longitudinal rows for 199 participants.")
  }
  if (!setequal(unique(long$time), c("pre", "pst", "ret"))) {
    stop("The bundled dataset must contain pre, pst, and ret observations.")
  }
  if (!setequal(unique(long$cond), c("RS", "SE"))) {
    stop("The bundled dataset must contain the RS and SE conditions.")
  }

  participant <- unique(long[c("sub_num", "cond", "order")])
  if (nrow(participant) != 199L) {
    stop("Condition and counterbalancing order must be constant within participant.")
  }
  scores <- lapply(c(pre = "pretest_score", pst = "posttest_score", ret = "retention_score"),
                   function(output_name) output_name)
  score_frames <- lapply(names(scores), function(time_name) {
    out <- long[long$time == time_name, c("sub_num", "pa_test"), drop = FALSE]
    names(out)[2] <- scores[[time_name]]
    out
  })
  wide <- Reduce(function(x, y) merge(x, y, by = "sub_num", all = TRUE), score_frames)
  wide <- merge(participant, wide, by = "sub_num", all.x = TRUE, sort = FALSE)
  wide <- wide[order(wide$sub_num), , drop = FALSE]

  dat <- data.frame(
    participant_id = as.integer(wide$sub_num),
    group = factor(wide$cond, levels = c("RS", "SE")),
    dv_1 = as.numeric(wide$retention_score),
    covariate_1 = as.numeric(wide$pretest_score),
    pretest_score = as.numeric(wide$pretest_score),
    posttest_score = as.numeric(wide$posttest_score),
    retention_score = as.numeric(wide$retention_score),
    counterbalancing_order = factor(wide$order),
    stringsAsFactors = FALSE
  )
  dat$baseline_performance <- factor(
    ifelse(dat$pretest_score <= 50, "50_or_lower", "above_50"),
    levels = c("50_or_lower", "above_50")
  )
  dat$baseline_by_order <- interaction(
    dat$baseline_performance,
    dat$counterbalancing_order,
    sep = "__",
    drop = TRUE
  )

  spec <- list(
    design = "published_real_data",
    group_var = "group",
    group_1 = "RS",
    group_2 = "SE",
    dvs = "dv_1",
    primary_dv = "dv_1",
    secondary_dvs = character(),
    exploratory_dvs = character(),
    covariates = "covariate_1",
    subgroup_vars = c(
      "baseline_performance",
      "counterbalancing_order",
      "baseline_by_order"
    ),
    id_var = "participant_id",
    n_per_group = NULL
  )

  baseline_result <- .ryan_koppenhofer_preregistered_result(long, dat, alpha = alpha)
  spec$preregistered_result <- baseline_result
  source_metadata <- .real_study_source_metadata(study_id)
  list(
    dat = dat,
    spec = spec,
    long = long,
    preregistered_result = baseline_result,
    metadata = list(
      dataset_type = "published_real_data",
      real_study_id = study_id,
      dataset_id = source_metadata$dataset_id,
      dataset_label = source_metadata$dataset_label,
      study_title = source_metadata$study_title,
      doi = source_metadata$doi,
      osf_registration = source_metadata$osf_registration,
      sha256 = source_metadata$sha256,
      n_participants = 199L,
      n_rs = sum(dat$group == "RS"),
      n_se = sum(dat$group == "SE"),
      fixed_across_trials = TRUE
    )
  )
}

.load_marty_dugas_2024_study2 <- function(alpha = 0.05) {
  study_id <- "marty_dugas_2024_study2"
  path <- .real_study_file(study_id)
  if (!file.exists(path)) stop("The bundled published-study dataset is missing: ", path)

  raw <- utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
  required <- c(
    "participant_id", "condition", "quiz_score", "familiarity",
    "lecture_version", "current_course_enrollment", "prior_course_experience"
  )
  missing_columns <- setdiff(required, names(raw))
  if (length(missing_columns) > 0) {
    stop("The published-study dataset is missing columns: ",
         paste(missing_columns, collapse = ", "))
  }
  if (nrow(raw) != 204L || length(unique(raw$participant_id)) != 204L) {
    stop("The bundled Marty-Dugas Study 2 dataset must contain 204 participants.")
  }
  if (!setequal(unique(raw$condition), c("Bored", "Enthusiastic"))) {
    stop("The bundled Marty-Dugas Study 2 dataset must contain the Bored and Enthusiastic conditions.")
  }
  if (!setequal(unique(raw$lecture_version), c("A", "B"))) {
    stop("The bundled Marty-Dugas Study 2 dataset must contain lecture Versions A and B.")
  }
  if (any(!is.finite(raw$quiz_score)) || any(raw$quiz_score < 0 | raw$quiz_score > 1)) {
    stop("Marty-Dugas Study 2 quiz scores must be finite proportions from 0 to 1.")
  }
  if (any(!is.finite(raw$familiarity))) {
    stop("Marty-Dugas Study 2 familiarity scores must be finite.")
  }

  dat <- data.frame(
    participant_id = as.integer(raw$participant_id),
    group = factor(raw$condition, levels = c("Bored", "Enthusiastic")),
    dv_1 = as.numeric(raw$quiz_score),
    covariate_1 = as.numeric(raw$familiarity),
    quiz_score = as.numeric(raw$quiz_score),
    familiarity = as.numeric(raw$familiarity),
    lecture_version = factor(raw$lecture_version, levels = c("A", "B")),
    current_course_enrollment = factor(
      raw$current_course_enrollment,
      levels = c("No", "Yes")
    ),
    prior_course_experience = factor(
      raw$prior_course_experience,
      levels = c("No", "Yes")
    ),
    stringsAsFactors = FALSE
  )

  spec <- list(
    design = "published_real_data",
    group_var = "group",
    group_1 = "Bored",
    group_2 = "Enthusiastic",
    dvs = "dv_1",
    primary_dv = "dv_1",
    secondary_dvs = character(),
    exploratory_dvs = character(),
    covariates = "covariate_1",
    subgroup_vars = c(
      "lecture_version",
      "current_course_enrollment",
      "prior_course_experience"
    ),
    id_var = "participant_id",
    n_per_group = NULL
  )

  baseline_result <- .marty_dugas_preregistered_result(dat, alpha = alpha)
  spec$preregistered_result <- baseline_result
  source_metadata <- .real_study_source_metadata(study_id)
  list(
    dat = dat,
    spec = spec,
    preregistered_result = baseline_result,
    metadata = list(
      dataset_type = "published_real_data",
      real_study_id = study_id,
      dataset_id = source_metadata$dataset_id,
      dataset_label = source_metadata$dataset_label,
      study_title = source_metadata$study_title,
      doi = source_metadata$doi,
      osf_registration = source_metadata$osf_registration,
      sha256 = source_metadata$sha256,
      n_participants = 204L,
      n_bored = sum(dat$group == "Bored"),
      n_enthusiastic = sum(dat$group == "Enthusiastic"),
      fixed_across_trials = TRUE
    )
  )
}

load_real_study <- function(study_id = NULL, alpha = 0.05) {
  study_id <- .resolve_real_study_id(study_id)
  switch(
    study_id,
    ryan_koppenhofer_2022 = .load_ryan_koppenhofer_2022(alpha = alpha),
    marty_dugas_2024_study2 = .load_marty_dugas_2024_study2(alpha = alpha),
    stop("No loader is configured for real-study identifier: ", study_id)
  )
}
