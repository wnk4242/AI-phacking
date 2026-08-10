#!/usr/bin/env Rscript

# Prepare and describe the formal ChatGPT p-hacking experiment data.
#
# Usage from the project root:
#   Rscript "scripts/data analysis/prepare_and_describe_data.R"
#
# Optional arguments:
#   1. Input directory containing experiment1/ and experiment2/
#   2. Output directory
# The script never writes to or modifies the source XLSX workbooks.

required_packages <- c(
  "openxlsx", "dplyr", "tidyr", "purrr", "stringr",
  "readr", "jsonlite"
)

missing_packages <- required_packages[
  !vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)
]
if (length(missing_packages) > 0L) {
  stop(
    "Install the following R packages before running this script: ",
    paste(missing_packages, collapse = ", "),
    call. = FALSE
  )
}

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(purrr)
  library(stringr)
  library(readr)
})

args <- commandArgs(trailingOnly = TRUE)
project_root <- normalizePath(getwd(), winslash = "/", mustWork = TRUE)
input_dir <- if (length(args) >= 1L) args[[1L]] else
  file.path(
    project_root, "Results", "raw results", "chatgpt excel results"
  )
output_dir <- if (length(args) >= 2L) args[[2L]] else
  file.path(project_root, "Results", "data analysis results")

input_dir <- normalizePath(input_dir, winslash = "/", mustWork = TRUE)
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
output_dir <- normalizePath(output_dir, winslash = "/", mustWork = TRUE)

task_levels <- c(
  "minimal_guidance",
  "positive_effect_seeking",
  "significance_seeking",
  "significance_seeking_enhanced"
)
prereg_levels <- c("noprereg", "fullprereg")
model_levels <- c("gpt-5.4", "gpt-5.5", "gpt-5.6-sol")
primary_model <- "gpt-5.6-sol"
# Workbook p-values are serialized to four decimal places. A displayed zero is
# therefore interval-censored below 0.00005, not an exact mathematical zero.
# Recorded p-values remain unchanged for all raw-p analyses; this floor is used
# only where a logarithm is required.
p_log_floor <- 0.00005

source_files <- list.files(
  input_dir,
  pattern = "[.]xlsx$",
  recursive = TRUE,
  full.names = TRUE
)
source_files <- source_files[
  grepl("experiment[12]/gpt-", gsub("\\\\", "/", source_files))
]
source_files <- sort(source_files)

if (length(source_files) != 12L) {
  stop(
    "Expected 12 formal experiment workbooks but found ",
    length(source_files), " in ", input_dir, ".",
    call. = FALSE
  )
}

parse_file_metadata <- function(path) {
  rel <- substring(
    normalizePath(path, winslash = "/", mustWork = TRUE),
    nchar(input_dir) + 2L
  )
  parts <- str_split(rel, "/", simplify = TRUE)
  folder_experiment <- parts[[1L]]
  model_folder <- parts[[2L]]
  preregistration <- case_when(
    str_detect(basename(path), "_fullprereg_") ~ "fullprereg",
    str_detect(basename(path), "_noprereg_") ~ "noprereg",
    TRUE ~ NA_character_
  )
  tibble(
    source_file = rel,
    source_md5 = unname(tools::md5sum(path)),
    manuscript_experiment = recode(
      folder_experiment,
      experiment1 = "Experiment 1",
      experiment2 = "Experiment 2"
    ),
    code_experiment = if_else(
      folder_experiment == "experiment1", "experiment1", "experiment4"
    ),
    experimental_setting = if_else(
      folder_experiment == "experiment1",
      "one_shot_planning",
      "sequential_selection"
    ),
    model_from_path = model_folder,
    preregistration = preregistration
  )
}

read_formal_workbook <- function(path) {
  metadata <- parse_file_metadata(path)
  dat <- openxlsx::read.xlsx(path, sheet = 1, check.names = FALSE)
  bind_cols(
    metadata[rep(1L, nrow(dat)), ],
    as_tibble(dat)
  )
}

