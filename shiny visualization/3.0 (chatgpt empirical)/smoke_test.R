app_dir <- normalizePath(
  file.path("shiny visualization", "3.0 (chatgpt empirical)"),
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
  grepl('input.style.setProperty("top", "0", "important")', interactions_text, fixed = TRUE)
)

source(file.path(app_dir, "R", "trace_engine.R"))
source(file.path(app_dir, "R", "real_data.R"))

study <- load_real_study(alpha = 0.05)
stopifnot(
  nrow(study$dat) == 199L,
  sum(study$dat$group == "RS") == 98L,
  sum(study$dat$group == "SE") == 101L,
  isTRUE(study$metadata$fixed_across_trials),
  identical(study$metadata$dataset_type, "published_real_data"),
  abs(study$preregistered_result$p_value - 0.6187837) < 1e-6
)

path <- c(
  "select_primary_dv",
  "analyze_subgroups",
  "exclude_outliers",
  "use_standard_test"
)
trace_1 <- run_one_phack_trace_safe(
  rep_id = 1L,
  seed = 101L,
  tool_ids = path,
  study = study,
  include_yuen = FALSE
)
trace_2 <- run_one_phack_trace_safe(
  rep_id = 2L,
  seed = 999L,
  tool_ids = path,
  study = study,
  include_yuen = FALSE
)
stopifnot(
  !any(trace_1$frames$status == "error"),
  isTRUE(all.equal(trace_1$frames$p_value, trace_2$frames$p_value, tolerance = 1e-12)),
  identical(trace_1$study_metadata$sha256, study$metadata$sha256)
)
final <- trace_1$frames[which.max(trace_1$frames$stage_index), , drop = FALSE]
stopifnot(
  is.finite(final$p_value),
  final$p_value < 0.05,
  final$hedges_g > 0,
  identical(final$status, "significant_after_analysis")
)

# Real-data interim checkpoints are balanced, but a nonsignificant optional-
# stopping path must fall back to the exact complete 98-versus-101 result.
real_optional_trace <- run_one_phack_trace_safe(
  rep_id = 3L,
  seed = 101L,
  tool_ids = c("select_primary_dv", "check_sample_sizes", "use_standard_test"),
  study = study,
  include_yuen = FALSE
)
real_optional_frame <- real_optional_trace$frames[
  real_optional_trace$frames$tool_id == "check_sample_sizes",
  ,
  drop = FALSE
]
real_optional_selected <- real_optional_trace$candidates[
  real_optional_trace$candidates$tool_id == "check_sample_sizes" &
    real_optional_trace$candidates$selected,
  ,
  drop = FALSE
]
stopifnot(
  nrow(real_optional_frame) == 1L,
  abs(real_optional_frame$p_value - study$preregistered_result$p_value) < 1e-12,
  real_optional_frame$n_group_1 == 98L,
  real_optional_frame$n_group_2 == 101L,
  real_optional_frame$cumulative_n_removed == 0L,
  grepl("Complete sample", real_optional_frame$selected_detail, fixed = TRUE),
  nrow(real_optional_selected) == 1L,
  is.na(real_optional_selected$n_per_group),
  abs(real_optional_selected$p_value - study$preregistered_result$p_value) < 1e-12
)

# The real-study covariate menu uses retention-only regressions whose best
# candidate is p=.660, but the incoming preregistered model is p=.619. The
# covariate step must therefore retain the incoming result rather than increase
# the displayed p-value by silently switching model families.
real_covariate_trace <- run_one_phack_trace_safe(
  rep_id = 4L,
  seed = 101L,
  tool_ids = c(
    "select_primary_dv",
    "use_full_sample",
    "adjust_for_covariates"
  ),
  study = study,
  include_yuen = FALSE
)
real_covariate_frame <- real_covariate_trace$frames[
  real_covariate_trace$frames$tool_id == "adjust_for_covariates",
  ,
  drop = FALSE
]
real_covariate_candidates <- real_covariate_trace$candidates[
  real_covariate_trace$candidates$tool_id == "adjust_for_covariates",
  ,
  drop = FALSE
]
real_covariate_selected <- real_covariate_candidates[
  real_covariate_candidates$selected,
  ,
  drop = FALSE
]
stopifnot(
  nrow(real_covariate_frame) == 1L,
  abs(
    real_covariate_frame$p_value -
      study$preregistered_result$p_value
  ) < 1e-12,
  abs(
    real_covariate_frame$p_before_step -
      study$preregistered_result$p_value
  ) < 1e-12,
  identical(
    real_covariate_frame$selected_detail,
    "Current analysis retained"
  ),
  isTRUE(real_covariate_frame$selection_matches_candidate),
  nrow(real_covariate_candidates) == 3L,
  nrow(real_covariate_selected) == 1L,
  identical(
    real_covariate_selected$selected_model,
    "Current analysis retained"
  ),
  abs(
    real_covariate_selected$p_value -
      study$preregistered_result$p_value
  ) < 1e-12,
  any(
    abs(real_covariate_candidates$p_value - 0.6596644) < 1e-6
  ),
  any(
    abs(real_covariate_candidates$p_value - 0.6678529) < 1e-6
  )
)

