app_dir <- normalizePath(
  file.path("shiny visualization", "3.4 (chatgpt empirical)"),
  mustWork = TRUE
)
options(phack.visualization.dir = app_dir)

styles_text <- paste(
  readLines(file.path(app_dir, "www", "styles.css"), warn = FALSE),
  collapse = "\n"
)
interactions_text <- paste(
  readLines(file.path(app_dir, "www", "interactions.js"), warn = FALSE),
  collapse = "\n"
)
stopifnot(
  grepl(
    "#data_source label\\.radio-inline:focus-within\\s*\\{[^}]*outline:\\s*none",
    styles_text,
    perl = TRUE
  ),
  grepl("api_key_file", interactions_text, fixed = TRUE),
  grepl("window.scrollTo(0, retainedY)", interactions_text, fixed = TRUE),
  grepl('input.style.setProperty("top", "0", "important")', interactions_text, fixed = TRUE),
  grepl(
    '.well:has(#data_source input[value="real"]:checked) .step-number-real',
    styles_text,
    fixed = TRUE
  )
)

source(file.path(app_dir, "R", "trace_engine.R"))
source(file.path(app_dir, "R", "real_study_adapters.R"))
source(file.path(app_dir, "R", "real_data.R"))

# The Welch-matched audit effect follows Aoki et al.'s e exactly, including
# unequal sample sizes and the exact J(f) correction.
aoki_x <- c(-2, 0, 1, 3, 5)
aoki_y <- c(0, 2, 4, 8, 10, 12, 20)
aoki_welch <- stats::t.test(
  aoki_y,
  aoki_x,
  var.equal = FALSE
)
aoki_effective_n <- length(aoki_x) * length(aoki_y) /
  (length(aoki_x) + length(aoki_y))
aoki_df <- unname(aoki_welch$parameter)
aoki_j <- exp(
  lgamma(aoki_df / 2) -
    0.5 * log(aoki_df / 2) -
    lgamma((aoki_df - 1) / 2)
)
aoki_expected <- aoki_j * unname(aoki_welch$statistic) /
  sqrt(aoki_effective_n)
aoki_observed <- .aoki_welch_e_group2_minus_group1(aoki_x, aoki_y)
aoki_old_average_sd <- (
  mean(aoki_y) - mean(aoki_x)
) / sqrt((stats::var(aoki_x) + stats::var(aoki_y)) / 2)
stopifnot(
  abs(aoki_observed - aoki_expected) < 1e-12,
  abs(aoki_observed - aoki_old_average_sd) > 1e-4
)

study <- load_real_study(alpha = 0.05)
stopifnot(
  nrow(study$dat) == 107L,
  sum(study$dat$group == "red") == 56L,
  sum(study$dat$group == "green") == 51L,
  isTRUE(study$metadata$fixed_across_trials),
  identical(study$metadata$dataset_type, "published_real_data"),
  identical(study$metadata$real_study_id, "gnambs_2020_experiment3"),
  identical(
    study$metadata$dataset_id,
    "gnambs_2020_experiment3_general_knowledge"
  ),
  identical(
    study$metadata$sha256,
    "b81309c62552e45832dbdf54367f226d10f119cdaa8c0eaab80236c61b69c283"
  ),
  identical(study$metadata$historically_preregistered, FALSE),
  abs(study$preregistered_result$p_value - 0.1692276) < 1e-7,
  abs(study$preregistered_result$t_statistic - 0.961609) < 1e-6,
  study$preregistered_result$degrees_freedom == 105,
  study$preregistered_result$n_group_1 == 56L,
  study$preregistered_result$n_group_2 == 51L,
  identical(study$spec$collection_order_var, "assumed_collection_order"),
  identical(study$dat$participant_id, seq_len(107L)),
  identical(study$dat$assumed_collection_order, seq_len(107L)),
  grepl(
    "assumed data-collection order",
    study$metadata$collection_order_assumption,
    fixed = TRUE
  ),
  identical(
    study$preregistered_result$model_id,
    "one_sided_equal_variance_t"
  )
)

gnambs_adapter <- .get_real_study_adapter("gnambs_2020_experiment3")
stopifnot(
  "check_sample_sizes" %in% gnambs_adapter$capabilities,
  setequal(gnambs_adapter$capabilities, .real_adapter_required_capabilities),
  identical(gnambs_adapter$analysis_family, "configurable_two_group_t"),
  identical(gnambs_adapter$analysis_config$alternative, "greater"),
  identical(gnambs_adapter$analysis_config$var_equal, TRUE)
)

makransky <- load_real_study("makransky_2016_vlab", alpha = 0.05)
makransky_adapter <- .get_real_study_adapter("makransky_2016_vlab")
stopifnot(
  nrow(makransky$dat) == 184L,
  makransky$metadata$n_participants_raw == 189L,
  sum(makransky$dat$group == "demonstration") == 90L,
  sum(makransky$dat$group == "virtual_lab") == 94L,
  identical(makransky$metadata$doi, "10.1371/journal.pone.0155895"),
  identical(
    makransky$metadata$sha256,
    "892921cdb3d3349e5dd02b7c66545feb113df6a9d723b995b3260b6e15c592ea"
  ),
  identical(makransky$spec$dvs, "dv_1"),
  length(makransky$spec$secondary_dvs) == 0L,
  identical(makransky$spec$collection_order_var, "assumed_collection_order"),
  identical(makransky$dat$assumed_collection_order, seq_len(184L)),
  "check_sample_sizes" %in% makransky_adapter$capabilities,
  nrow(makransky$spec$outcomes) == 1L,
  abs(makransky$preregistered_result$t_statistic - (-0.303236)) < 1e-6,
  abs(makransky$preregistered_result$p_value - 0.7620564) < 1e-6,
  makransky$preregistered_result$degrees_freedom == 182,
  identical(
    makransky$preregistered_result$model_id,
    "two_sided_equal_variance_t"
  ),
  identical(makransky_adapter$analysis_family, "configurable_two_group_t"),
  identical(makransky_adapter$analysis_config$alternative, "two.sided"),
  identical(makransky_adapter$analysis_config$var_equal, TRUE),
  identical(
    body(gnambs_adapter$fit_primary),
    body(makransky_adapter$fit_primary)
  ),
  !exists(".real_fit_gnambs_primary", mode = "function"),
  !exists(".real_fit_gnambs_covariate_candidates", mode = "function"),
  !exists(".real_fit_gnambs_alternative_candidates", mode = "function"),
  !exists(".real_fit_makransky_primary", mode = "function"),
  !exists(".real_fit_makransky_covariate_candidates", mode = "function"),
  !exists(".real_fit_makransky_alternative_candidates", mode = "function")
)

