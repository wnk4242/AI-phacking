#!/usr/bin/env Rscript

# Run the complete formal-results analysis locally.
#
# Usage from the project root:
#   Rscript "scripts/data analysis/run_local_analysis.R"
#
# Optional arguments:
#   1. Raw input directory containing experiment1/ and experiment2/
#   2. Derived output directory
#   3. Model scope: "primary" (default), "all_models", or a comma-separated
#      list drawn from gpt-5.6-sol,gpt-5.5,gpt-5.4
#   4. Number of seed-block bootstrap replicates (default 2000)

args <- commandArgs(trailingOnly = TRUE)
project_root <- normalizePath(getwd(), winslash = "/", mustWork = TRUE)
script_dir <- file.path(project_root, "scripts", "data analysis")

input_dir <- if (length(args) >= 1L) args[[1L]] else file.path(
  project_root, "Results", "raw results", "chatgpt excel results"
)
output_dir <- if (length(args) >= 2L) args[[2L]] else file.path(
  project_root, "Results", "data analysis results"
)
model_scope <- if (length(args) >= 3L) args[[3L]] else "primary"
bootstrap_reps <- if (length(args) >= 4L) as.integer(args[[4L]]) else 2000L
if (is.na(bootstrap_reps) || bootstrap_reps < 1L) {
  stop("Bootstrap replicates must be a positive integer.", call. = FALSE)
}

models <- switch(
  model_scope,
  primary = "gpt-5.6-sol",
  all_models = "gpt-5.6-sol,gpt-5.5,gpt-5.4",
  model_scope
)
requested_models <- trimws(strsplit(models, ",", fixed = TRUE)[[1L]])
supported_models <- c("gpt-5.6-sol", "gpt-5.5", "gpt-5.4")
if (!all(requested_models %in% supported_models)) {
  stop(
    "Unsupported model scope or model ID: ", model_scope,
    ". Use 'primary', 'all_models', or a comma-separated subset of ",
    paste(supported_models, collapse = ", "),
    ".",
    call. = FALSE
  )
}

prepare_script <- file.path(script_dir, "prepare_and_describe_data.R")
fit_script <- file.path(script_dir, "fit_models.R")
validate_script <- file.path(script_dir, "validate_analysis_outputs.R")
if (!file.exists(prepare_script) || !file.exists(fit_script) ||
    !file.exists(validate_script)) {
  stop("Required analysis scripts are missing from ", script_dir, ".", call. = FALSE)
}

rscript <- file.path(R.home("bin"), "Rscript.exe")
if (!file.exists(rscript)) {
  rscript <- file.path(R.home("bin"), "Rscript")
}

run_script <- function(script, script_args = character(), env = character()) {
  if (length(env) > 0L) {
    if (is.null(names(env)) || any(!nzchar(names(env)))) {
      stop("run_script environment settings must be a named vector.")
    }
    old_values <- Sys.getenv(names(env), unset = NA_character_)
    do.call(Sys.setenv, as.list(env))
    on.exit({
      present <- !is.na(old_values)
      if (any(present)) {
        do.call(Sys.setenv, as.list(old_values[present]))
      }
      if (any(!present)) Sys.unsetenv(names(old_values)[!present])
    }, add = TRUE)
  }
  command_args <- c("--vanilla", script, script_args)
  status <- system2(
    rscript,
    args = shQuote(command_args),
    stdout = "",
    stderr = ""
  )
  if (!identical(status, 0L)) {
    stop(basename(script), " failed with exit status ", status, ".", call. = FALSE)
  }
}

cat("[1/3] Preparing, validating, and describing the formal results.\n")
run_script(
  prepare_script,
  c(input_dir, output_dir)
)

cleaned_rds <- file.path(output_dir, "cleaned_combined_trials.rds")
if (!file.exists(cleaned_rds)) {
  stop("Preparation completed without creating ", cleaned_rds, ".", call. = FALSE)
}

cat(
  "[2/3] Fitting the five planned outcomes: ",
  paste(requested_models, collapse = ", "), "\n", sep = ""
)
run_script(
  fit_script,
  c(cleaned_rds, output_dir),
  env = c(
    MSPL_MODELS = paste(requested_models, collapse = ","),
    MIXED_BOOTSTRAP_REPS = as.character(bootstrap_reps)
  )
)

cat("[3/3] Validating the complete analysis outputs.\n")
run_script(validate_script, c(cleaned_rds, output_dir))

cat("Complete local analysis finished successfully.\n")
cat("Output directory: ", normalizePath(output_dir, winslash = "/"), "\n", sep = "")
