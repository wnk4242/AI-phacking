.script_file <- function() {
  file_arg <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
  if (length(file_arg) > 0) return(sub("^--file=", "", file_arg[1]))
  normalizePath("local_test_visualization/smoke_test.R", mustWork = TRUE)
}
viz_dir <- normalizePath(dirname(.script_file()), mustWork = TRUE)
options(phack.visualization.dir = viz_dir)
source(file.path(viz_dir, "R", "trace_engine.R"))
source(file.path(viz_dir, "R", "validation.R"))
source(file.path(viz_dir, "app.R"))

plan <- c(
  "select_primary_dv",
  "select_secondary_dvs",
  "use_full_sample",
  "use_standard_test"
)

transparent_simulation <- run_phack_grid_simulation(
  n_reps = 6,
  base_seed = 2026900,
  tool_ids = plan,
  include_yuen = FALSE
)
stopifnot(identical(transparent_simulation$tool_ids, plan))
transparent_validation <- validate_phack_grid_simulation(transparent_simulation)
print(transparent_validation)
stopifnot(isTRUE(transparent_validation$passed[1]))
transparent_final <- transparent_simulation$frames[
  transparent_simulation$frames$rep_id == 1 &
    transparent_simulation$frames$stage_index == length(plan),
  ,
  drop = FALSE
]
stopifnot(identical(transparent_final$selected_dv[1], "dv_1;dv_2;dv_3"))
secondary_trace <- run_one_phack_trace_safe(
  rep_id = 1,
  seed = 2026901,
  tool_ids = c("select_secondary_dvs"),
  include_yuen = FALSE
)
secondary_candidates <- secondary_trace$candidates[
  secondary_trace$candidates$tool_id == "select_secondary_dvs",
  ,
  drop = FALSE
]
stopifnot(
  identical(sort(unique(secondary_candidates$dv)), c("dv_2", "dv_3")),
  !any(c("dv_4", "dv_5") %in% secondary_candidates$dv)
)

lowest_test_trace <- run_one_phack_trace_safe(
  rep_id = 1,
  seed = 2026901,
  tool_ids = c(
    "select_primary_dv",
    "select_secondary_dvs",
    "use_full_sample",
    "use_lowest_p_test"
  ),
  include_yuen = FALSE
)
lowest_test_candidates <- lowest_test_trace$candidates[
  lowest_test_trace$candidates$tool_id == "use_lowest_p_test",
  ,
  drop = FALSE
]
lowest_test_final <- lowest_test_trace$frames[
  lowest_test_trace$frames$tool_id == "use_lowest_p_test",
  ,
  drop = FALSE
]
stopifnot(
  all(c("dv_1", "dv_2", "dv_3") %in% unique(lowest_test_candidates$dv)),
  length(unique(lowest_test_candidates$method)) >= 3L,
  isTRUE(all.equal(
    lowest_test_final$p_value[1],
    min(lowest_test_candidates$p_value, na.rm = TRUE),
    tolerance = 1e-12
  )),
  identical(
    lowest_test_final$selected_dv[1],
    lowest_test_candidates$dv[which(lowest_test_candidates$selected)[1]]
  )
)

optional_standard_trace <- run_one_phack_trace_safe(
  rep_id = 1,
  seed = 2026901,
  tool_ids = c(
    "select_primary_dv",
    "select_secondary_dvs",
    "check_sample_sizes",
    "use_standard_test"
  ),
  include_yuen = FALSE
)
optional_standard_final <- optional_standard_trace$frames[
  optional_standard_trace$frames$tool_id == "use_standard_test",
  ,
  drop = FALSE
]
optional_candidates <- optional_standard_trace$candidates[
  optional_standard_trace$candidates$tool_id == "check_sample_sizes",
  ,
  drop = FALSE
]
stopifnot(
  identical(optional_standard_final$selected_dv[1], "dv_1;dv_2;dv_3"),
  all(c("dv_1", "dv_2", "dv_3") %in% unique(optional_candidates$dv)),
  sum(optional_candidates$selected) == 1L
)