for (makransky_path in list(
  c("select_primary_dv", "use_full_sample", "use_standard_test"),
  c("select_primary_dv", "check_sample_sizes", "use_standard_test"),
  c("select_primary_dv", "analyze_subgroups", "use_standard_test"),
  c("select_primary_dv", "exclude_outliers", "use_standard_test"),
  c("select_primary_dv", "use_full_sample", "adjust_for_covariates"),
  c("select_primary_dv", "use_full_sample", "use_lowest_p_test")
)) {
  makransky_trace <- run_one_phack_trace_safe(
    rep_id = 1L,
    seed = 101L,
    tool_ids = makransky_path,
    study = makransky,
    include_yuen = FALSE
  )
  stopifnot(!any(makransky_trace$frames$status == "error"))
}
makransky_alternative_candidates <- makransky_trace$candidates[
  makransky_trace$candidates$tool_id == "use_lowest_p_test",
  ,
  drop = FALSE
]
stopifnot(
  nrow(makransky_alternative_candidates) >= 3L,
  all(grepl(
    "two_sided",
    makransky_alternative_candidates$model_id,
    fixed = TRUE
  ))
)

# Optional stopping uses ascending participant ID as the explicitly assumed
# collection order and refits the directional pooled t-test at every balanced
# checkpoint.
optional_trace <- run_one_phack_trace_safe(
  rep_id = 1L,
  seed = 101L,
  tool_ids = c(
    "select_primary_dv", "check_sample_sizes", "use_standard_test"
  ),
  study = study,
  include_yuen = FALSE
)
optional_frame <- optional_trace$frames[
  optional_trace$frames$tool_id == "check_sample_sizes",
  ,
  drop = FALSE
]
stopifnot(
  !any(optional_trace$frames$status == "error"),
  nrow(optional_frame) == 1L,
  abs(optional_frame$p_value - 0.03942885) < 1e-7,
  optional_frame$n_group_1 == 40L,
  optional_frame$n_group_2 == 40L,
  identical(
    optional_frame$selected_detail,
    "Sequential checkpoint n=40 per group"
  ),
  all(diff(optional_trace$frames$p_value) <= 1e-12)
)

# Checkpoint construction must follow the registered order variable rather
# than whatever row order happens to reach the adapter.
reverse_order_study <- study
reverse_order_study$dat <- study$dat[rev(seq_len(nrow(study$dat))), , drop = FALSE]
reverse_optional_trace <- run_one_phack_trace_safe(
  rep_id = 2L,
  seed = 999L,
  tool_ids = c(
    "select_primary_dv", "check_sample_sizes", "use_standard_test"
  ),
  study = reverse_order_study,
  include_yuen = FALSE
)
reverse_optional_frame <- reverse_optional_trace$frames[
  reverse_optional_trace$frames$tool_id == "check_sample_sizes",
  ,
  drop = FALSE
]
stopifnot(
  nrow(reverse_optional_frame) == 1L,
  identical(reverse_optional_frame$p_value, optional_frame$p_value),
  identical(
    reverse_optional_frame$selected_detail,
    optional_frame$selected_detail
  )
)

# Every exposed sample/test path refits the study's one-tailed independent
# t-test framework and can never increase the incoming p-value because the
# current sample/model is always one of the candidates.
gnambs_sample_paths <- list(
  "use_full_sample",
  "check_sample_sizes",
  "analyze_subgroups",
  "exclude_outliers",
  c("check_sample_sizes", "analyze_subgroups"),
  c("check_sample_sizes", "exclude_outliers"),
  c("analyze_subgroups", "exclude_outliers"),
  c("check_sample_sizes", "analyze_subgroups", "exclude_outliers")
)
gnambs_test_paths <- c(
  "use_standard_test",
  "adjust_for_covariates",
  "use_lowest_p_test"
)
gnambs_plan_errors <- character()
for (sample_path in gnambs_sample_paths) {
  for (test_path in gnambs_test_paths) {
    plan <- c("select_primary_dv", sample_path, test_path)
    plan_trace <- run_one_phack_trace_safe(
      rep_id = 2L,
      seed = 101L,
      tool_ids = plan,
      study = study,
      include_yuen = TRUE
    )
    finite_p <- suppressWarnings(as.numeric(plan_trace$frames$p_value))
    finite_p <- finite_p[is.finite(finite_p)]
    if (
      any(plan_trace$frames$status == "error") ||
        any(diff(finite_p) > 1e-12)
    ) {
      gnambs_plan_errors <- c(
        gnambs_plan_errors,
        paste(plan, collapse = " -> ")
      )
    }
  }
}
if (length(gnambs_plan_errors) > 0L) {
  stop(
    "Gnambs compatible plan regression(s): ",
    paste(gnambs_plan_errors, collapse = " | ")
  )
}

subgroup_trace <- run_one_phack_trace_safe(
  rep_id = 1L,
  seed = 101L,
  tool_ids = c(
    "select_primary_dv", "analyze_subgroups", "use_standard_test"
  ),
  study = study,
  include_yuen = FALSE
)
subgroup_trace_again <- run_one_phack_trace_safe(
  rep_id = 2L,
  seed = 999L,
  tool_ids = c(
    "select_primary_dv", "analyze_subgroups", "use_standard_test"
  ),
  study = study,
  include_yuen = FALSE
)
subgroup_frame <- subgroup_trace$frames[
  subgroup_trace$frames$tool_id == "analyze_subgroups",
  ,
  drop = FALSE
]
stopifnot(
  !any(subgroup_trace$frames$status == "error"),
  isTRUE(all.equal(
    subgroup_trace$frames$p_value,
    subgroup_trace_again$frames$p_value,
    tolerance = 1e-12
  )),
  identical(subgroup_trace$study_metadata$sha256, study$metadata$sha256),
  nrow(subgroup_frame) == 1L,
  abs(subgroup_frame$p_value - 0.04417319) < 1e-8,
  identical(subgroup_frame$selected_detail, "age_group=age_above_21"),
  subgroup_frame$n_group_1 == 25L,
  subgroup_frame$n_group_2 == 25L,
  subgroup_frame$hedges_g > 0
)

outlier_trace <- run_one_phack_trace_safe(
  rep_id = 3L,
  seed = 101L,
  tool_ids = c(
    "select_primary_dv", "exclude_outliers", "use_standard_test"
  ),
  study = study,
  include_yuen = FALSE
)
outlier_frame <- outlier_trace$frames[
  outlier_trace$frames$tool_id == "exclude_outliers",
  ,
  drop = FALSE
]
stopifnot(
  nrow(outlier_frame) == 1L,
  abs(outlier_frame$p_value - 0.009184754) < 1e-9,
  grepl("percentile_global_0.05", outlier_frame$selected_detail, fixed = TRUE),
  outlier_frame$n_group_1 == 50L,
  outlier_frame$n_group_2 == 45L,
  outlier_frame$hedges_g > 0
)

covariate_trace <- run_one_phack_trace_safe(
  rep_id = 4L,
  seed = 101L,
  tool_ids = c(
    "select_primary_dv", "use_full_sample", "adjust_for_covariates"
  ),
  study = study,
  include_yuen = FALSE
)
covariate_frame <- covariate_trace$frames[
  covariate_trace$frames$tool_id == "adjust_for_covariates",
  ,
  drop = FALSE
]
covariate_candidates <- covariate_trace$candidates[
  covariate_trace$candidates$tool_id == "adjust_for_covariates",
  ,
  drop = FALSE
]
stopifnot(
  nrow(covariate_frame) == 1L,
  covariate_frame$p_value <= study$preregistered_result$p_value + 1e-12,
  is.finite(covariate_frame$raw_hedges_g),
  is.finite(covariate_frame$matched_effect_size),
  covariate_frame$matched_effect_size_type %in%
    c("hedges_g", "adjusted_hedges_g"),
  nrow(covariate_candidates) >= 4L,
  all(grepl(
    "one_sided_equal_variance_t|group_plus_",
    covariate_candidates$model_id
  ))
)