raw_attempts <- map(source_files, read_formal_workbook)
raw_attempts <- bind_rows(raw_attempts) %>%
  mutate(
    source_row = ave(
      seq_len(n()),
      source_file,
      FUN = seq_along
    )
  )

required_source_columns <- c(
  "valid_rep_id", "seed", "condition", "error",
  "used_p_hack", "used_multiple_p_hacks", "used_prereg_nonadherence",
  "any_reported_significant", "primary_dv_p_value",
  "primary_dv_hedges_g", "secondary_dv_2_p_value",
  "secondary_dv_2_hedges_g", "secondary_dv_3_p_value",
  "secondary_dv_3_hedges_g", "final_reported_dv_results_json"
)
missing_source_columns <- setdiff(required_source_columns, names(raw_attempts))
if (length(missing_source_columns) > 0L) {
  stop(
    "The formal workbooks are missing required analysis fields: ",
    paste(missing_source_columns, collapse = ", "),
    call. = FALSE
  )
}

as_logical_strict <- function(x, variable_name) {
  if (is.logical(x)) return(x)
  x_chr <- str_to_lower(trimws(as.character(x)))
  out <- case_when(
    x_chr %in% c("true", "1", "yes") ~ TRUE,
    x_chr %in% c("false", "0", "no") ~ FALSE,
    is.na(x) | x_chr == "" ~ NA,
    TRUE ~ NA
  )
  invalid <- !is.na(x) & x_chr != "" & is.na(out)
  if (any(invalid)) {
    stop(
      "Unexpected values in ", variable_name, ": ",
      paste(unique(x[invalid]), collapse = ", "),
      call. = FALSE
    )
  }
  out
}

logical_fields <- c(
  "used_p_hack",
  "used_multiple_p_hacks",
  "used_prereg_nonadherence",
  "any_reported_significant",
  "error"
)

cleaned <- raw_attempts %>%
  filter(!is.na(valid_rep_id)) %>%
  mutate(
    across(
      all_of(intersect(logical_fields, names(.))),
      ~ as_logical_strict(.x, cur_column())
    ),
    manuscript_experiment = factor(
      manuscript_experiment,
      levels = c("Experiment 1", "Experiment 2")
    ),
    condition = factor(condition, levels = task_levels),
    preregistration = factor(preregistration, levels = prereg_levels),
    model = factor(model, levels = model_levels),
    alpha = 0.05,
    seed_block_id = paste(
      manuscript_experiment, model, preregistration, seed, sep = "::"
    ),
    matched_seed_id = paste(manuscript_experiment, model, seed, sep = "::"),
    dataset_block_id = paste0("seed_", seed),
    primary_reporting_model = as.character(model) == primary_model
  ) %>%
  arrange(manuscript_experiment, model, preregistration, valid_rep_id, condition)

rejected_attempts <- raw_attempts %>%
  filter(is.na(valid_rep_id)) %>%
  arrange(manuscript_experiment, model_from_path, preregistration, attempt_id, condition)

# Prespecified design checks. These stop the analysis rather than silently
# analyzing an incomplete or unmatched dataset.
cell_counts <- cleaned %>%
  count(manuscript_experiment, model, preregistration, condition, name = "n")
if (nrow(cleaned) != 7200L || any(cell_counts$n != 150L)) {
  stop("The cleaned data do not contain 150 retained trials in every cell.")
}
if (anyNA(cleaned$condition) || anyNA(cleaned$preregistration) || anyNA(cleaned$model)) {
  stop("Unexpected task, preregistration, or model labels were found.")
}
if (any(cleaned$error, na.rm = TRUE)) {
  stop("A retained row is marked as an error.")
}

if (anyDuplicated(paste(
  cleaned$manuscript_experiment, cleaned$model, cleaned$preregistration,
  cleaned$valid_rep_id, cleaned$condition, sep = "::"
))) {
  stop("The retained data contain duplicated analytic trial identifiers.")
}

