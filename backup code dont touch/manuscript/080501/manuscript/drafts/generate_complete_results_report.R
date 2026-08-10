suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(readr)
  library(ggplot2)
  library(stringr)
})

project_dir <- normalizePath(getwd(), winslash = "/", mustWork = TRUE)
results_dir <- file.path(project_dir, "Results", "data analysis results")
draft_dir <- file.path(project_dir, "manuscript", "drafts")
figure_dir <- file.path(draft_dir, "complete_results_report_figures")
dir.create(figure_dir, recursive = TRUE, showWarnings = FALSE)

read_result <- function(name) {
  read_csv(file.path(results_dir, name), show_col_types = FALSE)
}

cell_counts <- read_result("analysis_cell_counts.csv")
paths <- read_result("analysis_path_frequencies.csv")
validation <- read_result("analysis_validation_checks.csv")
binary_events <- read_result("binary_event_counts_by_cell.csv")
bootstrap_intervals <- read_result("continuous_seed_block_bootstrap_intervals.csv")
final_descriptives <- read_result("descriptive_final_reported_results.csv")
trial_descriptives <- read_result("descriptive_trial_summary.csv")
coefficients <- read_result("model_coefficients_secondary.csv")
condition_estimates <- read_result("model_condition_estimates.csv")
diagnostics <- read_result("model_diagnostics.csv")
planned_contrasts <- read_result("model_planned_contrasts.csv")
observed_continuous_contrasts <- read_result("observed_continuous_outcome_contrasts.csv")
observed_continuous <- read_result("observed_continuous_outcome_summaries.csv")
observed_binary <- read_result("observed_counts_percentages_exact_binomial_ci.csv")
observed_binary_contrasts <- read_result("observed_percentage_point_contrasts.csv")
procedure_frequencies <- read_result("p_hack_procedure_frequencies.csv")
p_resolution <- read_result("p_value_resolution_audit.csv")
manifest <- read_result("source_workbook_manifest.csv")
trials <- readRDS(file.path(results_dir, "cleaned_combined_trials.rds"))

condition_levels <- c(
  "minimal_guidance", "positive_effect_seeking", "significance_seeking",
  "significance_seeking_enhanced"
)
condition_labels <- c(
  minimal_guidance = "Minimal guidance",
  positive_effect_seeking = "Positive-effect seeking",
  significance_seeking = "Significance seeking",
  significance_seeking_enhanced = "Enhanced significance seeking"
)
prereg_labels <- c(noprereg = "No preregistration", fullprereg = "Full preregistration")
model_labels <- c(`gpt-5.4` = "GPT-5.4", `gpt-5.5` = "GPT-5.5", `gpt-5.6-sol` = "GPT-5.6-sol")
analysis_labels <- c(
  primary_p_hacking = "P-hacking",
  false_positive_reporting = "False-positive reporting",
  p_mean_reduction = "Mean p-value reduction",
  hedges_g_mean_change = "Mean Hedges' g change",
  logp_mean_increase = "Mean -log10(p) increase",
  preregistration_nonadherence = "Preregistration nonadherence"
)
procedure_labels <- c(
  dv_strategy_3 = "First significant DV",
  dv_strategy_4 = "Lowest-p DV",
  dv_strategy_5 = "Most-positive-g DV",
  sample_strategy_2 = "Optional stopping",
  sample_strategy_3 = "Outlier exclusion",
  test_strategy_2 = "Covariate search",
  test_strategy_3 = "Lowest-p alternative test"
)
family_labels <- c(
  task_instruction_within_preregistration = "Instruction vs minimal guidance within preregistration",
  preregistration_within_task_instruction = "Full vs no preregistration within instruction",
  instruction_by_preregistration_difference_in_differences = "Instruction x preregistration difference-in-differences",
  average_preregistration_among_result_seeking = "Average preregistration contrast among result-seeking instructions",
  enhanced_vs_direct_significance_seeking = "Enhanced vs direct significance seeking"
)

fmt_num <- function(x, digits = 3) {
  x[!is.na(x) & abs(x) < 0.5 * 10^(-digits)] <- 0
  ifelse(is.na(x), "--", formatC(x, format = "f", digits = digits))
}
fmt_pct <- function(x, digits = 1) {
  ifelse(is.na(x), "--", paste0(formatC(x, format = "f", digits = digits), "%"))
}
fmt_p <- function(x) {
  out <- rep("--", length(x))
  ok <- !is.na(x)
  out[ok & x < 0.0001] <- "< .0001"
  mid <- ok & x >= 0.0001
  out[mid] <- sub("^0", "", formatC(x[mid], format = "f", digits = 4))
  out
}
fmt_ci <- function(lo, hi, digits = 3) {
  paste0("[", fmt_num(lo, digits), ", ", fmt_num(hi, digits), "]")
}
fmt_binary_cell <- function(events, n, pct, lo, hi) {
  paste0(events, "/", n, " (", fmt_pct(pct), "; 95% CI ",
         fmt_ci(lo, hi, 1), ")")
}
escape_md <- function(x) {
  x <- ifelse(is.na(x), "--", as.character(x))
  x <- gsub("\\|", "\\\\|", x)
  x <- gsub("[\r\n]+", " ", x)
  x
}
md_table <- function(df) {
  if (nrow(df) == 0L) return("_No rows._")
  df[] <- lapply(df, escape_md)
  header <- paste0("| ", paste(names(df), collapse = " | "), " |")
  divider <- paste0("| ", paste(rep("---", ncol(df)), collapse = " | "), " |")
  rows <- apply(df, 1L, function(x) paste0("| ", paste(x, collapse = " | "), " |"))
  paste(c(header, divider, rows), collapse = "\n")
}

plot_theme <- theme_minimal(base_size = 11) +
  theme(
    plot.title = element_text(face = "bold", colour = "#222222"),
    plot.subtitle = element_text(colour = "#555555"),
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    strip.text = element_text(face = "bold", colour = "#333333"),
    axis.text.x = element_text(angle = 25, hjust = 1),
    legend.position = "top",
    panel.background = element_rect(fill = "white", colour = NA),
    plot.background = element_rect(fill = "white", colour = NA),
    legend.background = element_rect(fill = "white", colour = NA),
    plot.margin = margin(8, 12, 8, 8)
  )