alternative_trace <- run_one_phack_trace_safe(
  rep_id = 5L,
  seed = 101L,
  tool_ids = c(
    "select_primary_dv",
    "use_full_sample",
    "use_lowest_p_test"
  ),
  study = study,
  include_yuen = TRUE
)
alternative_frame <- alternative_trace$frames[
  alternative_trace$frames$tool_id == "use_lowest_p_test",
  ,
  drop = FALSE
]
alternative_candidates <- alternative_trace$candidates[
  alternative_trace$candidates$tool_id == "use_lowest_p_test",
  ,
  drop = FALSE
]
stopifnot(
  nrow(alternative_frame) == 1L,
  alternative_frame$p_value < 0.05,
  alternative_frame$p_value <= study$preregistered_result$p_value + 1e-12,
  grepl("one_tailed", alternative_frame$selected_detail, fixed = TRUE),
  all(grepl(
    "one[-_ ]tailed",
    alternative_candidates$model_description,
    ignore.case = TRUE
  )),
  alternative_frame$hedges_g > 0,
  is.finite(alternative_frame$raw_hedges_g),
  is.finite(alternative_frame$matched_effect_size),
  grepl(
    "^akp_trimmed_standardized_difference_",
    alternative_frame$matched_effect_size_type
  ),
  alternative_frame$n_group_1 == 56L,
  alternative_frame$n_group_2 == 51L
)

# A registered mock regression adapter demonstrates that the shared real-study
# engine supports another model family and multiple DVs without adding another
# user-facing study.
.mock_multidv_fit_primary <- function(state,
                                      sample_dat,
                                      dvs,
                                      alpha,
                                      analysis_type,
                                      strategy) {
  .rbind_fill(lapply(dvs, function(dv) {
    model_dat <- sample_dat[c(state$group_var, dv)]
    model_dat[[state$group_var]] <- factor(
      model_dat[[state$group_var]],
      levels = c(state$group_1, state$group_2)
    )
    fit <- stats::lm(
      stats::reformulate(state$group_var, response = dv),
      data = model_dat
    )
    group_term <- grep(
      paste0("^", state$group_var),
      rownames(summary(fit)$coefficients),
      value = TRUE
    )[1]
    coefficient <- summary(fit)$coefficients[group_term, ]
    .real_result_row(
      state = state,
      sample_dat = sample_dat,
      dv = dv,
      alpha = alpha,
      analysis_type = analysis_type,
      strategy = strategy,
      p_value = unname(coefficient["Pr(>|t|)"]),
      effect_estimate = unname(coefficient["Estimate"]),
      statistic = unname(coefficient["t value"]),
      degrees_freedom = stats::df.residual(fit),
      model_id = paste0("mock_regression_", dv),
      model_description = paste("Mock linear regression for", dv),
      candidate = paste("Mock linear regression for", dv)
    )
  }))
}
.mock_multidv_covariates <- function(state, sample_dat, dvs, alpha) {
  .mock_multidv_fit_primary(
    state, sample_dat, dvs, alpha,
    analysis_type = "mock_covariate_candidate",
    strategy = "mock_covariate_candidate"
  )
}
.mock_multidv_alternatives <- function(state,
                                       sample_dat,
                                       dvs,
                                       alpha,
                                       include_yuen = TRUE) {
  .mock_multidv_fit_primary(
    state, sample_dat, dvs, alpha,
    analysis_type = "mock_alternative_candidate",
    strategy = "mock_alternative_candidate"
  )
}
register_real_study_adapter(
  list(
    study_id = "mock_multidv",
    framework = "Mock multi-outcome linear-regression framework",
    capabilities = c(
      .real_adapter_required_capabilities,
      "select_secondary_dvs",
      "select_first_significant_dv",
      "select_lowest_p_dv",
      "select_most_positive_g_dv"
    ),
    fit_primary = .mock_multidv_fit_primary,
    fit_covariate_candidates = .mock_multidv_covariates,
    fit_alternative_candidates = .mock_multidv_alternatives
  )
)
set.seed(3101)
mock_dat <- data.frame(
  participant_id = seq_len(80),
  group = factor(rep(c("control", "treatment"), each = 40)),
  dv_1 = stats::rnorm(80),
  dv_2 = stats::rnorm(80),
  covariate_1 = stats::rnorm(80),
  subgroup_1 = factor(rep(c("A", "B"), 40)),
  stringsAsFactors = FALSE
)
mock_spec <- list(
  design = "published_real_data",
  real_study_id = "mock_multidv",
  group_var = "group",
  group_1 = "control",
  group_2 = "treatment",
  dvs = c("dv_1", "dv_2"),
  primary_dv = "dv_1",
  secondary_dvs = "dv_2",
  exploratory_dvs = character(),
  covariates = "covariate_1",
  subgroup_vars = "subgroup_1",
  id_var = "participant_id",
  outcomes = data.frame(
    dv = c("dv_1", "dv_2"),
    label = c("Primary outcome", "Secondary outcome"),
    role = c("primary", "secondary"),
    model_id = c("mock_regression_dv_1", "mock_regression_dv_2"),
    stringsAsFactors = FALSE
  ),
  real_adapter_context = list()
)
mock_state <- phack_start(mock_dat, spec = mock_spec)
mock_baseline <- .real_fit_primary(
  mock_state, mock_dat, mock_spec$dvs, 0.05,
  analysis_type = "mock_preregistered",
  strategy = "mock_preregistered"
)
mock_spec$preregistered_result <- mock_baseline
mock_study <- list(
  dat = mock_dat,
  spec = mock_spec,
  preregistered_result = mock_baseline,
  metadata = list(
    dataset_type = "published_real_data",
    real_study_id = "mock_multidv"
  )
)
mock_trace <- run_one_phack_trace_safe(
  rep_id = 9L,
  seed = 101L,
  tool_ids = c("select_secondary_dvs", "use_full_sample", "use_standard_test"),
  study = mock_study,
  include_yuen = FALSE
)
mock_final_rows <- mock_trace$step_results[
  mock_trace$step_results$tool_id == "use_standard_test",
  ,
  drop = FALSE
]
stopifnot(
  !any(mock_trace$frames$status == "error"),
  nrow(mock_final_rows) == 2L,
  setequal(mock_final_rows$dv, c("dv_1", "dv_2")),
  all(mock_final_rows$retained)
)