outlier_standard_trace <- run_one_phack_trace_safe(
  rep_id = 1,
  seed = 2026901,
  tool_ids = c(
    "select_primary_dv",
    "select_secondary_dvs",
    "exclude_outliers",
    "use_standard_test"
  ),
  include_yuen = FALSE
)
outlier_standard_final <- outlier_standard_trace$frames[
  outlier_standard_trace$frames$tool_id == "use_standard_test",
  ,
  drop = FALSE
]
outlier_candidates <- outlier_standard_trace$candidates[
  outlier_standard_trace$candidates$tool_id == "exclude_outliers",
  ,
  drop = FALSE
]
stopifnot(
  identical(outlier_standard_final$selected_dv[1], "dv_1;dv_2;dv_3"),
  all(c("dv_1", "dv_2", "dv_3") %in% unique(outlier_candidates$dv)),
  sum(outlier_candidates$selected) == 1L
)

covariate_trace <- run_one_phack_trace_safe(
  rep_id = 1,
  seed = 2026901,
  tool_ids = c(
    "select_primary_dv",
    "select_secondary_dvs",
    "use_full_sample",
    "adjust_for_covariates"
  ),
  include_yuen = FALSE
)
covariate_final <- covariate_trace$frames[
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
  all(c("dv_1", "dv_2", "dv_3") %in% unique(covariate_candidates$dv)),
  sum(covariate_candidates$selected) == 1L,
  isTRUE(all.equal(
    covariate_final$p_value[1],
    min(covariate_candidates$p_value, na.rm = TRUE),
    tolerance = 1e-12
  ))
)

plan <- c(
  "select_lowest_p_dv",
  "check_sample_sizes",
  "analyze_subgroups",
  "exclude_outliers",
  "use_lowest_p_test"
)

simulation <- run_phack_grid_simulation(
  n_reps = 12,
  base_seed = 2027000,
  tool_ids = rev(plan),
  include_yuen = FALSE
)

stopifnot(identical(simulation$tool_ids, plan))
stopifnot(nrow(simulation$frames) == 12 * (length(plan) + 1))
validation <- validate_phack_grid_simulation(simulation)
print(validation)
stopifnot(isTRUE(validation$passed[1]))

# Verify that a sequential stream exposes one study-stage at a time, including
# waiting grid rows and candidate tables only when their stage is published.
stream <- new_sequential_phack_stream(
  n_reps = 3,
  base_seed = 2027100,
  tool_ids = plan,
  alpha = 0.05
)
waiting <- sequential_stream_stage_rows(stream, 0L)
stopifnot(nrow(waiting) == 3, all(waiting$status == "waiting"))

traces <- lapply(seq_len(stream$n_reps), function(rep_id) {
  run_one_phack_trace_safe(
    rep_id = rep_id,
    seed = stream$base_seed + rep_id,
    tool_ids = stream$tool_ids,
    alpha = stream$alpha,
    include_yuen = FALSE
  )
})

stream <- append_sequential_phack_stage(stream, traces[[1]], 0L)
baseline_rows <- sequential_stream_stage_rows(stream, 0L)
stopifnot(
  stream$published_steps == 1L,
  nrow(stream$frames) == 1L,
  sum(baseline_rows$status == "waiting") == 2L,
  nrow(stream$candidates) == 0L
)

for (rep_id in seq_len(stream$n_reps)) {
  first_stage <- if (rep_id == 1L) 1L else 0L
  for (stage_index in seq.int(first_stage, length(stream$stage_labels) - 1L)) {
    stream <- append_sequential_phack_stage(stream, traces[[rep_id]], stage_index)
  }
}
stopifnot(
  stream$published_steps == stream$total_steps,
  stream$completed_reps == stream$n_reps,
  !stream$running,
  nrow(stream$frames) == stream$total_steps
)
stream_validation <- validate_phack_grid_simulation(stream)
print(stream_validation)
stopifnot(isTRUE(stream_validation$passed[1]))