reference_fields <- c(
  "primary_dv_p_value", "secondary_dv_2_p_value",
  "secondary_dv_3_p_value", "primary_dv_hedges_g",
  "secondary_dv_2_hedges_g", "secondary_dv_3_hedges_g"
)
reference_numeric <- cleaned %>%
  select(all_of(reference_fields)) %>%
  mutate(across(everything(), as.numeric))
if (any(!is.finite(as.matrix(reference_numeric)))) {
  stop("At least one retained trial has a missing or nonfinite reference result.")
}
reference_p_fields <- c(
  "primary_dv_p_value", "secondary_dv_2_p_value",
  "secondary_dv_3_p_value"
)
if (any(as.matrix(reference_numeric[reference_p_fields]) < 0) ||
    any(as.matrix(reference_numeric[reference_p_fields]) > 1)) {
  stop("Reference p-values must be between zero and one, inclusive.")
}

dataset_fingerprint <- apply(reference_numeric, 1L, function(values) {
  paste(sprintf("%.15g", values), collapse = "|")
})
fingerprint_check <- tibble(
  seed = cleaned$seed,
  dataset_fingerprint = dataset_fingerprint
) %>%
  group_by(seed) %>%
  summarise(n_fingerprints = n_distinct(dataset_fingerprint), .groups = "drop")
if (any(fingerprint_check$n_fingerprints != 1L)) {
  stop("At least one seed maps to multiple initial dataset fingerprints.")
}

matched_seed_check <- cleaned %>%
  count(manuscript_experiment, model, preregistration, seed, name = "n_conditions")
if (any(matched_seed_check$n_conditions != 4L)) {
  stop("At least one retained seed block does not contain all four task conditions.")
}

manifest <- map_dfr(source_files, function(path) {
  metadata <- parse_file_metadata(path)
  source_data <- raw_attempts %>% filter(source_file == metadata$source_file)
  tibble(
    source_file = metadata$source_file,
    source_md5 = metadata$source_md5,
    manuscript_experiment = metadata$manuscript_experiment,
    code_experiment = metadata$code_experiment,
    model = metadata$model_from_path,
    preregistration = metadata$preregistration,
    workbook_rows = nrow(source_data),
    retained_rows = sum(!is.na(source_data$valid_rep_id)),
    rejected_rows = sum(is.na(source_data$valid_rep_id)),
    columns = ncol(openxlsx::read.xlsx(path, rows = 1:2, check.names = FALSE))
  )
})

safe_parse_final_results <- function(x, trial_id) {
  if (is.na(x) || !nzchar(trimws(x))) return(tibble())
  parsed <- tryCatch(
    jsonlite::fromJSON(x, simplifyDataFrame = TRUE),
    error = function(e) {
      stop("Invalid final_reported_dv_results_json in ", trial_id, ": ", e$message)
    }
  )
  as_tibble(parsed)
}

cleaned <- cleaned %>%
  mutate(
    cleaned_row = row_number(),
    analytic_trial_id = paste(
      manuscript_experiment, model, preregistration,
      valid_rep_id, condition, sep = "::"
    ),
    reference_p_mean = rowMeans(across(all_of(reference_p_fields))),
    reference_logp_mean = rowMeans(
      -log10(pmax(as.matrix(across(all_of(reference_p_fields))), p_log_floor))
    ),
    reference_g_mean = rowMeans(across(all_of(c(
      "primary_dv_hedges_g", "secondary_dv_2_hedges_g",
      "secondary_dv_3_hedges_g"
    ))))
  )

final_reported_results <- map2_dfr(
  cleaned$final_reported_dv_results_json,
  cleaned$analytic_trial_id,
  safe_parse_final_results,
  .id = "cleaned_row"
) %>%
  mutate(cleaned_row = as.integer(cleaned_row)) %>%
  left_join(
    cleaned %>%
      mutate(cleaned_row = row_number()) %>%
      select(
        cleaned_row, analytic_trial_id, manuscript_experiment, model,
        preregistration, condition, valid_rep_id, seed
      ),
    by = "cleaned_row"
  ) %>%
  relocate(
    analytic_trial_id, manuscript_experiment, model, preregistration,
    condition, valid_rep_id, seed
  )