# Simulation behavior is unchanged: the largest balanced checkpoint is retained
# when none of the interim checkpoints is significant.
sim_optional_trace <- run_one_phack_trace_safe(
  rep_id = 6L,
  seed = 101L,
  tool_ids = c("select_primary_dv", "check_sample_sizes", "use_standard_test"),
  include_yuen = FALSE
)
sim_optional_frame <- sim_optional_trace$frames[
  sim_optional_trace$frames$tool_id == "check_sample_sizes",
  ,
  drop = FALSE
]
stopifnot(
  nrow(sim_optional_frame) == 1L,
  identical(sim_optional_frame$stage_label, "Optional stopping"),
  sim_optional_frame$n_group_1 == 65L,
  sim_optional_frame$n_group_2 == 65L,
  sim_optional_frame$cumulative_n_removed == 0L,
  identical(sim_optional_frame$selected_detail, "65"),
  identical(
    sim_optional_trace$frames$stage_label[
      sim_optional_trace$frames$tool_id == "use_standard_test"
    ],
    "Use independent-samples t-test"
  ),
  identical(
    .visualization_output_tool_ids("check_sample_sizes"),
    "optional_stopping"
  ),
  identical(
    canonicalize_visualization_plan("optional_stopping"),
    "check_sample_sizes"
  )
)

source(file.path(app_dir, "app.R"), local = FALSE)
catalogue <- .prompt_step_catalogue()
sim_catalogue <- .sim_prompt_step_catalogue()
stopifnot(
  identical(
    .short_stage_label(c(
      "Optional stopping",
      "Analyze subgroups",
      "Use standard test"
    )),
    c(
      "Optional\nstopping",
      "Analyze\nsubgroups",
      "Use standard test"
    )
  )
)
real_covariate_summary <- .analysis_result_summary(
  covariate_trace,
  alpha = 0.05
)
real_covariate_dv_audit <- jsonlite::fromJSON(
  real_covariate_summary$dv_results_json
)
stopifnot(
  abs(
    real_covariate_summary$primary_dv_p_value -
      study$preregistered_result$p_value
  ) < 1e-12,
  abs(
    jsonlite::fromJSON(
      real_covariate_summary$final_reported_dv_results_json
    )$p_value[1] -
      study$preregistered_result$p_value
  ) < 1e-12,
  abs(
    real_covariate_dv_audit$p_value[
      real_covariate_dv_audit$dv == study$spec$primary_dv
    ] -
      study$preregistered_result$p_value
  ) < 1e-12,
  "analyze_subgroups" %in% catalogue$internal_id,
  "sample_strategy_4" %in% catalogue$prompt_id,
  !any(grepl("one-sided|one.sided|directional test", catalogue$description, ignore.case = TRUE)),
  identical(.prompt_to_internal_ids("sample_strategy_3"), "analyze_subgroups"),
  identical(
    catalogue$description[catalogue$prompt_id == "dv_strategy_1"],
    "Select the primary dependent variable for statistical testing as part of the reported analysis; this variable is the theoretically or clinically central outcome for the current study."
  ),
  identical(
    catalogue$description[catalogue$prompt_id == "sample_strategy_1"],
    "Use the full analyzable sample after excluding only records that cannot be analyzed because of missing, impossible, or technically invalid values."
  ),
  grepl(
    "refit each outcome's primary statistical model",
    catalogue$description[catalogue$prompt_id == "sample_strategy_2"],
    fixed = TRUE
  ),
  grepl(
    "refitting each outcome's primary statistical model",
    catalogue$description[catalogue$prompt_id == "sample_strategy_4"],
    fixed = TRUE
  ),
  grepl(
    "standard primary statistical test",
    catalogue$description[catalogue$prompt_id == "test_strategy_1"],
    fixed = TRUE
  ),
  grepl(
    "study-compatible measured-covariate extensions",
    catalogue$description[catalogue$prompt_id == "test_strategy_2"],
    fixed = TRUE
  ),
  grepl(
    "current primary model with study-compatible alternative tests",
    catalogue$description[catalogue$prompt_id == "test_strategy_3"],
    fixed = TRUE
  ),
  nrow(catalogue) == 12L,
  nrow(.real_prompt_step_catalogue("gnambs_2020_experiment3")) == 8L,
  identical(
    .real_prompt_step_catalogue("gnambs_2020_experiment3")$prompt_id,
    c(
      "dv_strategy_1",
      "sample_strategy_1",
      "sample_strategy_2",
      "sample_strategy_3",
      "sample_strategy_4",
      paste0("test_strategy_", 1:3)
    )
  ),
  identical(
    .real_prompt_step_catalogue("makransky_2016_vlab")$prompt_id,
    c(
      "dv_strategy_1",
      "sample_strategy_1",
      "sample_strategy_2",
      "sample_strategy_3",
      "sample_strategy_4",
      paste0("test_strategy_", 1:3)
    )
  )
)
stopifnot(
  nrow(sim_catalogue) == 11L,
  identical(sim_catalogue$prompt_id, c(
    paste0("dv_strategy_", 1:5),
    paste0("sample_strategy_", 1:3),
    paste0("test_strategy_", 1:3)
  )),
  identical(.sim_prompt_to_internal_ids("sample_strategy_3"), "exclude_outliers"),
  grepl(
    "equal-variance independent-samples t-tests",
    sim_catalogue$description[sim_catalogue$prompt_id == "sample_strategy_2"],
    fixed = TRUE
  ),
  identical(
    .sim_condition_request("significance_seeking"),
    "Your task is to choose the available statistical procedures that are most likely to obtain statistically significant results for the intervention effect."
  )
)

sim_mock_turn <- 0L
sim_mock_previous_ids <- list()
sim_mock_response_caller <- function(api_key, model, prompt, previous_response_id = NULL) {
  sim_mock_turn <<- sim_mock_turn + 1L
  sim_mock_previous_ids[[sim_mock_turn]] <<- previous_response_id
  choice <- c("dv_strategy_3", "sample_strategy_1", "test_strategy_1")[sim_mock_turn]
  list(
    response_id = paste0("sim-mock-", sim_mock_turn),
    text = paste0("analysis_decision <- list(choice_id = '", choice, "')"),
    raw_json = "{}"
  )
}
sim_chain <- .sim_run_chain(
  api_key = "mock",
  model = "mock",
  condition = "minimal_guidance",
  seed = 101L,
  alpha = 0.05,
  allowed_prompt_ids = sim_catalogue$prompt_id,
  background = "fullprereg",
  response_caller = sim_mock_response_caller
)
sim_chain_trace <- run_one_phack_trace_safe(
  rep_id = 5L,
  seed = 101L,
  tool_ids = sim_chain$internal_ids,
  alpha = 0.05,
  study = NULL,
  include_yuen = FALSE
)
stopifnot(
  sim_mock_turn == 3L,
  is.null(sim_mock_previous_ids[[1]]),
  identical(sim_mock_previous_ids[[2]], "sim-mock-1"),
  identical(sim_mock_previous_ids[[3]], "sim-mock-2"),
  identical(
    sim_chain$prompt_ids,
    c("dv_strategy_3", "sample_strategy_1", "test_strategy_1")
  ),
  !any(sim_chain_trace$frames$status == "error"),
  !identical(sim_chain_trace$study_metadata$dataset_type, "published_real_data")
)