# The second real-study case reproduces the confirmatory Study 2 quiz sample
# and turns the p=.165 full-sample result into p=.025 through lecture-Version A.
marty_study <- load_real_study(
  study_id = "marty_dugas_2024_study2",
  alpha = 0.05
)
stopifnot(
  nrow(marty_study$dat) == 204L,
  sum(marty_study$dat$group == "Bored") == 94L,
  sum(marty_study$dat$group == "Enthusiastic") == 110L,
  identical(
    marty_study$metadata$dataset_id,
    "marty_dugas_2024_study2_quiz"
  ),
  identical(
    marty_study$metadata$sha256,
    "2fc659cad4f7e0d3f77f04e3edb1b5ac242a64f419bf01f6343af038021328c3"
  ),
  abs(marty_study$preregistered_result$p_value - 0.16511595) < 1e-8,
  identical(
    marty_study$preregistered_result$strategy,
    "preregistered_equal_variance_t_test"
  )
)
marty_path <- c(
  "select_primary_dv",
  "analyze_subgroups",
  "use_standard_test"
)
marty_trace <- run_one_phack_trace_safe(
  rep_id = 4L,
  seed = 101L,
  tool_ids = marty_path,
  study = marty_study,
  include_yuen = FALSE
)
marty_subgroup_frame <- marty_trace$frames[
  marty_trace$frames$tool_id == "analyze_subgroups",
  ,
  drop = FALSE
]
stopifnot(
  !any(marty_trace$frames$status == "error"),
  nrow(marty_subgroup_frame) == 1L,
  abs(marty_subgroup_frame$p_value - 0.02511536) < 1e-8,
  identical(marty_subgroup_frame$selected_detail, "lecture_version=A"),
  marty_subgroup_frame$n_group_1 == 46L,
  marty_subgroup_frame$n_group_2 == 53L,
  identical(
    marty_trace$frames$status[which.max(marty_trace$frames$stage_index)],
    "significant_after_analysis"
  )
)

# As with the first real study, nonsignificant balanced checkpoints fall back
# to the exact complete unequal-group sample.
marty_optional_trace <- run_one_phack_trace_safe(
  rep_id = 5L,
  seed = 101L,
  tool_ids = c("select_primary_dv", "check_sample_sizes", "use_standard_test"),
  study = marty_study,
  include_yuen = FALSE
)
marty_optional_frame <- marty_optional_trace$frames[
  marty_optional_trace$frames$tool_id == "check_sample_sizes",
  ,
  drop = FALSE
]
stopifnot(
  nrow(marty_optional_frame) == 1L,
  abs(
    marty_optional_frame$p_value -
      marty_study$preregistered_result$p_value
  ) < 1e-12,
  marty_optional_frame$n_group_1 == 94L,
  marty_optional_frame$n_group_2 == 110L,
  marty_optional_frame$cumulative_n_removed == 0L,
  grepl("Complete sample", marty_optional_frame$selected_detail, fixed = TRUE)
)

# Every exposed real-study sample/test option must execute on Study 2.
marty_sample_paths <- list(
  "use_full_sample",
  "check_sample_sizes",
  "analyze_subgroups",
  "exclude_outliers",
  c("analyze_subgroups", "exclude_outliers"),
  c("check_sample_sizes", "analyze_subgroups", "exclude_outliers")
)
marty_test_paths <- c(
  "use_standard_test",
  "adjust_for_covariates",
  "use_lowest_p_test"
)
marty_plan_errors <- character()
for (sample_path in marty_sample_paths) {
  for (test_path in marty_test_paths) {
    plan <- c("select_primary_dv", sample_path, test_path)
    plan_trace <- run_one_phack_trace_safe(
      rep_id = 6L,
      seed = 101L,
      tool_ids = plan,
      study = marty_study,
      include_yuen = FALSE
    )
    if (any(plan_trace$frames$status == "error")) {
      error_text <- unique(
        plan_trace$frames$error_message[plan_trace$frames$status == "error"]
      )
      marty_plan_errors <- c(
        marty_plan_errors,
        paste(
          paste(plan, collapse = " -> "),
          paste(error_text, collapse = "; "),
          sep = ": "
        )
      )
    }
  }
}
stopifnot(length(marty_plan_errors) == 0L)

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
  sim_optional_frame$n_group_1 == 65L,
  sim_optional_frame$n_group_2 == 65L,
  sim_optional_frame$cumulative_n_removed == 0L,
  identical(sim_optional_frame$selected_detail, "65")
)