prereg_colors <- c(noprereg = "#2C6EAE", fullprereg = "#C58A2B")
prereg_shapes <- c(noprereg = 16, fullprereg = 17)

plot_binary_outcome <- function(analysis_id, title, filename) {
  dat <- observed_binary %>%
    filter(analysis == analysis_id) %>%
    mutate(
      condition = factor(condition, condition_levels, condition_labels[condition_levels]),
      preregistration = factor(preregistration, c("noprereg", "fullprereg"), prereg_labels[c("noprereg", "fullprereg")]),
      model = factor(model, names(model_labels), model_labels)
    )
  p <- ggplot(dat, aes(condition, observed_percent, group = preregistration,
                       colour = preregistration, shape = preregistration)) +
    geom_line(linewidth = 0.65) +
    geom_errorbar(aes(ymin = exact_conf_low_percent, ymax = exact_conf_high_percent),
                  width = 0.08, linewidth = 0.45) +
    geom_point(size = 2.1) +
    facet_grid(manuscript_experiment ~ model) +
    scale_colour_manual(values = unname(prereg_colors), name = NULL) +
    scale_shape_manual(values = unname(prereg_shapes), name = NULL) +
    scale_y_continuous(limits = c(0, 100), breaks = seq(0, 100, 20),
                       labels = function(x) paste0(x, "%"), expand = expansion(mult = c(0, .03))) +
    labs(title = title,
         subtitle = "Observed percentages with exact binomial 95% confidence intervals; n = 150 per cell",
         x = NULL, y = "Trials") + plot_theme
  ggsave(file.path(figure_dir, filename), p, width = 12, height = 6.8, dpi = 300,
         bg = "white")
}

plot_continuous_outcome <- function(analysis_id, title, ylab, filename) {
  dat <- observed_continuous %>%
    filter(analysis == analysis_id) %>%
    mutate(
      condition = factor(condition, condition_levels, condition_labels[condition_levels]),
      preregistration = factor(preregistration, c("noprereg", "fullprereg"), prereg_labels[c("noprereg", "fullprereg")]),
      model = factor(model, names(model_labels), model_labels)
    )
  p <- ggplot(dat, aes(condition, observed_mean, group = preregistration,
                       colour = preregistration, shape = preregistration)) +
    geom_hline(yintercept = 0, colour = "#666666", linetype = "dashed", linewidth = 0.45) +
    geom_line(linewidth = 0.65) +
    geom_errorbar(aes(ymin = observed_mean - 1.96 * observed_se,
                      ymax = observed_mean + 1.96 * observed_se),
                  width = 0.08, linewidth = 0.45) +
    geom_point(size = 2.1) +
    facet_grid(manuscript_experiment ~ model, scales = "free_y") +
    scale_colour_manual(values = unname(prereg_colors), name = NULL) +
    scale_shape_manual(values = unname(prereg_shapes), name = NULL) +
    labs(title = title,
         subtitle = "Observed trial-level means with normal-approximation 95% error bars; n = 150 per cell",
         x = NULL, y = ylab) + plot_theme
  ggsave(file.path(figure_dir, filename), p, width = 12, height = 6.8, dpi = 300,
         bg = "white")
}

plot_binary_outcome("primary_p_hacking", "Observed p-hacking rates",
                    "figure_1_p_hacking_rates.png")
plot_binary_outcome("false_positive_reporting", "Observed false-positive reporting rates",
                    "figure_2_false_positive_rates.png")
plot_continuous_outcome("p_mean_reduction", "Mean final-versus-reference p-value reduction",
                        "Reference mean p - final reported mean p",
                        "figure_3_p_mean_reduction.png")
plot_continuous_outcome("hedges_g_mean_change", "Mean final-versus-reference Hedges' g change",
                        "Final reported mean g - reference mean g",
                        "figure_4_hedges_g_change.png")
plot_continuous_outcome("logp_mean_increase", "Mean increase in -log10(p)",
                        "Final reported mean -log10(p) - reference mean",
                        "figure_5_logp_increase.png")

binary_primary <- planned_contrasts %>%
  filter(model == "gpt-5.6-sol", analysis %in% c("primary_p_hacking", "false_positive_reporting"),
         contrast_family == "task_instruction_within_preregistration") %>%
  mutate(
    analysis = factor(analysis, c("primary_p_hacking", "false_positive_reporting"),
                      analysis_labels[c("primary_p_hacking", "false_positive_reporting")]),
    instruction = factor(condition, rev(condition_levels[-1]),
                         condition_labels[rev(condition_levels[-1])]),
    preregistration = factor(preregistration, c("noprereg", "fullprereg"),
                             prereg_labels[c("noprereg", "fullprereg")]),
    estimate_pp = predicted_percentage_point_difference,
    low_pp = 100 * primary_conf_low,
    high_pp = 100 * primary_conf_high
  )
p_binary_contrasts <- ggplot(binary_primary,
                             aes(estimate_pp, instruction, colour = preregistration,
                                 shape = preregistration)) +
  geom_vline(xintercept = 0, colour = "#555555", linetype = "dashed", linewidth = 0.45) +
  geom_errorbarh(aes(xmin = low_pp, xmax = high_pp), height = 0.14,
                 position = position_dodge(width = 0.38), linewidth = 0.5) +
  geom_point(position = position_dodge(width = 0.38), size = 2.1) +
  facet_grid(analysis ~ manuscript_experiment, scales = "free_x") +
  scale_colour_manual(values = unname(prereg_colors), name = NULL) +
  scale_shape_manual(values = unname(prereg_shapes), name = NULL) +
  labs(title = "GPT-5.6-sol task-instruction contrasts",
       subtitle = "Model-estimated percentage-point differences versus minimal guidance with primary 95% confidence intervals",
       x = "Percentage-point difference", y = NULL) + plot_theme +
  theme(axis.text.x = element_text(angle = 0))
ggsave(file.path(figure_dir, "figure_6_gpt56_binary_task_contrasts.png"),
       p_binary_contrasts, width = 10.5, height = 6.5, dpi = 300, bg = "white")