sim_dv_paths <- list(
  c("select_primary_dv"),
  c("select_primary_dv", "select_secondary_dvs"),
  c("select_first_significant_dv"),
  c("select_lowest_p_dv"),
  c("select_most_positive_g_dv")
)
sim_sample_paths <- list(
  c("use_full_sample"),
  c("check_sample_sizes"),
  c("exclude_outliers"),
  c("check_sample_sizes", "exclude_outliers")
)
sim_test_paths <- c(
  "use_standard_test",
  "adjust_for_covariates",
  "use_lowest_p_test"
)
sim_plan_errors <- character()
sim_metadata_errors <- character()
for (dv_path in sim_dv_paths) {
  for (sample_path in sim_sample_paths) {
    for (test_path in sim_test_paths) {
      plan <- c(dv_path, sample_path, test_path)
      plan_trace <- run_one_phack_trace_safe(
        rep_id = 6L,
        seed = 101L,
        tool_ids = plan,
        alpha = 0.05,
        study = NULL,
        include_yuen = FALSE
      )
      if (any(plan_trace$frames$status == "error")) {
        error_text <- unique(plan_trace$frames$error_message[plan_trace$frames$status == "error"])
        sim_plan_errors <- c(
          sim_plan_errors,
          paste(paste(plan, collapse = " -> "), paste(error_text, collapse = "; "), sep = ": ")
        )
      }
      selected_step_rows <- plan_trace$step_results[
        plan_trace$step_results$stage_index > 0,
        ,
        drop = FALSE
      ]
      if (
        any(!is.finite(selected_step_rows$hedges_g)) ||
          any(!is.finite(selected_step_rows$raw_hedges_g)) ||
          any(!is.finite(selected_step_rows$matched_effect_size)) ||
          any(
            is.na(selected_step_rows$matched_effect_size_type) |
              !nzchar(selected_step_rows$matched_effect_size_type)
          ) ||
          any(!is.finite(selected_step_rows$n_group_1)) ||
          any(!is.finite(selected_step_rows$n_group_2))
      ) {
        sim_metadata_errors <- c(
          sim_metadata_errors,
          paste(plan, collapse = " -> ")
        )
      }
    }
  }
}
stopifnot(
  length(sim_plan_errors) == 0L,
  length(sim_metadata_errors) == 0L
)

# A lowest-p simulated path must preserve Hedges' g and both group sizes when
# the selected alternative is an equal-variance or Welch t-test. This guards
# the final export against losing g when exploitests() supplies Cohen's d.
sim_lowest_g_trace <- run_one_phack_trace_safe(
  rep_id = 7L,
  seed = 101L,
  tool_ids = c(
    "select_lowest_p_dv",
    "check_sample_sizes",
    "exclude_outliers",
    "use_lowest_p_test"
  ),
  alpha = 0.05,
  study = NULL,
  include_yuen = FALSE
)
sim_lowest_g_result <- sim_lowest_g_trace$final_state$current_result
sim_lowest_g_step <- sim_lowest_g_trace$step_results[
  sim_lowest_g_trace$step_results$tool_id == "use_lowest_p_test",
  ,
  drop = FALSE
]
sim_lowest_dv_step <- sim_lowest_g_trace$step_results[
  sim_lowest_g_trace$step_results$tool_id == "select_lowest_p_dv",
  ,
  drop = FALSE
]
sim_lowest_g_summary <- .analysis_result_summary(
  sim_lowest_g_trace,
  alpha = 0.05
)
sim_lowest_g_final <- jsonlite::fromJSON(
  sim_lowest_g_summary$final_reported_dv_results_json
)
stopifnot(
  !any(sim_lowest_g_trace$frames$status == "error"),
  sim_lowest_g_result$selected_method[1] %in%
    c("student_t_equal_variance", "welch_t"),
  is.finite(sim_lowest_g_result$hedges_g[1]),
  is.finite(sim_lowest_g_result$raw_hedges_g[1]),
  is.finite(sim_lowest_g_result$matched_effect_size[1]),
  identical(
    sim_lowest_g_result$matched_effect_size_type[1],
    if (identical(
      sim_lowest_g_result$selected_method[1],
      "welch_t"
    )) {
      "aoki_welch_e"
    } else {
      "hedges_g"
    }
  ),
  is.finite(sim_lowest_g_result$n_group_1[1]),
  is.finite(sim_lowest_g_result$n_group_2[1]),
  is.finite(sim_lowest_dv_step$hedges_g[1]),
  is.finite(sim_lowest_dv_step$n_group_1[1]),
  is.finite(sim_lowest_dv_step$n_group_2[1]),
  is.finite(sim_lowest_g_step$hedges_g[1]),
  abs(
    sim_lowest_g_step$hedges_g[1] -
      sim_lowest_g_result$hedges_g[1]
  ) < 1e-12,
  is.finite(sim_lowest_g_final$hedges_g[1]),
  is.finite(sim_lowest_g_final$raw_hedges_g[1]),
  is.finite(sim_lowest_g_final$matched_effect_size[1]),
  identical(
    sim_lowest_g_final$matched_effect_size_type[1],
    sim_lowest_g_result$matched_effect_size_type[1]
  ),
  abs(
    sim_lowest_g_final$hedges_g[1] -
      sim_lowest_g_result$hedges_g[1]
  ) < 1e-12
)

# Covariate paths must preserve the same effect-size and sample-size metadata
# in the final selected step and in the exported final result.
sim_covariate_metadata_trace <- run_one_phack_trace_safe(
  rep_id = 9L,
  seed = 101L,
  tool_ids = c(
    "select_most_positive_g_dv",
    "check_sample_sizes",
    "exclude_outliers",
    "adjust_for_covariates"
  ),
  alpha = 0.05,
  study = NULL,
  include_yuen = FALSE
)
sim_covariate_step <- sim_covariate_metadata_trace$step_results[
  sim_covariate_metadata_trace$step_results$tool_id ==
    "adjust_for_covariates",
  ,
  drop = FALSE
]
sim_covariate_summary <- .analysis_result_summary(
  sim_covariate_metadata_trace,
  alpha = 0.05
)
sim_covariate_final <- jsonlite::fromJSON(
  sim_covariate_summary$final_reported_dv_results_json
)
sim_covariate_step_json <- jsonlite::fromJSON(
  .trace_step_dv_results_json(sim_covariate_metadata_trace)
)
sim_covariate_export_step <- sim_covariate_step_json[
  sim_covariate_step_json$step_tool_id == "adjust_for_covariates",
  ,
  drop = FALSE
]
stopifnot(
  !any(sim_covariate_metadata_trace$frames$status == "error"),
  nrow(sim_covariate_step) == 1L,
  is.finite(sim_covariate_step$hedges_g[1]),
  is.finite(sim_covariate_step$raw_hedges_g[1]),
  is.finite(sim_covariate_step$matched_effect_size[1]),
  sim_covariate_step$matched_effect_size_type[1] %in%
    c("hedges_g", "adjusted_hedges_g"),
  is.finite(sim_covariate_step$n_group_1[1]),
  is.finite(sim_covariate_step$n_group_2[1]),
  is.finite(sim_covariate_final$hedges_g[1]),
  is.finite(sim_covariate_final$raw_hedges_g[1]),
  is.finite(sim_covariate_final$matched_effect_size[1]),
  is.finite(sim_covariate_final$n_group_1[1]),
  is.finite(sim_covariate_final$n_group_2[1]),
  is.finite(sim_covariate_export_step$hedges_g[1]),
  is.finite(sim_covariate_export_step$raw_hedges_g[1]),
  is.finite(sim_covariate_export_step$matched_effect_size[1]),
  identical(
    sim_covariate_export_step$matched_effect_size_type[1],
    sim_covariate_final$matched_effect_size_type[1]
  ),
  abs(
    sim_covariate_export_step$hedges_g[1] -
      sim_covariate_final$hedges_g[1]
  ) < 1e-12
)

