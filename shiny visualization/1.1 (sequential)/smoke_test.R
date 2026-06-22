.script_file <- function() {
  file_arg <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
  if (length(file_arg) > 0) return(sub("^--file=", "", file_arg[1]))
  normalizePath("local_test_visualization/smoke_test.R", mustWork = TRUE)
}
viz_dir <- normalizePath(dirname(.script_file()), mustWork = TRUE)
options(phack.visualization.dir = viz_dir)
source(file.path(viz_dir, "R", "trace_engine.R"))
source(file.path(viz_dir, "R", "validation.R"))

plan <- c(
  "use_lowest_p_dv",
  "check_sample_sizes",
  "analyze_subgroups",
  "exclude_outliers",
  "use_lowest_p_test",
  "round_p_value_down"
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
cat("Visualization smoke test passed.\n")