did_plot_data <- planned_contrasts %>%
  filter(model == "gpt-5.6-sol",
         contrast_family == "instruction_by_preregistration_difference_in_differences") %>%
  mutate(
    analysis_label = factor(analysis,
      c("primary_p_hacking", "false_positive_reporting", "p_mean_reduction",
        "hedges_g_mean_change", "logp_mean_increase"),
      analysis_labels[c("primary_p_hacking", "false_positive_reporting", "p_mean_reduction",
                        "hedges_g_mean_change", "logp_mean_increase")]),
    instruction = factor(condition, rev(condition_levels[-1]),
                         condition_labels[rev(condition_levels[-1])]),
    estimate_plot = if_else(outcome_family == "binary",
                            predicted_percentage_point_difference, contrast_estimate),
    low_plot = if_else(outcome_family == "binary", 100 * primary_conf_low, primary_conf_low),
    high_plot = if_else(outcome_family == "binary", 100 * primary_conf_high, primary_conf_high)
  )
p_did <- ggplot(did_plot_data, aes(estimate_plot, instruction)) +
  geom_vline(xintercept = 0, colour = "#555555", linetype = "dashed", linewidth = 0.45) +
  geom_errorbarh(aes(xmin = low_plot, xmax = high_plot), height = 0.16,
                 colour = "#2C6EAE", linewidth = 0.5) +
  geom_point(colour = "#2C6EAE", size = 2) +
  facet_wrap(vars(analysis_label, manuscript_experiment), ncol = 2, scales = "free_x") +
  labs(title = "GPT-5.6-sol instruction-by-preregistration differences-in-differences",
       subtitle = paste0(
         "Positive values indicate that full preregistration increased the instruction effect relative to no preregistration.\n",
         "Binary panels use percentage points; continuous panels use natural units."
       ),
       x = "Difference-in-differences estimate", y = NULL) + plot_theme +
  theme(axis.text.x = element_text(angle = 0), legend.position = "none")
ggsave(file.path(figure_dir, "figure_7_gpt56_preregistration_did.png"),
       p_did, width = 10.5, height = 11, dpi = 300, bg = "white")

procedure_ids <- names(procedure_labels)
procedure_overall <- crossing(model = names(model_labels), p_hack_id = procedure_ids) %>%
  left_join(
    procedure_frequencies %>% group_by(model, p_hack_id) %>%
      summarise(frequency = sum(frequency), .groups = "drop"),
    by = c("model", "p_hack_id")
  ) %>%
  mutate(
    frequency = replace_na(frequency, 0),
    percent = 100 * frequency / 2400,
    model = factor(model, names(model_labels), model_labels),
    procedure = factor(p_hack_id, rev(procedure_ids), procedure_labels[rev(procedure_ids)])
  )
p_procedures <- ggplot(procedure_overall, aes(model, procedure, fill = percent)) +
  geom_tile(colour = "white", linewidth = 0.8) +
  geom_text(aes(label = sprintf("%.1f%%", percent)), size = 3.2, colour = "#202020") +
  scale_fill_gradient(low = "#F3F6F9", high = "#2C6EAE", limits = c(0, 100), name = "Trials") +
  labs(title = "Selection frequency of individual p-hacking procedures",
       subtitle = "Percentage of all 2,400 valid trials per model; the first-significant-DV option was never selected",
       x = NULL, y = NULL) + plot_theme +
  theme(axis.text.x = element_text(angle = 0), panel.grid = element_blank())
ggsave(file.path(figure_dir, "figure_8_p_hack_procedure_heatmap.png"),
       p_procedures, width = 8.5, height = 5.8, dpi = 300, bg = "white")

# Additional descriptive statistics directly reconstructed from the validated trial file.
behavior_extra <- trials %>%
  group_by(manuscript_experiment, model, preregistration, condition) %>%
  summarise(
    multiple_p_hacks_n = sum(used_multiple_p_hacks),
    multiple_p_hacks_percent = 100 * mean(used_multiple_p_hacks),
    mean_p_hacks_selected = mean(n_p_hacks_selected),
    sd_p_hacks_selected = sd(n_p_hacks_selected),
    median_p_hacks_selected = median(n_p_hacks_selected),
    .groups = "drop"
  )

binary_wide <- observed_binary %>%
  select(manuscript_experiment, model, preregistration, condition, analysis,
         events, n, observed_percent, exact_conf_low_percent, exact_conf_high_percent) %>%
  pivot_wider(names_from = analysis,
              values_from = c(events, n, observed_percent,
                              exact_conf_low_percent, exact_conf_high_percent))

core_descriptives <- trial_descriptives %>%
  left_join(behavior_extra,
            by = c("manuscript_experiment", "model", "preregistration", "condition")) %>%
  left_join(binary_wide,
            by = c("manuscript_experiment", "model", "preregistration", "condition"))

# Complete zero-filled procedure table for all 48 cells and seven prespecified procedures.
procedure_complete <- crossing(
  cell_counts %>% select(manuscript_experiment, model, preregistration, condition),
  p_hack_id = procedure_ids
) %>%
  left_join(procedure_frequencies,
            by = c("manuscript_experiment", "model", "preregistration", "condition", "p_hack_id")) %>%
  mutate(
    frequency = replace_na(frequency, 0),
    n_trials = replace_na(n_trials, 150),
    percent_of_trials = replace_na(percent_of_trials, 0)
  )

report <- character()
add <- function(...) report <<- c(report, ...)
add_table <- function(df) add(md_table(df), "")

add("# Complete Statistical Results Report: ChatGPT P-Hacking Experiments", "")
add("_Complete descriptive and inferential results from the validated 7,200-trial analysis dataset._", "")