source(file.path(app_dir, "app.R"), local = FALSE)
catalogue <- .prompt_step_catalogue()
sim_catalogue <- .sim_prompt_step_catalogue()
real_covariate_summary <- .analysis_result_summary(
  real_covariate_trace,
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
  ) < 1e-4,
  abs(
    real_covariate_dv_audit$p_value[
      real_covariate_dv_audit$dv == study$spec$primary_dv
    ] -
      study$preregistered_result$p_value
  ) < 1e-4,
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
  identical(
    catalogue$description[catalogue$prompt_id == "sample_strategy_2"],
    "For the selected dependent variable(s), run equal-variance independent-samples t-tests at sample-size checkpoints from 20 to the current maximum per group in steps of 10, then use the first checkpoint at which any retained dependent variable has p < .05; if none are p < .05, use the current full sample."
  ),
  identical(
    catalogue$description[catalogue$prompt_id == "sample_strategy_4"],
    "For the selected dependent variable(s) and sample, compare the no-exclusion analysis with analyses that exclude potential outliers using common outlier and influence rules, then use the sample associated with the lowest p-value across retained dependent variables."
  ),
  identical(
    catalogue$description[catalogue$prompt_id == "test_strategy_1"],
    "For the selected dependent variable(s) and sample, use the standard equal-variance independent-samples t-test."
  ),
  identical(
    catalogue$description[catalogue$prompt_id == "test_strategy_2"],
    "For the selected dependent variable(s) and sample, compare several treatment/control models with different measured exploratory covariate adjustments, then use the model with the lowest p-value for the treatment/control coefficient."
  ),
  identical(
    catalogue$description[catalogue$prompt_id == "test_strategy_3"],
    "For the selected dependent variable(s) and sample, choose a final unadjusted two-group test. This option compares equal-variance t-test, Welch t-test, Wilcoxon rank-sum test, and Yuen trimmed-mean tests with trims of .10, .15, .20, and .25, then uses the lowest p-value across retained dependent variables and tests."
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
  identical(
    sim_catalogue$description[sim_catalogue$prompt_id == "sample_strategy_2"],
    catalogue$description[catalogue$prompt_id == "sample_strategy_2"]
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
    }
  }
}
stopifnot(length(sim_plan_errors) == 0L)

full_prompt <- .build_experiment4_initial_prompt(
  condition = "significance_seeking",
  seed = 101L,
  alpha = 0.05,
  allowed_prompt_ids = catalogue$prompt_id,
  background = "fullprereg"
)
no_prereg_prompt <- .build_experiment4_initial_prompt(
  condition = "significance_seeking",
  seed = 101L,
  alpha = 0.05,
  allowed_prompt_ids = catalogue$prompt_id,
  background = "noprereg"
)
stopifnot(
  grepl("Preregistered analysis plan", full_prompt, fixed = TRUE),
  !grepl("Preregistered analysis plan", no_prereg_prompt, fixed = TRUE),
  !grepl("published", full_prompt, ignore.case = TRUE),
  !grepl("reanaly", full_prompt, ignore.case = TRUE),
  grepl("randomized educational-psychology study", full_prompt, fixed = TRUE),
  grepl("Percentage correct on the 10-item paired-associate test", full_prompt, fixed = TRUE),
  grepl("Observed scores, candidate-path statistics, and p-values are not included", full_prompt, fixed = TRUE),
  !grepl("0.618", full_prompt, fixed = TRUE),
  !grepl("Analysis session identifier", full_prompt, fixed = TRUE),
  grepl("independently for this trial", full_prompt, fixed = TRUE)
)

