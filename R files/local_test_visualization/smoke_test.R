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
cat("Visualization smoke test passed.\n")