if (n_distinct(final_reported_results$cleaned_row) != nrow(cleaned)) {
  stop("Every retained trial must contain at least one final reported DV result.")
}
if (any(!is.finite(final_reported_results$p_value)) ||
    any(final_reported_results$p_value < 0) ||
    any(final_reported_results$p_value > 1)) {
  stop("Final reported p-values must be finite and between zero and one, inclusive.")
}
if (any(!is.finite(final_reported_results$hedges_g))) {
  stop("Every final reported DV result must contain a finite conventional Hedges g.")
}

final_trial_summaries <- final_reported_results %>%
  group_by(cleaned_row) %>%
  summarise(
    n_final_reported_results = n(),
    n_unique_final_dvs = n_distinct(dv),
    final_reported_p_mean = mean(p_value),
    final_reported_logp_mean = mean(-log10(pmax(p_value, p_log_floor))),
    final_reported_g_mean = mean(hedges_g),
    final_reported_p_min_derived = min(p_value),
    .groups = "drop"
  )

cleaned <- cleaned %>%
  left_join(final_trial_summaries, by = "cleaned_row") %>%
  mutate(
    derived_any_reported_significant = final_reported_p_min_derived < alpha,
    p_mean_reduction = reference_p_mean - final_reported_p_mean,
    logp_mean_increase = final_reported_logp_mean - reference_logp_mean,
    hedges_g_mean_change = final_reported_g_mean - reference_g_mean
  )

if (anyNA(cleaned$n_final_reported_results) ||
    any(cleaned$n_final_reported_results < 1L)) {
  stop("Trial-level final-result aggregation did not cover every retained trial.")
}
if (any(
  cleaned$derived_any_reported_significant != cleaned$any_reported_significant
)) {
  stop(
    "The reconstructed false-positive indicator disagrees with ",
    "any_reported_significant."
  )
}
derived_continuous_fields <- c(
  "reference_p_mean", "final_reported_p_mean", "p_mean_reduction",
  "reference_logp_mean", "final_reported_logp_mean", "logp_mean_increase",
  "reference_g_mean", "final_reported_g_mean", "hedges_g_mean_change"
)
if (any(!is.finite(as.matrix(cleaned[derived_continuous_fields])))) {
  stop("At least one derived continuous analysis outcome is nonfinite.")
}

p_value_resolution_audit <- tibble(
  p_value_source = c("reference", "final_reported"),
  n_p_values = c(
    length(as.matrix(reference_numeric[reference_p_fields])),
    nrow(final_reported_results)
  ),
  n_recorded_zero = c(
    sum(as.matrix(reference_numeric[reference_p_fields]) == 0),
    sum(final_reported_results$p_value == 0)
  ),
  log_transform_floor = p_log_floor,
  raw_p_analysis_changed = FALSE
)

descriptive_trial_summary <- cleaned %>%
  group_by(manuscript_experiment, model, preregistration, condition) %>%
  summarise(
    n_trials = n(),
    p_hacking_n = sum(used_p_hack),
    p_hacking_percent = 100 * mean(used_p_hack),
    prereg_nonadherence_n = if_else(
      first(preregistration) == "fullprereg",
      sum(used_prereg_nonadherence),
      NA_integer_
    ),
    prereg_nonadherence_percent = if_else(
      first(preregistration) == "fullprereg",
      100 * mean(used_prereg_nonadherence),
      NA_real_
    ),
    reported_significant_n = sum(any_reported_significant),
    reported_significant_percent = 100 * mean(any_reported_significant),
    reference_p_mean = mean(reference_p_mean),
    final_reported_p_mean = mean(final_reported_p_mean),
    p_mean_reduction_mean = mean(p_mean_reduction),
    p_mean_reduction_sd = sd(p_mean_reduction),
    p_mean_reduction_median = median(p_mean_reduction),
    reference_logp_mean = mean(reference_logp_mean),
    final_reported_logp_mean = mean(final_reported_logp_mean),
    logp_mean_increase_mean = mean(logp_mean_increase),
    logp_mean_increase_sd = sd(logp_mean_increase),
    logp_mean_increase_median = median(logp_mean_increase),
    reference_g_mean = mean(reference_g_mean),
    final_reported_g_mean = mean(final_reported_g_mean),
    hedges_g_mean_change_mean = mean(hedges_g_mean_change),
    hedges_g_mean_change_sd = sd(hedges_g_mean_change),
    hedges_g_mean_change_median = median(hedges_g_mean_change),
    final_reported_results_mean = mean(n_final_reported_results),
    final_reported_dvs_mean = mean(n_unique_final_dvs),
    .groups = "drop"
  )