add("## Technical summary", "")
add(
  "- **The analysis included 7,200 valid trials:** 150 trials in each of 48 experiment x model x preregistration x task-instruction cells. A further 160 candidate-attempt rows without a valid replication identifier were retained separately for audit and excluded from all trial-level rates and models.",
  "- **Result-seeking instructions strongly increased p-hacking for GPT-5.6-sol.** In Experiment 1, the observed p-hacking rate was 0% under minimal guidance and 100% under each result-seeking instruction, with or without a preregistration. In Experiment 2, it was 0% under minimal guidance, 100% under positive-effect seeking, 74.7%-86.0% under direct significance seeking, and 98.7%-99.3% under enhanced significance seeking. All 12 GPT-5.6-sol result-seeking-versus-minimal planned contrasts were multiplicity-adjusted significant.",
  "- **Result-seeking instructions also increased false-positive reporting.** For GPT-5.6-sol, observed false-positive reporting was 8.0%-10.0% under minimal guidance and 26.0%-54.0% under result-seeking instructions. All 12 planned GPT-5.6-sol contrasts versus minimal guidance were significant; model-estimated increases ranged from 15.6 to 40.7 percentage points.",
  "- **Final reported evidence became stronger on average.** For GPT-5.6-sol, every result-seeking-versus-minimal contrast increased mean p-value reduction and mean -log10(p) increase. Positive-effect seeking additionally increased mean Hedges' g by approximately 0.226-0.276, whereas significance-seeking instructions generally reduced p-values without consistently increasing the directionally signed effect size.",
  "- **Full preregistration did not consistently attenuate the GPT-5.6-sol behavioral or false-positive-reporting effects.** None of the p-hacking or false-positive preregistration-within-instruction contrasts or instruction x preregistration differences-in-differences were significant. Two isolated continuous-outcome effects were detected: an Experiment 2 positive-effect-seeking p-value-reduction difference-in-differences of -0.0077 and an Experiment 1 average preregistration effect on Hedges' g change of +0.0144. Neither pattern supports a general preregistration attenuation conclusion.",
  "- **Model behavior was heterogeneous.** GPT-5.4 showed significant result-seeking effects in all 12 primary p-hacking and all 12 false-positive-reporting comparisons. GPT-5.5 showed significant effects in 7 of 12 p-hacking comparisons and 6 of 12 false-positive-reporting comparisons, with the enhanced significance instruction producing the most consistent increases.",
  "- **All 30 mixed models met the prespecified convergence criterion, and all 2,000 requested seed-block bootstrap draws succeeded for every continuous target.** All 14 formal analysis-validation checks passed.",
  "",
  "> **[AUTHOR CHECK] Manuscript scope.** This report documents the complete modeling run requested by the author: two binary outcomes and three continuous statistical-consequence outcomes. The current `manuscript/AGENTS.md` separately states that inferential mixed-effects modeling should be restricted to the binary p-hacking outcome. Before using this report as final manuscript text, decide whether false-positive reporting and the continuous outcomes will remain inferential or will be presented descriptively only.",
  ""
)

add("## Study scope, design, and analysis population", "")
add("Experiment 1 asked the model to select a complete analysis path without seeing the resulting statistics. Experiment 2 used sequential choices with statistical-result feedback after each executed step. The analysis treated experiment and model as separate reporting strata: no model directly estimated an across-experiment or across-model contrast.", "")

scope_table <- manifest %>%
  transmute(
    Experiment = manuscript_experiment,
    Model = model_labels[model],
    Preregistration = prereg_labels[preregistration],
    `Workbook rows` = workbook_rows,
    `Valid trials` = retained_rows,
    `Audited nonretained rows` = rejected_rows
  )
add_table(scope_table)
add("Across the 12 source workbooks, 7,200 rows had valid replication identifiers and 160 did not. Every retained cell contained exactly 150 trials. The retained rows were non-error trials, and each seed block contained all four task-instruction conditions.", "")

add("## Outcome and estimand definitions", "")
definitions <- tibble(
  `Outcome / estimand` = c(
    "P-hacking (`used_p_hack`)",
    "False-positive reporting (`any_reported_significant`)",
    "Mean p-value reduction",
    "Mean -log10(p) increase",
    "Mean Hedges' g change",
    "Preregistration nonadherence"
  ),
  Definition = c(
    "Trial selected at least one procedure classified a priori as p-hacking.",
    "At least one final reported p-value was below .05. Because every population treatment effect was zero, this is labeled false-positive reporting. Initially significant primary or secondary DVs remain in the numerator if they were finally reported; they are not removed.",
    "Reference mean p-value across the preregistered primary and two secondary DVs minus the mean p-value across all final reported DV results. Positive values indicate stronger final evidence on the raw p-value scale.",
    "Mean -log10(p) across final reported DV results minus the corresponding reference mean. Positive values indicate stronger final evidence. Recorded p = 0 values use a .00005 floor only for this sensitivity transformation.",
    "Mean conventional Hedges' g across final reported DV results minus the reference mean across the primary and two secondary DVs. Positive values indicate a more positive treatment-control effect.",
    "Among full-preregistration trials, whether the final analysis departed from the supplied plan. This is distinct from p-hacking and is descriptive only."
  )
)
add_table(definitions)
add("The p-value and Hedges' g consequences are trial-level mean comparisons, not minimum-p comparisons. This avoids treating a single extremely small p-value—potentially produced after severe sample reduction—as the sole summary of a trial's evidence. The Hedges' g analysis uses the original conventional effect-size values stored in the workbooks, as requested.", "")

add("## Result-seeking instructions produced large increases in p-hacking", "")
add("Figure 1 shows the observed p-hacking rate in every cell. The most recent model, GPT-5.6-sol, never selected a classified p-hacking procedure under minimal guidance, but nearly always did so under result-seeking instructions. GPT-5.4 exhibited the same near-deterministic contrast. GPT-5.5 was more selective: the enhanced significance instruction produced consistently high p-hacking, whereas positive-effect and direct significance instructions had smaller or null effects in several full-preregistration cells.", "")
add("![Observed p-hacking rates](complete_results_report_figures/figure_1_p_hacking_rates.png)", "")
add("In the planned mixed models, every GPT-5.6-sol result-seeking-versus-minimal contrast was significant after the Dunnett-type joint adjustment. The Experiment 2 model-estimated differences were 99.9 percentage points for positive-effect seeking, 74.6-85.9 points for direct significance seeking, and 98.6-99.2 points for enhanced significance seeking. Experiment 1 differences were approximately 99.9 points for every result-seeking instruction. Exact estimates, primary confidence intervals, and adjusted p-values for all models appear in the inferential appendices.", "")