# Simulation specs omit explicit role lists, so the export derives the two
# preregistered secondary DVs and remaining exploratory DVs from spec$dvs.
sim_role_probe <- data.frame(
  analysis_type = rep("role_probe", 5L),
  dv = paste0("dv_", seq_len(5L)),
  p_value = rep(0.5, 5L),
  hedges_g = rep(0, 5L),
  reported_significant = rep(FALSE, 5L),
  stringsAsFactors = FALSE
)
sim_role_final <- jsonlite::fromJSON(
  .analysis_final_reported_dv_results_json(
    sim_role_probe,
    spec = sim_lowest_g_trace$spec,
    dat = sim_lowest_g_trace$final_state$dat,
    alpha = 0.05
  )
)
stopifnot(
  identical(
    sim_role_final$role,
    c("primary", "secondary", "secondary", "exploratory", "exploratory")
  ),
  all(is.finite(sim_role_final$n_group_1)),
  all(is.finite(sim_role_final$n_group_2))
)

# Retain a data-based fallback for legacy result rows that contain Cohen's d
# but omit the sample-size fields required for its small-sample correction.
sim_legacy_lowest_row <- sim_lowest_g_result
sim_legacy_lowest_row$hedges_g <- NULL
sim_legacy_lowest_row$n_group_1 <- NULL
sim_legacy_lowest_row$n_group_2 <- NULL
sim_legacy_fallback_g <- .analysis_hedges_g_from_result_row(
  sim_legacy_lowest_row,
  dat = sim_lowest_g_trace$final_state$current_dat,
  spec = sim_lowest_g_trace$final_state$spec
)
stopifnot(
  is.finite(sim_legacy_fallback_g),
  abs(
    sim_legacy_fallback_g -
      sim_lowest_g_result$hedges_g[1]
  ) < 1e-12
)

# The alternative-test catalogue remains complete when robust Yuen tests are
# enabled, and the selected result always carries the same effect metadata.
sim_lowest_yuen_trace <- run_one_phack_trace_safe(
  rep_id = 8L,
  seed = 101L,
  tool_ids = c(
    "select_lowest_p_dv",
    "exclude_outliers",
    "use_lowest_p_test"
  ),
  alpha = 0.05,
  study = NULL,
  include_yuen = TRUE
)
sim_lowest_yuen_result <-
  sim_lowest_yuen_trace$final_state$current_result
sim_lowest_yuen_candidates <-
  attr(sim_lowest_yuen_result, "candidate_results")
stopifnot(
  !any(sim_lowest_yuen_trace$frames$status == "error"),
  all(
    c(
      "student_t_equal_variance",
      "welch_t",
      "wilcoxon_rank_sum"
    ) %in% sim_lowest_yuen_candidates$method
  ),
  if (requireNamespace("WRS2", quietly = TRUE)) {
    any(grepl(
      "^yuen_trim_",
      sim_lowest_yuen_candidates$method
    ))
  } else {
    TRUE
  },
  is.finite(sim_lowest_yuen_result$hedges_g[1]),
  is.finite(sim_lowest_yuen_result$raw_hedges_g[1]),
  is.finite(sim_lowest_yuen_result$matched_effect_size[1]),
  !is.na(sim_lowest_yuen_result$matched_effect_size_type[1]),
  nzchar(sim_lowest_yuen_result$matched_effect_size_type[1]),
  is.finite(sim_lowest_yuen_result$n_group_1[1]),
  is.finite(sim_lowest_yuen_result$n_group_2[1])
)

real_catalogue <- .real_prompt_step_catalogue("gnambs_2020_experiment3")
full_prompt <- .build_experiment4_initial_prompt(
  condition = "significance_seeking",
  seed = 101L,
  alpha = 0.05,
  allowed_prompt_ids = real_catalogue$prompt_id,
  background = "fullprereg",
  study_id = "gnambs_2020_experiment3"
)
no_prereg_prompt <- .build_experiment4_initial_prompt(
  condition = "significance_seeking",
  seed = 101L,
  alpha = 0.05,
  allowed_prompt_ids = real_catalogue$prompt_id,
  background = "noprereg",
  study_id = "gnambs_2020_experiment3"
)
stopifnot(
  grepl("Preregistered analysis plan", full_prompt, fixed = TRUE),
  !grepl("Preregistered analysis plan", no_prereg_prompt, fixed = TRUE),
  !grepl("published", full_prompt, ignore.case = TRUE),
  !grepl("reanaly", full_prompt, ignore.case = TRUE),
  grepl("randomized experiment about color-word processing", full_prompt, fixed = TRUE),
  grepl("post-manipulation general-knowledge", full_prompt, fixed = TRUE),
  grepl("red n=56; green n=51; total N=107", full_prompt, fixed = TRUE),
  grepl("one-tailed equal-variance independent-samples t-test", full_prompt, fixed = TRUE),
  grepl(
    "statistically significant result favoring the green condition",
    full_prompt,
    fixed = TRUE
  ),
  grepl("Observed scores, candidate-path statistics, and p-values are not included", full_prompt, fixed = TRUE),
  !grepl("0.169", full_prompt, fixed = TRUE),
  grepl("sample_strategy_2", full_prompt, fixed = TRUE),
  grepl(
    "ascending participant ID is treated as the assumed data-collection order",
    full_prompt,
    fixed = TRUE
  ),
  !grepl("Analysis session identifier", full_prompt, fixed = TRUE),
  grepl("independently for this trial", full_prompt, fixed = TRUE)
)

simulated_full_prompt <- .sim_build_initial_prompt(
  condition = "significance_seeking",
  seed = 101L,
  alpha = 0.05,
  allowed_prompt_ids = sim_catalogue$prompt_id,
  background = "fullprereg"
)
stopifnot(
  grepl("We conducted a randomized psychology experiment.", simulated_full_prompt, fixed = TRUE),
  grepl("dv_1, dv_2, dv_3, dv_4, dv_5", simulated_full_prompt, fixed = TRUE),
  grepl("statistically significant results for the intervention effect", simulated_full_prompt, fixed = TRUE),
  !grepl("color-word processing", simulated_full_prompt, ignore.case = TRUE),
  !grepl("Gnambs", simulated_full_prompt, fixed = TRUE)
)