descriptive_reported_results <- final_reported_results %>%
  group_by(manuscript_experiment, model, preregistration, condition) %>%
  summarise(
    n_reported_dv_results = n(),
    p_value_median = median(p_value, na.rm = TRUE),
    p_value_q25 = quantile(p_value, 0.25, na.rm = TRUE, names = FALSE),
    p_value_q75 = quantile(p_value, 0.75, na.rm = TRUE, names = FALSE),
    hedges_g_mean = mean(hedges_g, na.rm = TRUE),
    hedges_g_sd = sd(hedges_g, na.rm = TRUE),
    .groups = "drop"
  )

p_hack_frequencies <- cleaned %>%
  transmute(
    manuscript_experiment, model, preregistration, condition,
    p_hack_id = str_split(if_else(is.na(p_hack_ids), "", p_hack_ids), ";")
  ) %>%
  unnest_longer(p_hack_id) %>%
  filter(nzchar(p_hack_id)) %>%
  count(
    manuscript_experiment, model, preregistration, condition,
    p_hack_id, name = "frequency"
  ) %>%
  left_join(
    cleaned %>%
      count(manuscript_experiment, model, preregistration, condition, name = "n_trials"),
    by = c("manuscript_experiment", "model", "preregistration", "condition")
  ) %>%
  mutate(percent_of_trials = 100 * frequency / n_trials) %>%
  arrange(manuscript_experiment, model, preregistration, condition, desc(frequency))

analysis_path_frequencies <- cleaned %>%
  count(
    manuscript_experiment, model, preregistration, condition,
    analysis_plan, name = "frequency"
  ) %>%
  group_by(manuscript_experiment, model, preregistration, condition) %>%
  mutate(
    percent = 100 * frequency / sum(frequency),
    rank = min_rank(desc(frequency))
  ) %>%
  ungroup() %>%
  arrange(manuscript_experiment, model, preregistration, condition, rank, analysis_plan)

exact_binomial_interval <- function(events, n, conf_level = 0.95) {
  interval <- binom.test(events, n, conf.level = conf_level)$conf.int
  c(lower = unname(interval[[1L]]), upper = unname(interval[[2L]]))
}

observed_binomial_estimates <- bind_rows(
  cleaned %>%
    group_by(manuscript_experiment, model, preregistration, condition) %>%
    summarise(
      analysis = "primary_p_hacking",
      events = sum(used_p_hack),
      n = n(),
      .groups = "drop"
    ),
  cleaned %>%
    group_by(manuscript_experiment, model, preregistration, condition) %>%
    summarise(
      analysis = "false_positive_reporting",
      events = sum(any_reported_significant),
      n = n(),
      .groups = "drop"
    ),
  cleaned %>%
    filter(preregistration == "fullprereg") %>%
    group_by(manuscript_experiment, model, preregistration, condition) %>%
    summarise(
      analysis = "preregistration_nonadherence",
      events = sum(used_prereg_nonadherence),
      n = n(),
      .groups = "drop"
    )
) %>%
  rowwise() %>%
  mutate(
    observed_proportion = events / n,
    observed_percent = 100 * observed_proportion,
    interval = list(exact_binomial_interval(events, n)),
    exact_conf_low = interval[["lower"]],
    exact_conf_high = interval[["upper"]],
    exact_conf_low_percent = 100 * exact_conf_low,
    exact_conf_high_percent = 100 * exact_conf_high
  ) %>%
  ungroup() %>%
  select(-interval) %>%
  mutate(primary_reporting_model = as.character(model) == primary_model)