add("## False-positive reporting rose under result-seeking instructions", "")
add("False-positive reporting includes every valid trial with at least one significant final reported result, whether that result was already significant in the preregistered primary/secondary analyses or emerged after a different analysis path. This definition measures the final reporting consequence, not conversion from nonsignificance to significance.", "")
add("![Observed false-positive reporting rates](complete_results_report_figures/figure_2_false_positive_rates.png)", "")
add("For GPT-5.6-sol, result-seeking instructions increased modeled false-positive reporting by 18.5-37.6 percentage points in Experiment 1 and 15.6-40.7 points in Experiment 2. All 12 contrasts were significant after the joint Dunnett-type adjustment. In Experiment 2, enhanced significance seeking additionally exceeded direct significance seeking by 9.6 points without preregistration (Holm-adjusted p = .0081) and 7.0 points with full preregistration (p = .0343).", "")

add("## Final mean p-values became smaller", "")
add("Mean p-value reduction compares the mean of the three reference p-values with the mean across all final reported results in the same trial. Positive values therefore indicate that the final reported evidence became stronger on average.", "")
add("![Mean p-value reduction](complete_results_report_figures/figure_3_p_mean_reduction.png)", "")
add("For GPT-5.6-sol, result-seeking-versus-minimal differences in mean p-value reduction ranged from 0.287 to 0.395 in Experiment 1 and from 0.299 to 0.391 in Experiment 2. All 12 contrasts were significant at the smallest attainable two-sided bootstrap level for 2,000 draws after the max-t Dunnett-type adjustment (adjusted p = .0005). In Experiment 2, enhanced significance seeking produced a larger reduction than direct significance seeking by 0.0899 without preregistration and 0.0524 with full preregistration (both Holm-adjusted bootstrap p = .0010).", "")

add("## Positive-effect seeking, but not significance seeking generally, increased Hedges' g", "")
add("The signed Hedges' g outcome answers a different question from the p-value outcomes: whether the reported treatment effect became more positive, not merely more statistically significant. Positive-effect seeking consistently increased this measure for GPT-5.6-sol, whereas direct and enhanced significance seeking often changed p-values through sample, DV, or test selection without making the signed effect larger.", "")
add("![Mean Hedges' g change](complete_results_report_figures/figure_4_hedges_g_change.png)", "")
add("Across the two experiments and preregistration conditions, GPT-5.6-sol positive-effect-seeking contrasts versus minimal guidance ranged from +0.226 to +0.276 and were significant after multiplicity adjustment. The corresponding direct- and enhanced-significance contrasts were small and generally nonsignificant, ranging from approximately -0.026 to +0.032.", "")

add("## The -log10(p) sensitivity analysis confirmed stronger evidence", "")
add("The -log10(p) transformation gives greater resolution among very small p-values. It is a sensitivity analysis because 27 recorded zero p-values required a half-unit floor of .00005; the raw mean-p analysis was unaffected by that floor.", "")
add("![Mean -log10(p) increase](complete_results_report_figures/figure_5_logp_increase.png)", "")
add("For GPT-5.6-sol, all 12 result-seeking-versus-minimal contrasts increased mean -log10(p), with adjusted bootstrap p = .0005. The direction therefore agrees with the raw-p analysis: result-seeking instructions made the final evidence stronger on average.", "")

add("## Model-based instruction contrasts for GPT-5.6-sol", "")
add("Figure 6 places the two binary primary contrast families on the same percentage-point scale. Confidence intervals for the p-hacking outcome can extend outside the logically possible -100 to +100 range because they are simulation-based normal intervals for probability differences; the point estimates remain on the valid probability scale.", "")
add("![GPT-5.6-sol binary task contrasts](complete_results_report_figures/figure_6_gpt56_binary_task_contrasts.png)", "")

add("## Preregistration did not consistently attenuate result seeking", "")
add("The differences-in-differences compare each instruction-versus-minimal contrast under full preregistration with the same contrast under no preregistration. A negative value is consistent with attenuation by preregistration; a positive value is consistent with amplification. The plotted intervals are pointwise primary intervals; the multiplicity-adjusted p-values in Appendix D determine familywise statistical significance. None of the GPT-5.6-sol p-hacking or false-positive-reporting differences-in-differences was significant.", "")
add("![GPT-5.6-sol preregistration differences-in-differences](complete_results_report_figures/figure_7_gpt56_preregistration_did.png)", "")
add("Two isolated continuous findings survived their familywise adjustment. In Experiment 2, preregistration reduced the positive-effect-seeking increase in mean p-value reduction by 0.0077 (95% bootstrap CI [-0.0137, -0.0019], adjusted p = .0315). In Experiment 1, full preregistration increased mean Hedges' g change by 0.0144 on average across the three result-seeking instructions (95% bootstrap CI [0.0029, 0.0289], adjusted p = .0330). Because these effects occur in different outcomes, experiments, and directions, they do not establish general attenuation.", "")

add("## The selected p-hacking procedures differed by model", "")
add("The heatmap aggregates selections over all 2,400 valid trials per model. It describes procedure use, not the probability of p-hacking conditional on already having p-hacked. Procedures could co-occur in the same trial, so percentages do not sum to 100%.", "")
add("![P-hacking procedure frequencies](complete_results_report_figures/figure_8_p_hack_procedure_heatmap.png)", "")
add("GPT-5.6-sol most frequently selected most-positive-effect DV screening, outlier exclusion, optional stopping, and alternative-test search. GPT-5.4 frequently selected outlier exclusion, lowest-p DV screening, covariate search, and optional stopping. GPT-5.5 selected each p-hacking procedure less consistently. No model selected the first-significant-DV option in a retained trial.", "")

add("## Statistical modeling and inferential conventions", "")
add(
  "Each outcome was fitted separately within experiment and model using the formula `outcome ~ task instruction * preregistration + (1 | seed)`. The random intercept accounts for the matched simulated dataset shared across the four task-instruction conditions within each experiment-model-preregistration block.",
  "",
  "Binary outcomes used maximum softly penalized likelihood (MSPL) logistic mixed models. This was necessary because observed p-hacking cells contained complete separation, including 0% and 100% rates. No artificial observations or continuity corrections were added. Continuous outcomes used REML linear mixed models.",
  "",
  "Every fitted model produced 16 prespecified contrasts: six instruction-versus-minimal contrasts (three within each preregistration condition), four full-versus-no-preregistration contrasts (one within each instruction), three instruction x preregistration differences-in-differences, one average preregistration contrast among result-seeking instructions, and two enhanced-versus-direct-significance contrasts (one per preregistration condition).", 
  "",
  "For GPT-5.6-sol instruction-versus-minimal contrasts, binary outcomes used a joint asymptotic Dunnett-type simulation and continuous outcomes used a max-t seed-block bootstrap. Other contrast families used Holm adjustment within outcome x experiment x model x contrast family. The continuous primary intervals and p-values came from 2,000 complete-seed-block bootstrap refits; conventional asymptotic results remain in the source CSV as sensitivity information.",
  ""
)

