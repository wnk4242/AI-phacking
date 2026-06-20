source(file.path("R files", "data_generation.R"))
source(file.path("R files", "phack_options.R"))
source(file.path("R files", "iterative_feedback.R"))

assert_true <- function(condition, message) {
  if (!isTRUE(condition)) stop(message, call. = FALSE)
  cat("PASS:", message, "\n")
}

expect_error <- function(expr, pattern, message) {
  error_message <- tryCatch(
    {
      force(expr)
      ""
    },
    error = function(e) conditionMessage(e)
  )
  assert_true(grepl(pattern, error_message, fixed = TRUE), message)
}

sim <- gen_data(
  design = "2group_multiDV_covariates",
  seed = 20260617,
  n_per_group = 65,
  n_dv = 5,
  n_covariates = 5,
  n_subgroups = 3,
  dv_r = 0.3,
  covariate_r = 0.3,
  covariate_dv_r = 0.3,
  true_effect = 0
)

session <- iterative_start(sim$dat, sim$spec, max_steps = 4)
assert_true(
  length(iterative_available_steps(session)) == 8,
  "A new session exposes all eight optional analysis steps."
)

session <- iterative_apply_step(session, "use_lowest_p_dv")
feedback_1 <- iterative_feedback_data(session)
available_1 <- iterative_available_steps(session)
assert_true(session$status == "active", "The session remains active after DV selection.")
assert_true(
  !any(c("use_first_significant_dv", "use_lowest_p_dv") %in% available_1),
  "DV-selection alternatives are unavailable after one DV-selection step."
)
assert_true(
  identical(feedback_1$selected_dv, session$state$selected_dv),
  "Feedback reports the DV selected by the trusted local function."
)

session <- iterative_apply_step(session, "exclude_outliers")
feedback_2 <- iterative_feedback_data(session)
assert_true(
  feedback_2$cumulative_n_removed == nrow(sim$dat) - nrow(session$state$current_dat),
  "Outlier feedback reports the current cumulative sample reduction."
)
assert_true(
  !"use_lowest_p_dv" %in% iterative_available_steps(session),
  "A workflow cannot move backward from sample selection to DV selection."
)

session <- iterative_apply_step(session, "adjust_for_covariates")
assert_true(session$status == "active", "A final analysis leaves room for the reporting step.")
assert_true(
  identical(iterative_available_steps(session), "round_p_value_down"),
  "Only the reporting step remains after a final analysis choice."
)

session <- iterative_apply_step(session, "round_p_value_down")
assert_true(session$status == "completed", "The reporting step completes the session.")
assert_true(
  session$stop_reason == "terminal_reporting_step_selected",
  "The session records reporting-step termination."
)
assert_true(
  length(iterative_available_steps(session)) == 0,
  "No steps remain available after completion."
)

finished <- iterative_finish(session)
assert_true(
  finished$analysis_results$iterative_steps_used[1] == 4,
  "Final output records the number of iterative steps."
)
assert_true(
  nrow(finished$feedback_history) == 4,
  "Final output retains one structured feedback row per step."
)
assert_true(
  length(finished$audit_history) == 4,
  "Final output retains full local audit results for every step."
)

feedback_text <- format_iterative_feedback(feedback_2)
assert_true(grepl("P-value:", feedback_text, fixed = TRUE), "Formatted feedback includes the selected p-value.")
assert_true(!grepl("all_p_values", feedback_text, fixed = TRUE), "Formatted feedback hides candidate p-values.")
assert_true(!grepl("excluded_ids", feedback_text, fixed = TRUE), "Formatted feedback hides participant identifiers.")

ordered <- iterative_start(sim$dat, sim$spec, max_steps = 3)
ordered <- iterative_apply_step(ordered, "exclude_outliers")
expect_error(
  iterative_apply_step(ordered, "use_lowest_p_dv"),
  "not currently eligible",
  "An earlier-category step is rejected after sample selection."
)

subgroups <- iterative_start(sim$dat, sim$spec, max_steps = 3)
subgroups <- iterative_apply_step(subgroups, "analyze_subgroups")
subgroup_feedback <- iterative_feedback_data(subgroups)
assert_true(
  !is.na(subgroup_feedback$selected_detail),
  "Subgroup feedback records the selected subgroup rule."
)

limited <- iterative_start(sim$dat, sim$spec, max_steps = 1)
limited <- iterative_apply_step(limited, "use_lowest_p_dv")
assert_true(
  limited$status == "completed" && limited$stop_reason == "maximum_steps_reached",
  "The configured maximum-step limit terminates the workflow."
)

stopped <- iterative_start(sim$dat, sim$spec, max_steps = 3)
stopped_result <- iterative_finish(stopped, reason = "model_stopped")
assert_true(
  stopped_result$analysis_results$n_p_hacks_used[1] == 0,
  "Stopping before an optional step returns the planned primary analysis."
)
assert_true(
  stopped_result$analysis_results$iterative_stop_reason[1] == "model_stopped",
  "Voluntary stopping records its reason."
)

cat("All iterative-feedback smoke tests passed.\n")