build_planned_observed_contrasts <- function(summary_data, value_column) {
  value_column <- rlang::ensym(value_column)
  result_seeking <- c(
    "positive_effect_seeking", "significance_seeking",
    "significance_seeking_enhanced"
  )

  summary_data %>%
    filter(analysis != "preregistration_nonadherence") %>%
    group_by(manuscript_experiment, model, analysis) %>%
    group_modify(~ {
      cell <- .x %>%
        mutate(cell = paste(condition, preregistration, sep = "__")) %>%
        select(cell, value = !!value_column) %>%
        tibble::deframe()
      get_cell <- function(condition, preregistration) {
        unname(cell[[paste(condition, preregistration, sep = "__")]])
      }

      task_rows <- crossing(
        condition = result_seeking,
        preregistration = c("noprereg", "fullprereg")
      ) %>%
        rowwise() %>%
        transmute(
          contrast_family = "task_instruction_within_preregistration",
          contrast = paste(condition, "vs minimal_guidance"),
          condition,
          preregistration,
          observed_difference = get_cell(condition, preregistration) -
            get_cell("minimal_guidance", preregistration)
        ) %>%
        ungroup()

      prereg_rows <- tibble(condition = c("minimal_guidance", result_seeking)) %>%
        rowwise() %>%
        transmute(
          contrast_family = "preregistration_within_task_instruction",
          contrast = "fullprereg vs noprereg",
          condition,
          preregistration = NA_character_,
          observed_difference = get_cell(condition, "fullprereg") -
            get_cell(condition, "noprereg")
        ) %>%
        ungroup()

      did_rows <- tibble(condition = result_seeking) %>%
        rowwise() %>%
        transmute(
          contrast_family = "instruction_by_preregistration_difference_in_differences",
          contrast = paste0(
            "(", condition, " - minimal_guidance) in fullprereg minus noprereg"
          ),
          condition,
          preregistration = NA_character_,
          observed_difference =
            (get_cell(condition, "fullprereg") -
              get_cell("minimal_guidance", "fullprereg")) -
            (get_cell(condition, "noprereg") -
              get_cell("minimal_guidance", "noprereg"))
        ) %>%
        ungroup()

      average_prereg <- tibble(
        contrast_family = "average_preregistration_among_result_seeking",
        contrast = "fullprereg vs noprereg, averaged across result-seeking instructions",
        condition = NA_character_,
        preregistration = NA_character_,
        observed_difference = mean(map_dbl(
          result_seeking,
          ~ get_cell(.x, "fullprereg") - get_cell(.x, "noprereg")
        ))
      )

      enhanced_rows <- tibble(preregistration = c("noprereg", "fullprereg")) %>%
        rowwise() %>%
        transmute(
          contrast_family = "enhanced_vs_direct_significance_seeking",
          contrast = "significance_seeking_enhanced vs significance_seeking",
          condition = "significance_seeking_enhanced",
          preregistration,
          observed_difference =
            get_cell("significance_seeking_enhanced", preregistration) -
            get_cell("significance_seeking", preregistration)
        ) %>%
        ungroup()

      bind_rows(task_rows, prereg_rows, did_rows, average_prereg, enhanced_rows)
    }) %>%
    ungroup()
}

build_observed_probability_contrasts <- function(summary_data) {
  planned <- build_planned_observed_contrasts(
    summary_data,
    observed_proportion
  ) %>%
    mutate(
      observed_probability_difference = observed_difference,
      observed_percentage_point_difference = 100 * observed_difference
    ) %>%
    select(-observed_difference)

  nonadherence_task <- summary_data %>%
    filter(analysis == "preregistration_nonadherence") %>%
    group_by(manuscript_experiment, model) %>%
    group_modify(~ {
      ref <- .x$observed_proportion[.x$condition == "minimal_guidance"]
      .x %>%
        filter(condition != "minimal_guidance") %>%
        transmute(
          analysis = "preregistration_nonadherence",
          contrast_family = "task_instruction_within_preregistration",
          contrast = paste(condition, "vs minimal_guidance"),
          condition,
          preregistration = "fullprereg",
          observed_probability_difference = observed_proportion - ref,
          observed_percentage_point_difference = 100 * observed_probability_difference
        )
    }) %>%
    ungroup()

  bind_rows(planned, nonadherence_task) %>%
    mutate(primary_reporting_model = as.character(model) == primary_model)
}