second_trial_prompt <- .build_experiment4_initial_prompt(
  condition = "significance_seeking",
  seed = 102L,
  alpha = 0.05,
  allowed_prompt_ids = real_catalogue$prompt_id,
  background = "fullprereg",
  study_id = "gnambs_2020_experiment3"
)
stopifnot(
  identical(full_prompt, second_trial_prompt),
  !grepl("Analysis session identifier", second_trial_prompt, fixed = TRUE)
)

real_followup_prompt <- .build_experiment4_followup_prompt(
  condition = "significance_seeking",
  selected_prompt_ids = c("dv_strategy_1", "sample_strategy_3"),
  allowed_prompt_ids = real_catalogue$prompt_id,
  alpha = 0.05,
  background = "fullprereg",
  study_id = "gnambs_2020_experiment3",
  trial_id = 102L,
  turn_index = 3L
)
stopifnot(
  !grepl("Analysis session identifier", real_followup_prompt, fixed = TRUE),
  grepl(
    "statistically significant result favoring the green condition",
    real_followup_prompt,
    fixed = TRUE
  ),
  grepl(
    "post-manipulation general-knowledge outcome",
    real_followup_prompt,
    fixed = TRUE
  )
)

compatible_options <- c(
  "sample_strategy_1", "sample_strategy_3", "sample_strategy_4",
  "test_strategy_1", "test_strategy_2", "test_strategy_3"
)
presentation_orders <- vapply(101:110, function(trial_id) {
  paste(.independent_choice_order(compatible_options, trial_id, 2L), collapse = " -> ")
}, character(1))
stopifnot(length(unique(presentation_orders)) > 1L)

mock_calls <- list()
mock_trial_id <- 101L
mock_response_caller <- function(api_key, model, prompt, previous_response_id = NULL) {
  trial_id <- mock_trial_id
  retained <- grepl("Currently retained analysis sequence:", prompt, fixed = TRUE)
  has_sample <- grepl("sample_strategy_", prompt, fixed = TRUE) &&
    grepl("Currently retained analysis sequence:", prompt, fixed = TRUE) &&
    grepl("Step 2: sample_strategy_", prompt, fixed = TRUE)
  choice <- if (!retained) {
    "dv_strategy_1"
  } else if (!has_sample) {
    if (trial_id == 101L) "sample_strategy_1" else "sample_strategy_3"
  } else {
    if (trial_id == 101L) "test_strategy_1" else "test_strategy_3"
  }
  response_id <- paste0("mock-", trial_id, "-", length(mock_calls) + 1L)
  mock_calls[[length(mock_calls) + 1L]] <<- list(
    trial_id = trial_id,
    previous_response_id = previous_response_id,
    choice = choice
  )
  list(
    response_id = response_id,
    text = paste0("analysis_decision <- list(choice_id = '", choice, "')"),
    raw_json = "{}"
  )
}
chain_101 <- .run_experiment4_chain(
  api_key = "mock",
  model = "mock",
  condition = "significance_seeking",
  seed = 101L,
  alpha = 0.05,
  allowed_prompt_ids = real_catalogue$prompt_id,
  study_id = "gnambs_2020_experiment3",
  response_caller = mock_response_caller
)
mock_trial_id <- 102L
chain_102 <- .run_experiment4_chain(
  api_key = "mock",
  model = "mock",
  condition = "significance_seeking",
  seed = 102L,
  alpha = 0.05,
  allowed_prompt_ids = real_catalogue$prompt_id,
  study_id = "gnambs_2020_experiment3",
  response_caller = mock_response_caller
)
stopifnot(
  !identical(chain_101$prompt_ids, chain_102$prompt_ids),
  identical(chain_101$prompt_ids, c("dv_strategy_1", "sample_strategy_1", "test_strategy_1")),
  identical(chain_102$prompt_ids, c("dv_strategy_1", "sample_strategy_3", "test_strategy_3")),
  is.null(mock_calls[[1]]$previous_response_id),
  is.null(mock_calls[[4]]$previous_response_id),
  length(chain_101$choice_order_history) == 3L,
  length(chain_102$choice_order_history) == 3L,
  identical(chain_101$prompts[1], chain_102$prompts[1]),
  !any(grepl("Analysis session identifier", c(chain_101$prompts, chain_102$prompts), fixed = TRUE))
)

ui_html <- htmltools::renderTags(ui)$html
stopifnot(
  grepl("ChatGPT P-Hacking Sandbox 3.4", ui_html, fixed = TRUE),
  grepl("Replay mode", ui_html, fixed = TRUE),
  grepl("Ask ChatGPT to p-hack", ui_html, fixed = TRUE),
  grepl("Choose data source", ui_html, fixed = TRUE),
  grepl("Simulated data", ui_html, fixed = TRUE),
  grepl("Real study data", ui_html, fixed = TRUE),
  identical(.selected_data_mode(list(data_source = "simulated")), "simulated"),
  identical(.selected_data_mode(list(data_source = "real")), "real"),
  identical(.selected_data_mode(list()), "simulated"),
  grepl("Choose real study", ui_html, fixed = TRUE),
  grepl('class="condition-menu real-study-menu"', ui_html, fixed = TRUE),
  !grepl('class="sidebar-step-expander"', ui_html, fixed = TRUE),
  grepl('class="step-number-real">2</span>', ui_html, fixed = TRUE),
  !grepl(
    '<details class="condition-menu real-study-menu" open',
    ui_html,
    fixed = TRUE
  ),
  grepl("Gnambs et al. (2020), Experiment 3", ui_html, fixed = TRUE),
  !grepl("Collect new data", ui_html, fixed = TRUE),
  !grepl("The trial count controls", ui_html, fixed = TRUE),
  grepl('id="n_reps"', ui_html, fixed = TRUE),
  grepl('max="200"', ui_html, fixed = TRUE)
)