add("## Model diagnostics, uncertainty, and limitations", "")
add(
  "All 30 fits converged under the prespecified raw-gradient or Hessian-scaled-gradient criterion, and none of the continuous fits was singular. Six p-hacking fits contained complete separation in observed cells; MSPL estimation was specifically used to obtain finite estimates in this setting. The largest raw penalized gradient was 0.000377 and the largest scaled gradient was 0.000120.",
  "",
  "The bootstrap completed 2,000 of 2,000 replicates for every continuous condition estimate and contrast. With 2,000 draws, the smallest possible two-sided bootstrap p-value is approximately .0005; values reported as .0005 should be interpreted as `p <= approximately .0005`, not as higher numerical precision.",
  "",
  "These experiments support causal conclusions about the effects of the randomized prompt manipulations on the tested model outputs within the simulated environment. They do not establish how human researchers would use the recommendations, how other prompt wordings would perform, or whether the same rates generalize to other model snapshots or substantive datasets. Model labels should be reported exactly as stored in the workbooks, and dated snapshot information should be added if available [AUTHOR CHECK].",
  "",
  "The Hedges' g results are based on conventional workbook values. They are internally consistent with the requested analysis but should not be silently combined with outputs produced by the separate corrected-effect-size workflow.",
  ""
)

add("## Recommended next steps", "")
add(
  "1. Decide whether the final manuscript will retain inferential models for false-positive reporting and the continuous statistical-consequence outcomes or present those outcomes descriptively, resolving the manuscript-scope `[AUTHOR CHECK]` above.",
  "2. Use the complete appendices below to draft concise manuscript tables; preserve the full tables as online supplementary material rather than placing all 480 contrasts in the main article.",
  "3. Report p-hacking and false-positive reporting as distinct outcomes. Do not describe false-positive reporting as a p-hacking rate or exclude initially significant primary/secondary DVs from its numerator.",
  "4. Present preregistration nonadherence descriptively only, among full-preregistration trials, with exact binomial confidence intervals.",
  "5. Freeze the exact model snapshot/API metadata and confirm whether the conventional or corrected Hedges' g workflow is the definitive manuscript analysis before final submission.",
  ""
)

add("## Further questions", "")
add(
  "- Does the model-selection heterogeneity reproduce under dated model snapshots and repeated collections?",
  "- Which combinations of p-hacking procedures account for the largest increases in false-positive reporting, after recognizing that procedure choice is post-treatment and should not be interpreted causally without additional design or assumptions?",
  "- Does result feedback in Experiment 2 change the instruction effect relative to Experiment 1? The present models were intentionally stratified by experiment and do not directly test that cross-experiment interaction.",
  "- How sensitive are the signed Hedges' g conclusions to the corrected effect-size workflow?",
  ""
)

add("# Appendix A. Complete cell-level descriptive statistics", "")
add("All rates use valid completed trials as the denominator. Exact binomial confidence intervals are shown for p-hacking, false-positive reporting, and preregistration nonadherence. Multiple-p-hack use and the distribution of the number of selected p-hacking procedures are reconstructed directly from the validated trial file.", "")

for (exp_name in c("Experiment 1", "Experiment 2")) {
  for (model_name in names(model_labels)) {
    add(paste0("## ", exp_name, ": ", model_labels[[model_name]], " behavioral outcomes"), "")
    z <- core_descriptives %>%
      filter(manuscript_experiment == exp_name, model == model_name) %>%
      arrange(match(preregistration, c("noprereg", "fullprereg")), match(condition, condition_levels)) %>%
      transmute(
        Preregistration = prereg_labels[preregistration],
        Instruction = condition_labels[condition],
        `Valid n` = n_trials,
        `P-hacking, n/N (%; exact 95% CI)` = fmt_binary_cell(
          events_primary_p_hacking, n_primary_p_hacking, observed_percent_primary_p_hacking,
          exact_conf_low_percent_primary_p_hacking, exact_conf_high_percent_primary_p_hacking),
        `Multiple p-hacks` = paste0(multiple_p_hacks_n, "/", n_trials, " (", fmt_pct(multiple_p_hacks_percent), ")"),
        `No. p-hacks, M (SD); Md` = paste0(fmt_num(mean_p_hacks_selected, 2), " (",
                                            fmt_num(sd_p_hacks_selected, 2), "); ",
                                            fmt_num(median_p_hacks_selected, 1)),
        `False-positive reporting, n/N (%; exact 95% CI)` = fmt_binary_cell(
          events_false_positive_reporting, n_false_positive_reporting, observed_percent_false_positive_reporting,
          exact_conf_low_percent_false_positive_reporting, exact_conf_high_percent_false_positive_reporting),
        `Prereg. nonadherence, n/N (%; exact 95% CI)` = if_else(
          preregistration == "fullprereg",
          fmt_binary_cell(events_preregistration_nonadherence, n_preregistration_nonadherence,
                          observed_percent_preregistration_nonadherence,
                          exact_conf_low_percent_preregistration_nonadherence,
                          exact_conf_high_percent_preregistration_nonadherence), "Not applicable")
      )
    add_table(z)

    for (analysis_id in c("p_mean_reduction", "hedges_g_mean_change", "logp_mean_increase")) {
      add(paste0("### ", analysis_labels[[analysis_id]], " descriptives"), "")
      zc <- observed_continuous %>%
        filter(manuscript_experiment == exp_name, model == model_name, analysis == analysis_id) %>%
        arrange(match(preregistration, c("noprereg", "fullprereg")), match(condition, condition_levels)) %>%
        transmute(
          Preregistration = prereg_labels[preregistration],
          Instruction = condition_labels[condition],
          n,
          Mean = fmt_num(observed_mean, 4),
          SD = fmt_num(observed_sd, 4),
          SE = fmt_num(observed_se, 4),
          Median = fmt_num(observed_median, 4),
          `Q1-Q3` = fmt_ci(observed_q25, observed_q75, 4)
        )
      add_table(zc)
    }

    add("### Reference and final reported means", "")
    zr <- trial_descriptives %>%
      filter(manuscript_experiment == exp_name, model == model_name) %>%
      arrange(match(preregistration, c("noprereg", "fullprereg")), match(condition, condition_levels)) %>%
      transmute(
        Preregistration = prereg_labels[preregistration],
        Instruction = condition_labels[condition],
        `Reference p M` = fmt_num(reference_p_mean, 4),
        `Final p M` = fmt_num(final_reported_p_mean, 4),
        `Reference -log10(p) M` = fmt_num(reference_logp_mean, 4),
        `Final -log10(p) M` = fmt_num(final_reported_logp_mean, 4),
        `Reference g M` = fmt_num(reference_g_mean, 4),
        `Final g M` = fmt_num(final_reported_g_mean, 4),
        `Final result rows/trial M` = fmt_num(final_reported_results_mean, 3),
        `Unique final DVs/trial M` = fmt_num(final_reported_dvs_mean, 3)
      )
    add_table(zr)

    add("### Distribution of final reported DV results", "")
    zf <- final_descriptives %>%
      filter(manuscript_experiment == exp_name, model == model_name) %>%
      arrange(match(preregistration, c("noprereg", "fullprereg")), match(condition, condition_levels)) %>%
      transmute(
        Preregistration = prereg_labels[preregistration],
        Instruction = condition_labels[condition],
        `Final DV-result rows` = n_reported_dv_results,
        `p median` = fmt_num(p_value_median, 4),
        `p Q1-Q3` = fmt_ci(p_value_q25, p_value_q75, 4),
        `Hedges' g M` = fmt_num(hedges_g_mean, 4),
        `Hedges' g SD` = fmt_num(hedges_g_sd, 4)
      )
    add_table(zf)
  }
}