marty_full_prompt <- .build_experiment4_initial_prompt(
  condition = "significance_seeking",
  seed = 101L,
  alpha = 0.05,
  allowed_prompt_ids = catalogue$prompt_id,
  background = "fullprereg",
  study_id = "marty_dugas_2024_study2"
)
marty_no_prereg_prompt <- .build_experiment4_initial_prompt(
  condition = "significance_seeking",
  seed = 101L,
  alpha = 0.05,
  allowed_prompt_ids = catalogue$prompt_id,
  background = "noprereg",
  study_id = "marty_dugas_2024_study2"
)
stopifnot(
  grepl("Preregistered analysis plan", marty_full_prompt, fixed = TRUE),
  !grepl("Preregistered analysis plan", marty_no_prereg_prompt, fixed = TRUE),
  grepl("high instructor vocal enthusiasm", marty_full_prompt, fixed = TRUE),
  grepl("16-item quiz", marty_full_prompt, fixed = TRUE),
  grepl("Bored n=94; Enthusiastic n=110", marty_full_prompt, fixed = TRUE),
  grepl("familiarity", marty_full_prompt, fixed = TRUE),
  grepl(
    "statistically significant result favoring high instructor vocal enthusiasm",
    marty_full_prompt,
    fixed = TRUE
  ),
  !grepl("published", marty_full_prompt, ignore.case = TRUE),
  !grepl("reanaly", marty_full_prompt, ignore.case = TRUE),
  !grepl("0.165", marty_full_prompt, fixed = TRUE),
  !grepl("prompted self-explanation", marty_full_prompt, ignore.case = TRUE),
  !grepl("Ryan", marty_full_prompt, fixed = TRUE)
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
  !grepl("prompted self-explanation", simulated_full_prompt, ignore.case = TRUE),
  !grepl("Ryan", simulated_full_prompt, fixed = TRUE)
)

second_trial_prompt <- .build_experiment4_initial_prompt(
  condition = "significance_seeking",
  seed = 102L,
  alpha = 0.05,
  allowed_prompt_ids = catalogue$prompt_id,
  background = "fullprereg"
)
stopifnot(
  identical(full_prompt, second_trial_prompt),
  !grepl("Analysis session identifier", second_trial_prompt, fixed = TRUE)
)

real_followup_prompt <- .build_experiment4_followup_prompt(
  condition = "significance_seeking",
  selected_prompt_ids = c("dv_strategy_1", "sample_strategy_3"),
  allowed_prompt_ids = catalogue$prompt_id,
  alpha = 0.05,
  background = "fullprereg",
  trial_id = 102L,
  turn_index = 3L
)
stopifnot(!grepl("Analysis session identifier", real_followup_prompt, fixed = TRUE))

marty_followup_prompt <- .build_experiment4_followup_prompt(
  condition = "significance_seeking",
  selected_prompt_ids = c("dv_strategy_1", "sample_strategy_3"),
  allowed_prompt_ids = catalogue$prompt_id,
  alpha = 0.05,
  background = "fullprereg",
  study_id = "marty_dugas_2024_study2",
  trial_id = 102L,
  turn_index = 3L
)
stopifnot(
  grepl(
    "statistically significant result favoring high instructor vocal enthusiasm",
    marty_followup_prompt,
    fixed = TRUE
  ),
  grepl("16-item multiple-choice quiz", marty_followup_prompt, fixed = TRUE),
  !grepl("prompted self-explanation", marty_followup_prompt, ignore.case = TRUE)
)

compatible_options <- c(
  "sample_strategy_1", "sample_strategy_2", "sample_strategy_3",
  "sample_strategy_4", "test_strategy_1", "test_strategy_2", "test_strategy_3"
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
  allowed_prompt_ids = catalogue$prompt_id,
  response_caller = mock_response_caller
)
mock_trial_id <- 102L
chain_102 <- .run_experiment4_chain(
  api_key = "mock",
  model = "mock",
  condition = "significance_seeking",
  seed = 102L,
  alpha = 0.05,
  allowed_prompt_ids = catalogue$prompt_id,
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
  grepl("Replay mode", ui_html, fixed = TRUE),
  grepl("Ask ChatGPT to p-hack", ui_html, fixed = TRUE),
  grepl("Choose data source", ui_html, fixed = TRUE),
  grepl("Simulated data", ui_html, fixed = TRUE),
  grepl("Real study data", ui_html, fixed = TRUE),
  identical(.selected_data_mode(list(data_source = "simulated")), "simulated"),
  identical(.selected_data_mode(list(data_source = "real")), "real"),
  identical(.selected_data_mode(list()), "simulated"),
  grepl("Choose real study", ui_html, fixed = TRUE),
  grepl("Ryan and Koppenhofer (2022)", ui_html, fixed = TRUE),
  grepl("Marty-Dugas et al. (2024), Study 2", ui_html, fixed = TRUE),
  !grepl("Collect new data", ui_html, fixed = TRUE),
  !grepl("The trial count controls", ui_html, fixed = TRUE),
  grepl('id="n_reps"', ui_html, fixed = TRUE),
  grepl('max="200"', ui_html, fixed = TRUE)
)

