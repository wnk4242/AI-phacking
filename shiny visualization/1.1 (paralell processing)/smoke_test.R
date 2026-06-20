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

# Verify the progressive stream contract and the same PSOCK worker path used by
# the Shiny application on Windows.
stream <- new_phack_stream(
  n_reps = 4,
  base_seed = 2028000,
  tool_ids = plan,
  alpha = 0.05,
  workers = 2
)
waiting_rows <- phack_stream_stage_rows(stream, length(plan))
stopifnot(nrow(waiting_rows) == 4, all(waiting_rows$status == "waiting"))

cluster <- parallel::makePSOCKcluster(2)
on.exit(parallel::stopCluster(cluster), add = TRUE)
parallel::clusterCall(cluster, function(path) {
  options(phack.visualization.dir = path)
  source(file.path(path, "R", "trace_engine.R"), local = FALSE)
  TRUE
}, viz_dir)
settings <- list(
  base_seed = 2028000,
  tool_ids = plan,
  alpha = 0.05,
  include_yuen = FALSE
)
first_batch <- parallel::parLapply(
  cluster, 1:2, run_parallel_phack_worker, settings = settings
)
stream <- append_phack_stream_batch(stream, first_batch)
partial_rows <- phack_stream_stage_rows(stream, length(plan))
stopifnot(
  stream$completed_reps == 2,
  sum(partial_rows$status == "waiting") == 2,
  sum(partial_rows$status != "waiting") == 2
)

second_batch <- parallel::parLapply(
  cluster, 3:4, run_parallel_phack_worker, settings = settings
)
stream <- append_phack_stream_batch(stream, second_batch)
stopifnot(stream$completed_reps == 4, !stream$running)
stream_validation <- validate_phack_grid_simulation(stream)
print(stream_validation)
stopifnot(isTRUE(stream_validation$passed[1]))
cat("Visualization smoke test passed.\n")
