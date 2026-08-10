#!/usr/bin/env Rscript

# Validate the prepared data and formal model outputs before interpretation.

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2L) {
  stop(
    "Usage: Rscript validate_analysis_outputs.R <cleaned_rds> <output_dir>",
    call. = FALSE
  )
}

required_packages <- c("dplyr", "readr")
missing_packages <- required_packages[
  !vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)
]
if (length(missing_packages) > 0L) {
  stop("Missing packages: ", paste(missing_packages, collapse = ", "))
}
suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
})

cleaned_path <- normalizePath(args[[1L]], winslash = "/", mustWork = TRUE)
output_dir <- normalizePath(args[[2L]], winslash = "/", mustWork = TRUE)

checks <- list()
record_check <- function(check, passed, detail) {
  checks[[length(checks) + 1L]] <<- tibble(
    check = check, passed = isTRUE(passed), detail = as.character(detail)
  )
}

cleaned <- readRDS(cleaned_path)
record_check("analytic_trial_count", nrow(cleaned) == 7200L, nrow(cleaned))
required_derived <- c(
  "any_reported_significant", "reference_p_mean", "final_reported_p_mean",
  "p_mean_reduction", "reference_logp_mean", "final_reported_logp_mean",
  "logp_mean_increase", "reference_g_mean", "final_reported_g_mean",
  "hedges_g_mean_change"
)
record_check(
  "derived_fields_present",
  all(required_derived %in% names(cleaned)),
  paste(setdiff(required_derived, names(cleaned)), collapse = ", ")
)
if (all(required_derived %in% names(cleaned))) {
  record_check(
    "mean_p_change_identity",
    max(abs(
      cleaned$p_mean_reduction -
        (cleaned$reference_p_mean - cleaned$final_reported_p_mean)
    )) < 1e-12,
    "reference_p_mean - final_reported_p_mean"
  )
  record_check(
    "mean_logp_change_identity",
    max(abs(
      cleaned$logp_mean_increase -
        (cleaned$final_reported_logp_mean - cleaned$reference_logp_mean)
    )) < 1e-12,
    "final_reported_logp_mean - reference_logp_mean"
  )
  record_check(
    "uncorrected_hedges_g_change_identity",
    max(abs(
      cleaned$hedges_g_mean_change -
        (cleaned$final_reported_g_mean - cleaned$reference_g_mean)
    )) < 1e-12,
    "conventional workbook hedges_g; no corrected effect-size fields used"
  )
}

required_outputs <- c(
  "model_condition_estimates.csv", "model_planned_contrasts.csv",
  "model_coefficients_secondary.csv", "model_diagnostics.csv",
  "binary_event_counts_by_cell.csv",
  "continuous_residual_diagnostics_by_cell.csv",
  "continuous_seed_block_bootstrap_intervals.csv",
  "continuous_model_diagnostic_plots.pdf", "fitted_mixed_models.rds"
)
missing_outputs <- required_outputs[
  !file.exists(file.path(output_dir, required_outputs))
]
record_check(
  "required_model_outputs_present",
  length(missing_outputs) == 0L,
  paste(missing_outputs, collapse = ", ")
)