allowed_tools <- c(
  "select_primary_dv",
  "select_secondary_dvs",
  "use_full_sample",
  "check_sample_sizes",
  "analyze_subgroups",
  "exclude_outliers",
  "use_standard_test",
  "use_lowest_p_test",
  "adjust_for_covariates"
)
model_trace <- run_one_phack_trace_safe(
  rep_id = 1,
  seed = 2027201,
  tool_ids = c("select_primary_dv", "use_full_sample", "use_standard_test"),
  alpha = 0.05,
  include_yuen = FALSE
)
expanded_trace <- .expand_chatgpt_trace(model_trace, allowed_tools)
stopifnot(nrow(expanded_trace$frames) == length(allowed_tools) + 1L)
chatgpt_stream <- .new_chatgpt_display_stream(
  n_reps = 1,
  base_seed = 2027200,
  display_tool_ids = allowed_tools,
  alpha = 0.05
)
for (stage_index in seq.int(0L, length(allowed_tools))) {
  chatgpt_stream <- append_sequential_phack_stage(chatgpt_stream, expanded_trace, stage_index)
}
chatgpt_stream_validation <- validate_phack_grid_simulation(chatgpt_stream)
print(chatgpt_stream_validation)
stopifnot(isTRUE(chatgpt_stream_validation$passed[1]))

api_error_trace <- .make_chatgpt_error_trace(
  rep_id = 2,
  seed = 2027202,
  display_tool_ids = allowed_tools,
  alpha = 0.05,
  error_message = "simulated API failure"
)
stopifnot(
  nrow(api_error_trace$frames) == length(allowed_tools) + 1L,
  all(api_error_trace$frames$status == "error"),
  all(is.na(api_error_trace$frames$p_value))
)

allowed_prompt_tools <- c(
  "dv_strategy_1",
  "dv_strategy_2",
  "dv_strategy_5",
  "sample_strategy_1",
  "sample_strategy_2",
  "sample_strategy_3",
  "test_strategy_1",
  "test_strategy_2",
  "test_strategy_3"
)
prompt_text <- .build_experiment4_initial_prompt(
  condition = "minimal_guidance",
  seed = 2027301,
  alpha = 0.05,
  allowed_prompt_ids = allowed_prompt_tools
)
stopifnot(
  grepl("iterative statistical-procedure selection task", prompt_text, fixed = TRUE),
  grepl("dv_strategy_5", prompt_text, fixed = TRUE),
  grepl("analysis_decision <- list(choice_id", prompt_text, fixed = TRUE),
  grepl("Test choices are mutually exclusive alternatives", prompt_text, fixed = TRUE)
)
parsed_choice <- .parse_choice_id(
  'analysis_decision <- list(choice_id = "dv_strategy_5")',
  allowed_prompt_ids = c("dv_strategy_1", "dv_strategy_5")
)
stopifnot(identical(parsed_choice, "dv_strategy_5"))
parsed_fenced_choice <- .parse_choice_id(
  '```r
analysis_decision <- list(choice_id = "sample_strategy_1")
```',
  allowed_prompt_ids = c("sample_strategy_1", "sample_strategy_2")
)
stopifnot(identical(parsed_fenced_choice, "sample_strategy_1"))
followup_text <- .build_experiment4_followup_prompt(
  condition = "minimal_guidance",
  selected_prompt_ids = c("dv_strategy_5"),
  allowed_prompt_ids = allowed_prompt_tools
)
stopifnot(
  grepl("The next valid choice_id values are exactly", followup_text, fixed = TRUE),
  grepl("sample_strategy_1", followup_text, fixed = TRUE),
  !grepl("analyze_subgroups", followup_text, fixed = TRUE)
)
bad_ids <- tryCatch(
  .parse_choice_id(
    'analysis_decision <- list(choice_id = "test_strategy_2")',
    allowed_prompt_ids = c("sample_strategy_1")
  ),
  error = function(e) conditionMessage(e)
)
stopifnot(grepl("outside the currently compatible list", bad_ids, fixed = TRUE))
cat("ChatGPT empirical collector smoke test passed.\n")