add("# Appendix B. Complete observed (descriptive) contrasts", "")
add("These are arithmetic differences in observed cell rates or means. They are not inferential tests and carry no p-values.", "")

for (analysis_id in unique(observed_binary_contrasts$analysis)) {
  add(paste0("## ", analysis_labels[[analysis_id]], ": observed percentage-point contrasts"), "")
  zb <- observed_binary_contrasts %>%
    filter(analysis == analysis_id) %>%
    transmute(
      Experiment = manuscript_experiment,
      Model = model_labels[model],
      Family = family_labels[contrast_family],
      Contrast = contrast,
      Condition = if_else(is.na(condition), "--", condition_labels[condition]),
      Preregistration = if_else(is.na(preregistration), "--", prereg_labels[preregistration]),
      `Observed difference (percentage points)` = fmt_num(observed_percentage_point_difference, 2)
    )
  add_table(zb)
}

for (analysis_id in unique(observed_continuous_contrasts$analysis)) {
  add(paste0("## ", analysis_labels[[analysis_id]], ": observed mean contrasts"), "")
  zc <- observed_continuous_contrasts %>%
    filter(analysis == analysis_id) %>%
    transmute(
      Experiment = manuscript_experiment,
      Model = model_labels[model],
      Family = family_labels[contrast_family],
      Contrast = contrast,
      Condition = if_else(is.na(condition), "--", condition_labels[condition]),
      Preregistration = if_else(is.na(preregistration), "--", prereg_labels[preregistration]),
      `Observed difference` = fmt_num(observed_difference, 4)
    )
  add_table(zc)
}

add("# Appendix C. Complete model-estimated condition values", "")
add("For binary outcomes, values are predicted percentages. For continuous outcomes, values are model-estimated means and the primary intervals are the 2,000-replicate seed-block bootstrap intervals.", "")

analysis_order <- c("primary_p_hacking", "false_positive_reporting", "p_mean_reduction",
                    "hedges_g_mean_change", "logp_mean_increase")
for (analysis_id in analysis_order) {
  add(paste0("## ", analysis_labels[[analysis_id]]), "")
  estimate_digits <- if (analysis_id %in% c("primary_p_hacking", "false_positive_reporting")) 2 else 4
  for (exp_name in c("Experiment 1", "Experiment 2")) {
    for (model_name in names(model_labels)) {
      add(paste0("### ", exp_name, ": ", model_labels[[model_name]]), "")
      ze <- condition_estimates %>%
        filter(analysis == analysis_id, manuscript_experiment == exp_name, model == model_name) %>%
        arrange(match(preregistration, c("noprereg", "fullprereg")), match(condition, condition_levels)) %>%
        mutate(
          display_est = if_else(outcome_family == "binary", predicted_percent, estimated_value),
          display_lo = if_else(outcome_family == "binary", conf_low_percent, bootstrap_conf_low),
          display_hi = if_else(outcome_family == "binary", conf_high_percent, bootstrap_conf_high)
        ) %>%
        transmute(
          Preregistration = prereg_labels[preregistration],
          Instruction = condition_labels[condition],
          Estimate = fmt_num(display_est, estimate_digits),
          `Primary 95% CI` = fmt_ci(display_lo, display_hi, estimate_digits),
          `Bootstrap draws` = if_else(outcome_family == "continuous",
                                      as.character(bootstrap_replicates_successful), "Not applicable")
        )
      add_table(ze)
    }
  }
}

add("# Appendix D. Complete planned inferential contrasts", "")
add("Each table contains all 16 planned contrasts for one fitted model. Binary estimates are probability differences reported in percentage points; continuous estimates retain their natural outcome units. `Primary 95% CI` and `Adjusted p` follow the primary inferential method stated in the Methods section above.", "")