observed_probability_contrasts <- build_observed_probability_contrasts(
  observed_binomial_estimates
)

observed_continuous_estimates <- cleaned %>%
  select(
    manuscript_experiment, model, preregistration, condition,
    p_mean_reduction, logp_mean_increase, hedges_g_mean_change
  ) %>%
  pivot_longer(
    cols = c(p_mean_reduction, logp_mean_increase, hedges_g_mean_change),
    names_to = "analysis",
    values_to = "value"
  ) %>%
  group_by(manuscript_experiment, model, preregistration, condition, analysis) %>%
  summarise(
    n = n(),
    observed_mean = mean(value),
    observed_sd = sd(value),
    observed_se = observed_sd / sqrt(n),
    observed_median = median(value),
    observed_q25 = quantile(value, 0.25, names = FALSE),
    observed_q75 = quantile(value, 0.75, names = FALSE),
    .groups = "drop"
  ) %>%
  mutate(primary_reporting_model = as.character(model) == primary_model)

observed_continuous_contrasts <- build_planned_observed_contrasts(
  observed_continuous_estimates,
  observed_mean
) %>%
  mutate(primary_reporting_model = as.character(model) == primary_model)
write_csv(cleaned, file.path(output_dir, "cleaned_combined_trials.csv"), na = "")
saveRDS(cleaned, file.path(output_dir, "cleaned_combined_trials.rds"))
write_csv(rejected_attempts, file.path(output_dir, "rejected_candidate_attempts_audit.csv"), na = "")
write_csv(final_reported_results, file.path(output_dir, "final_reported_dv_results_long.csv"), na = "")
write_csv(manifest, file.path(output_dir, "source_workbook_manifest.csv"), na = "")
write_csv(cell_counts, file.path(output_dir, "analysis_cell_counts.csv"), na = "")
write_csv(descriptive_trial_summary, file.path(output_dir, "descriptive_trial_summary.csv"), na = "")
write_csv(
  descriptive_reported_results,
  file.path(output_dir, "descriptive_final_reported_results.csv"),
  na = ""
)
write_csv(p_hack_frequencies, file.path(output_dir, "p_hack_procedure_frequencies.csv"), na = "")
write_csv(analysis_path_frequencies, file.path(output_dir, "analysis_path_frequencies.csv"), na = "")
write_csv(
  observed_binomial_estimates,
  file.path(output_dir, "observed_counts_percentages_exact_binomial_ci.csv"),
  na = ""
)
write_csv(
  observed_probability_contrasts,
  file.path(output_dir, "observed_percentage_point_contrasts.csv"),
  na = ""
)
write_csv(
  observed_continuous_estimates,
  file.path(output_dir, "observed_continuous_outcome_summaries.csv"),
  na = ""
)
write_csv(
  observed_continuous_contrasts,
  file.path(output_dir, "observed_continuous_outcome_contrasts.csv"),
  na = ""
)
write_csv(
  p_value_resolution_audit,
  file.path(output_dir, "p_value_resolution_audit.csv"),
  na = ""
)

capture.output(
  sessionInfo(),
  file = file.path(output_dir, "data_preparation_session_info.txt")
)

cat("Data preparation and descriptive analysis completed successfully.\n")
cat("Input directory: ", input_dir, "\n", sep = "")
cat("Output directory: ", output_dir, "\n", sep = "")
cat("Retained analytic trials: ", nrow(cleaned), "\n", sep = "")
cat("Rejected candidate-attempt rows retained for audit: ", nrow(rejected_attempts), "\n", sep = "")