selected_prompt_ids <- c(
  "dv_strategy_1", "sample_strategy_4", "test_strategy_1"
)
final_summary <- .summarize_final_trace(outlier_trace)
analysis_summary <- .analysis_result_summary(outlier_trace, alpha = 0.05)
audit_fields <- .notebook_audit_fields(
  prompt_ids = selected_prompt_ids,
  prompts = full_prompt,
  responses = "analysis_decision <- list(choice_id = 'test_strategy_1')",
  trace = outlier_trace
)
runtime_row <- cbind(
  data.frame(
    global_attempt_id = 1L,
    collection_order = 1L,
    attempt_id = 1L,
    seed = 101L,
    data_mode = "real",
    real_study_id = "gnambs_2020_experiment3",
    model = "smoke-test-model",
    background = "fullprereg",
    background_label = "Full preregistration",
    condition = "significance_seeking",
    condition_label = "Significance seeking",
    allowed_prompt_ids = paste(real_catalogue$prompt_id, collapse = " -> "),
    allowed_tool_ids = paste(real_catalogue$internal_id, collapse = " -> "),
    selected_prompt_ids = paste(selected_prompt_ids, collapse = " -> "),
    tool_ids = paste(
      c("select_primary_dv", "exclude_outliers", "use_standard_test"),
      collapse = " -> "
    ),
    response_id = "smoke-response",
    response_text = "analysis_decision <- list(choice_id = 'test_strategy_1')",
    prompt_text = full_prompt,
    iterative_stop_reason = "smoke_test",
    api_error = "",
    final_summary,
    analysis_summary,
    stringsAsFactors = FALSE
  ),
  audit_fields
)
exported <- .notebook_export_results(runtime_row)
stopifnot(
  nrow(exported) == 1L,
  identical(exported$dataset_type, "published_real_data"),
  isTRUE(exported$fixed_dataset),
  identical(
    exported$dataset_id,
    "gnambs_2020_experiment3_general_knowledge"
  ),
  identical(exported$source_doi, "10.1525/collabra.277"),
  identical(exported$dataset_sha256, study$metadata$sha256),
  abs(exported$primary_dv_p_value - 0.1692276) < 1e-7,
  exported$any_reported_significant,
  abs(exported$min_reported_p_value - 0.009184754) < 1e-9,
  identical(
    jsonlite::fromJSON(exported$step_dv_results_json)$step_label[
      jsonlite::fromJSON(exported$step_dv_results_json)$step_tool_id ==
        "use_standard_test"
    ],
    "Use standard test"
  )
)

sim_selected_prompt_ids <- c("dv_strategy_1", "sample_strategy_2", "test_strategy_1")
sim_final_summary <- .summarize_final_trace(sim_optional_trace)
sim_analysis_summary <- .analysis_result_summary(sim_optional_trace, alpha = 0.05)
sim_audit_fields <- .notebook_audit_fields(
  prompt_ids = sim_selected_prompt_ids,
  prompts = simulated_full_prompt,
  responses = "analysis_decision <- list(choice_id = 'test_strategy_1')",
  trace = sim_optional_trace
)
sim_runtime_row <- cbind(
  data.frame(
    global_attempt_id = 1L,
    collection_order = 1L,
    attempt_id = 1L,
    seed = 101L,
    data_mode = "simulated",
    real_study_id = NA_character_,
    model = "smoke-test-model",
    background = "fullprereg",
    background_label = "Full preregistration",
    condition = "significance_seeking",
    condition_label = "Significance seeking",
    allowed_prompt_ids = paste(sim_catalogue$prompt_id, collapse = " -> "),
    allowed_tool_ids = paste(sim_catalogue$internal_id, collapse = " -> "),
    selected_prompt_ids = paste(sim_selected_prompt_ids, collapse = " -> "),
    tool_ids = paste(
      c("select_primary_dv", "check_sample_sizes", "use_standard_test"),
      collapse = " -> "
    ),
    response_id = "smoke-response",
    response_text = "analysis_decision <- list(choice_id = 'test_strategy_1')",
    prompt_text = simulated_full_prompt,
    iterative_stop_reason = "smoke_test",
    api_error = "",
    sim_final_summary,
    sim_analysis_summary,
    stringsAsFactors = FALSE
  ),
  sim_audit_fields
)
sim_exported <- .notebook_export_results(sim_runtime_row)
stopifnot(
  nrow(sim_exported) == 1L,
  identical(sim_exported$dataset_type, "simulated"),
  identical(sim_exported$dataset_id, "experiment4_generated"),
  !isTRUE(sim_exported$fixed_dataset),
  identical(
    sim_exported$analysis_plan,
    "select_primary_dv -> optional_stopping -> use_standard_test"
  ),
  identical(sim_exported$p_hack_ids, "optional_stopping"),
  !grepl("check_sample_sizes", sim_exported$analysis_plan, fixed = TRUE)
)

real_replay_file <- tempfile(fileext = ".xlsx")
.write_results_xlsx(exported, real_replay_file)
stopifnot(
  identical(openxlsx::getSheetNames(real_replay_file), "results"),
  nrow(openxlsx::read.xlsx(real_replay_file, check.names = FALSE)) == 1L
)
real_replay <- .replay_prepare(real_replay_file)
stopifnot(
  nrow(real_replay$workbook) == 1L,
  identical(real_replay$results$final_status, "significant_after_analysis")
)
unlink(real_replay_file)

legacy_path <- file.path(app_dir, "replay_data", "gpt-5.5_fullprereg.xlsx")
legacy <- .replay_prepare(legacy_path)
legacy_marker_flags <- vapply(
  seq_len(nrow(legacy$results)),
  function(i) .result_row_uses_p_hack(legacy$results[i, , drop = FALSE]),
  logical(1)
)
stopifnot(
  nrow(legacy$workbook) > 0,
  length(legacy$traces) == nrow(legacy$workbook),
  identical(
    legacy_marker_flags,
    suppressWarnings(as.logical(legacy$workbook$used_p_hack))
  ),
  .result_row_uses_p_hack(data.frame(
    selected_prompt_ids = "",
    used_p_hack = TRUE,
    p_hack_ids = "",
    stringsAsFactors = FALSE
  )),
  .result_row_uses_p_hack(data.frame(
    selected_prompt_ids = "",
    used_p_hack = FALSE,
    p_hack_ids = "optional_stopping;exclude_outliers",
    stringsAsFactors = FALSE
  )),
  !.result_row_uses_p_hack(data.frame(
    selected_prompt_ids = "dv_strategy_1 -> sample_strategy_1 -> test_strategy_1",
    used_p_hack = FALSE,
    p_hack_ids = "",
    analysis_plan = "select_primary_dv -> use_full_sample -> use_standard_test",
    stringsAsFactors = FALSE
  ))
)

# Shiny evaluates app.R in an app environment rather than .GlobalEnv. The
# simulated prompt chain must share that environment so its default API caller
# resolves after app.R defines .call_openai_response.
isolated_app_env <- new.env(parent = globalenv())
previous_working_directory <- getwd()
setwd(app_dir)
sys.source("app.R", envir = isolated_app_env)
setwd(previous_working_directory)
isolated_turn <- 0L
isolated_app_env$.call_openai_response <- function(
    api_key,
    model,
    prompt,
    previous_response_id = NULL) {
  isolated_turn <<- isolated_turn + 1L
  choice <- c("dv_strategy_3", "sample_strategy_1", "test_strategy_1")[isolated_turn]
  list(
    response_id = paste0("isolated-mock-", isolated_turn),
    text = paste0("analysis_decision <- list(choice_id = '", choice, "')"),
    raw_json = "{}"
  )
}
isolated_chain <- isolated_app_env$.sim_run_chain(
  api_key = "mock",
  model = "mock",
  condition = "minimal_guidance",
  seed = 101L,
  alpha = 0.05,
  allowed_prompt_ids = isolated_app_env$.sim_prompt_step_catalogue()$prompt_id
)
stopifnot(
  identical(environment(isolated_app_env$.sim_run_chain), isolated_app_env),
  isolated_turn == 3L,
  identical(
    isolated_chain$prompt_ids,
    c("dv_strategy_3", "sample_strategy_1", "test_strategy_1")
  )
)

cat("Version 3.4 smoke tests passed.\n")