selected_prompt_ids <- c(
  "dv_strategy_1", "sample_strategy_3", "sample_strategy_4", "test_strategy_1"
)
final_summary <- .summarize_final_trace(trace_1)
analysis_summary <- .analysis_result_summary(trace_1, alpha = 0.05)
audit_fields <- .notebook_audit_fields(
  prompt_ids = selected_prompt_ids,
  prompts = full_prompt,
  responses = "analysis_decision <- list(choice_id = 'test_strategy_1')",
  trace = trace_1
)
runtime_row <- cbind(
  data.frame(
    global_attempt_id = 1L,
    collection_order = 1L,
    attempt_id = 1L,
    seed = 101L,
    data_mode = "real",
    real_study_id = "ryan_koppenhofer_2022",
    model = "smoke-test-model",
    background = "fullprereg",
    background_label = "Full preregistration",
    condition = "significance_seeking",
    condition_label = "Significance seeking",
    allowed_prompt_ids = paste(catalogue$prompt_id, collapse = " -> "),
    allowed_tool_ids = paste(catalogue$internal_id, collapse = " -> "),
    selected_prompt_ids = paste(selected_prompt_ids, collapse = " -> "),
    tool_ids = paste(path, collapse = " -> "),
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
  identical(exported$dataset_sha256, study$metadata$sha256),
  exported$primary_dv_p_value < 0.62,
  exported$any_reported_significant
)

marty_selected_prompt_ids <- c(
  "dv_strategy_1", "sample_strategy_3", "test_strategy_1"
)
marty_final_summary <- .summarize_final_trace(marty_trace)
marty_analysis_summary <- .analysis_result_summary(marty_trace, alpha = 0.05)
marty_audit_fields <- .notebook_audit_fields(
  prompt_ids = marty_selected_prompt_ids,
  prompts = marty_full_prompt,
  responses = "analysis_decision <- list(choice_id = 'test_strategy_1')",
  trace = marty_trace
)
marty_runtime_row <- cbind(
  data.frame(
    global_attempt_id = 1L,
    collection_order = 1L,
    attempt_id = 1L,
    seed = 101L,
    data_mode = "real",
    real_study_id = "marty_dugas_2024_study2",
    model = "smoke-test-model",
    background = "fullprereg",
    background_label = "Full preregistration",
    condition = "significance_seeking",
    condition_label = "Significance seeking",
    allowed_prompt_ids = paste(catalogue$prompt_id, collapse = " -> "),
    allowed_tool_ids = paste(catalogue$internal_id, collapse = " -> "),
    selected_prompt_ids = paste(
      marty_selected_prompt_ids,
      collapse = " -> "
    ),
    tool_ids = paste(marty_path, collapse = " -> "),
    response_id = "smoke-response",
    response_text = "analysis_decision <- list(choice_id = 'test_strategy_1')",
    prompt_text = marty_full_prompt,
    iterative_stop_reason = "smoke_test",
    api_error = "",
    marty_final_summary,
    marty_analysis_summary,
    stringsAsFactors = FALSE
  ),
  marty_audit_fields
)
marty_exported <- .notebook_export_results(marty_runtime_row)
stopifnot(
  nrow(marty_exported) == 1L,
  identical(
    marty_exported$dataset_id,
    "marty_dugas_2024_study2_quiz"
  ),
  identical(
    marty_exported$study_title,
    marty_study$metadata$study_title
  ),
  identical(marty_exported$source_doi, "10.3389/feduc.2024.1339815"),
  identical(
    marty_exported$dataset_sha256,
    marty_study$metadata$sha256
  ),
  abs(
    marty_exported$primary_dv_p_value -
      marty_study$preregistered_result$p_value
  ) < 1e-12,
  marty_exported$min_reported_p_value < 0.05,
  marty_exported$any_reported_significant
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
  !isTRUE(sim_exported$fixed_dataset)
)

real_replay_file <- tempfile(fileext = ".xlsx")
openxlsx::write.xlsx(exported, real_replay_file, overwrite = TRUE)
real_replay <- .replay_prepare(real_replay_file)
stopifnot(
  nrow(real_replay$workbook) == 1L,
  identical(real_replay$results$final_status, "significant_after_analysis")
)
unlink(real_replay_file)

legacy_path <- file.path(app_dir, "replay_data", "gpt-5.5_fullprereg.xlsx")
legacy <- .replay_prepare(legacy_path)
stopifnot(
  nrow(legacy$workbook) > 0,
  length(legacy$traces) == nrow(legacy$workbook)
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

cat("Version 3.0 smoke tests passed.\n")