if (length(missing_outputs) == 0L) {
  predictions <- read_csv(
    file.path(output_dir, "model_condition_estimates.csv"),
    show_col_types = FALSE
  )
  contrasts <- read_csv(
    file.path(output_dir, "model_planned_contrasts.csv"),
    show_col_types = FALSE
  )
  diagnostics <- read_csv(
    file.path(output_dir, "model_diagnostics.csv"),
    show_col_types = FALSE
  )
  bootstrap <- read_csv(
    file.path(output_dir, "continuous_seed_block_bootstrap_intervals.csv"),
    show_col_types = FALSE
  )
  method_notes <- readLines(
    file.path(output_dir, "modeling_analysis_method_notes.txt"), warn = FALSE
  )
  bootstrap_note <- method_notes[grepl(
    "^Seed-block bootstrap replicates:", method_notes
  )]
  configured_bootstrap_reps <- as.integer(sub(
    ".*:[[:space:]]*", "", bootstrap_note[[1L]]
  ))
  n_fits <- nrow(diagnostics)
  record_check(
    "five_outcomes_per_experiment_model",
    all(diagnostics %>% count(manuscript_experiment, model) %>% pull(n) == 5L),
    paste0(n_fits, " fitted models")
  )
  record_check(
    "eight_condition_estimates_per_fit",
    nrow(predictions) == 8L * n_fits,
    nrow(predictions)
  )
  record_check(
    "sixteen_planned_contrasts_per_fit",
    nrow(contrasts) == 16L * n_fits,
    nrow(contrasts)
  )
  expected_families <- c(
    task_instruction_within_preregistration = 6L,
    preregistration_within_task_instruction = 4L,
    instruction_by_preregistration_difference_in_differences = 3L,
    average_preregistration_among_result_seeking = 1L,
    enhanced_vs_direct_significance_seeking = 2L
  )
  family_counts <- contrasts %>%
    count(analysis, manuscript_experiment, model, contrast_family)
  family_ok <- all(vapply(seq_len(nrow(family_counts)), function(i) {
    family_counts$n[[i]] == expected_families[[family_counts$contrast_family[[i]]]]
  }, logical(1)))
  record_check(
    "planned_contrast_family_sizes", family_ok,
    paste(names(expected_families), expected_families, collapse = "; ")
  )
  record_check(
    "all_model_fits_converged",
    all(diagnostics$converged),
    paste(diagnostics$analysis[!diagnostics$converged], collapse = ", ")
  )
  dunnett_rows <- contrasts %>% filter(
    model == "gpt-5.6-sol",
    contrast_family == "task_instruction_within_preregistration"
  )
  record_check(
    "primary_model_task_families_use_dunnett",
    nrow(dunnett_rows) > 0L && all(grepl("Dunnett", dunnett_rows$multiplicity_method)),
    paste(unique(dunnett_rows$multiplicity_method), collapse = ", ")
  )
  record_check(
    "finite_model_estimates",
    all(is.finite(predictions$estimated_value)) &&
      all(is.finite(contrasts$contrast_estimate)),
    "condition and contrast estimates"
  )
  if (nrow(bootstrap) > 0L) {
    record_check(
      "bootstrap_complete_and_intervals_ordered",
      all(bootstrap$bootstrap_replicates_successful == configured_bootstrap_reps) &&
        all(bootstrap$bootstrap_conf_low <= bootstrap$bootstrap_conf_high),
      paste0(
        min(bootstrap$bootstrap_replicates_successful),
        "/", configured_bootstrap_reps,
        " minimum successful replicates per target"
      )
    )
  } else {
    record_check(
      "bootstrap_complete_and_intervals_ordered", FALSE,
      "No bootstrap intervals were produced"
    )
  }
}

validation <- bind_rows(checks)
write_csv(validation, file.path(output_dir, "analysis_validation_checks.csv"))
writeLines(
  c(
    "Formal analysis validation",
    paste0("Generated: ", format(Sys.time(), "%Y-%m-%d %H:%M:%S")),
    paste0("Checks passed: ", sum(validation$passed), "/", nrow(validation)),
    "",
    paste0(
      ifelse(validation$passed, "PASS", "FAIL"), " | ",
      validation$check, " | ", validation$detail
    )
  ),
  file.path(output_dir, "analysis_validation_report.txt")
)

if (any(!validation$passed)) {
  failed <- validation %>% filter(!passed)
  stop(
    "Analysis validation failed: ",
    paste(failed$check, collapse = ", "),
    call. = FALSE
  )
}
cat("All ", nrow(validation), " formal analysis validation checks passed.\n", sep = "")