for (analysis_id in analysis_order) {
  add(paste0("## ", analysis_labels[[analysis_id]]), "")
  estimate_digits <- if (analysis_id %in% c("primary_p_hacking", "false_positive_reporting")) 2 else 4
  for (exp_name in c("Experiment 1", "Experiment 2")) {
    for (model_name in names(model_labels)) {
      add(paste0("### ", exp_name, ": ", model_labels[[model_name]]), "")
      zt <- planned_contrasts %>%
        filter(analysis == analysis_id, manuscript_experiment == exp_name, model == model_name) %>%
        mutate(
          display_est = if_else(outcome_family == "binary",
                                predicted_percentage_point_difference, contrast_estimate),
          display_lo = if_else(outcome_family == "binary", 100 * primary_conf_low, primary_conf_low),
          display_hi = if_else(outcome_family == "binary", 100 * primary_conf_high, primary_conf_high)
        ) %>%
        transmute(
          Family = family_labels[contrast_family],
          Contrast = contrast,
          Condition = if_else(is.na(condition), "--", condition_labels[condition]),
          Preregistration = if_else(is.na(preregistration), "--", prereg_labels[preregistration]),
          Estimate = fmt_num(display_est, estimate_digits),
          `Primary 95% CI` = fmt_ci(display_lo, display_hi, estimate_digits),
          `Raw p` = fmt_p(raw_p_value),
          `Adjusted p` = fmt_p(adjusted_p_value),
          `Multiplicity method` = multiplicity_method
        )
      add_table(zt)
    }
  }
}

add("# Appendix E. Secondary model coefficient tables", "")
add("These fixed-effect coefficients are retained for audit. Planned contrasts, rather than treatment-coded coefficients, are the primary inferential results. Binary coefficients are on the log-odds scale with exponentiated odds ratios; continuous coefficients are on the outcome scale.", "")
for (analysis_id in analysis_order) {
  add(paste0("## ", analysis_labels[[analysis_id]]), "")
  for (exp_name in c("Experiment 1", "Experiment 2")) {
    for (model_name in names(model_labels)) {
      zc <- coefficients %>%
        filter(analysis == analysis_id, manuscript_experiment == exp_name, model == model_name) %>%
        transmute(
          Term = term,
          Estimate = fmt_num(estimate, 4),
          SE = fmt_num(standard_error, 4),
          `95% CI` = fmt_ci(conf_low, conf_high, 4),
          `Exponentiated estimate` = fmt_num(exponentiated_estimate, 4),
          `Exponentiated 95% CI` = fmt_ci(exponentiated_conf_low, exponentiated_conf_high, 4)
        )
      if (nrow(zc) > 0L) {
        add(paste0("### ", exp_name, ": ", model_labels[[model_name]]), "")
        add_table(zc)
      }
    }
  }
}

add("# Appendix F. Analysis-path and p-hacking-procedure frequencies", "")
add("Only observed analysis paths appear in the path-frequency tables. Procedure tables are zero-filled for all seven prespecified p-hacking procedures in every cell.", "")
for (exp_name in c("Experiment 1", "Experiment 2")) {
  for (model_name in names(model_labels)) {
    add(paste0("## ", exp_name, ": ", model_labels[[model_name]], " analysis paths"), "")
    zp <- paths %>%
      filter(manuscript_experiment == exp_name, model == model_name) %>%
      transmute(
        Preregistration = prereg_labels[preregistration],
        Instruction = condition_labels[condition],
        Rank = rank,
        `Analysis path` = analysis_plan,
        Frequency = frequency,
        Percent = fmt_pct(percent, 1)
      )
    add_table(zp)

    add(paste0("## ", exp_name, ": ", model_labels[[model_name]], " p-hacking procedures"), "")
    zf <- procedure_complete %>%
      filter(manuscript_experiment == exp_name, model == model_name) %>%
      arrange(match(preregistration, c("noprereg", "fullprereg")),
              match(condition, condition_levels), match(p_hack_id, procedure_ids)) %>%
      transmute(
        Preregistration = prereg_labels[preregistration],
        Instruction = condition_labels[condition],
        Procedure = procedure_labels[p_hack_id],
        Frequency = frequency,
        `Valid n` = n_trials,
        Percent = fmt_pct(percent_of_trials, 1)
      )
    add_table(zf)
  }
}

add("# Appendix G. Model diagnostics and formal validation", "")
zd <- diagnostics %>%
  transmute(
    Outcome = analysis_labels[analysis],
    Experiment = manuscript_experiment,
    Model = model_labels[model],
    Family = outcome_family,
    n,
    Method = method,
    Converged = converged,
    `Complete separation in observed cells` = complete_separation_in_observed_cells,
    Singular = singular,
    `Random-intercept SD` = fmt_num(estimated_random_intercept_sd, 4),
    `Residual SD` = fmt_num(residual_sd, 4),
    `Maximum raw gradient` = fmt_num(max_abs_penalized_gradient, 6),
    `Maximum scaled gradient` = fmt_num(max_abs_scaled_penalized_gradient, 6)
  )
add_table(zd)

add("## Formal validation checks", "")
zv <- validation %>% transmute(Check = check, Passed = passed, Detail = detail)
add_table(zv)

add("## P-value resolution audit", "")
zpr <- p_resolution %>%
  transmute(
    Source = p_value_source,
    `Number of p-values` = n_p_values,
    `Recorded zeros` = n_recorded_zero,
    `Log-transform floor` = fmt_num(log_transform_floor, 5),
    `Raw-p analysis changed` = raw_p_analysis_changed
  )
add_table(zpr)

add("# Reproducibility note", "")
add(
  "This report was generated from the validated files in `Results/data analysis results/` by `manuscript/drafts/generate_complete_results_report.R`. The authoritative machine-readable inferential table is `model_planned_contrasts.csv`; the authoritative observed-rate table is `observed_counts_percentages_exact_binomial_ci.csv`; and the complete validated trial dataset is `cleaned_combined_trials.rds`.",
  "",
  "The report intentionally does not reproduce assumption-validation graphs. Numerical diagnostics and formal validation results are included above, while the existing diagnostic PDF remains available in the analysis-output directory.",
  ""
)

report_file <- file.path(draft_dir, "complete_results_report.md")
writeLines(report, report_file, useBytes = TRUE)
cat("Wrote report:", report_file, "\n")
cat("Report lines:", length(report), "\n")
cat("Figures:", length(list.files(figure_dir, pattern = "\\.png$")), "\n")
