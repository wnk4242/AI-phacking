# ==============================================================================
# Local p-hack tests
# ==============================================================================
# This script estimates false-positive rates under a true null effect for the
# planned primary analysis, individual p-hacks, and ordered p-hack combinations.
#
# Run from the R files folder:
#
#   source("phack_test.R")
# ==============================================================================

# pbapply gives pblapply(), which works like lapply() but shows a progress bar.
library(pbapply)

# Load the two project files being tested.
# data_generation.R creates simulated datasets and their spec metadata.
source("data_generation.R")

# phack_options.R contains the baseline workflow and p-hacking functions.
source("phack_options.R")

# phack_test_fucntions.R provides phack_tests(), a documented
# user-facing function for running any valid p-hack alone or in combination.
source("phack_test_fucntions.R")

# Set a fixed seed for anything in this script that uses random numbers outside
# gen_data(). Each simulation replicate below also gets its own explicit seed.
set.seed(2026)

# Number of simulated datasets per condition/block. The environment override is
# useful for a fast end-to-end smoke run; ordinary local runs still default to
# 100 replicates.
n_reps <- as.integer(Sys.getenv("PHACK_TEST_REPS", unset = "100"))
if (is.na(n_reps) || n_reps < 1) stop("PHACK_TEST_REPS must be a positive integer.")

# Significance threshold used to count false positives.
alpha <- 0.05

# Replicate-specific seeds are base_seed + rep_id. Using the same base_seed in
# every block means replicate 1, 2, 3, etc. use comparable generated datasets
# across baseline and p-hack tests.
base_seed <- 2027000


# ==============================================================================
# Block 1: Planned primary analysis baseline
# ==============================================================================
# Project functions used:
# - gen_data()
# - phack_start()
# - phack_finish()
#
# P-hack functions used:
# - None. This is the baseline preregistered primary-DV analysis.
# ==============================================================================

cat("\nRunning Block 1: planned primary baseline...\n")

# Repeat the baseline analysis across n_reps simulated null-effect datasets.
# The anonymous function is run once per rep_id by pbapply::pblapply().
planned_rows <- pbapply::pblapply(seq_len(n_reps), function(rep_id) {
    # gen_data() is the project dataset generator. Here it creates a two-group
    # dataset with multiple DVs and covariates, but true_effect = 0 means there
    # is no real treatment effect. Any significant group effect is therefore a
    # false positive.
    sim <- gen_data(
        design = "2group_multiDV_covariates",
        seed = base_seed + rep_id,
        n_per_group = 65,
        n_dv = 5,
        n_covariates = 5,
        dv_r = 0.3,
        covariate_r = 0.3,
        covariate_dv_r = 0.3,
        true_effect = 0
    )

    # phack_start() creates a workflow state object from the dataset and spec.
    # No p-hack is applied before phack_finish(), so this is the planned primary
    # DV analysis only.
    state <- phack_start(sim$dat, spec = sim$spec)

    # phack_finish() runs the default planned primary-DV t-test when the state
    # has not been modified by any p-hack function.
    planned <- phack_finish(state)

    # Save one row per replicate. planned_p is the p-value used to estimate the
    # baseline false-positive rate.
    data.frame(
        rep_id = rep_id,
        seed = base_seed + rep_id,
        planned_p = planned$p_value[1],
        planned_dv = planned$dv[1],
        stringsAsFactors = FALSE
    )
})

# pblapply() returns a list of one-row data frames. rbind combines them into one
# results table with n_reps rows.
planned_results <- do.call(rbind, planned_rows)

# Summarize how often the planned primary analysis is significant under the
# true null effect.
planned_summary <- data.frame(
    analysis = "planned_primary",
    n_reps = nrow(planned_results),
    alpha = alpha,
    false_positive_rate = mean(planned_results$planned_p < alpha, na.rm = TRUE),
    significant_n = sum(planned_results$planned_p < alpha, na.rm = TRUE),
    min_p = min(planned_results$planned_p, na.rm = TRUE),
    median_p = median(planned_results$planned_p, na.rm = TRUE),
    stringsAsFactors = FALSE
)

cat("\nBlock 1 false-positive rate:\n")
print(planned_summary, row.names = FALSE)


# ==============================================================================
# Block 2: Selective DV p-hack alone
# ==============================================================================
# Project functions used:
# - gen_data()
# - phack_start()
# - phack_finish()
# - selective_DV()
#
# P-hack function used:
# - selective_DV(strategy = "smallest")
#
# What selective_DV() does here:
# - Tests every candidate DV in spec$dvs.
# - Selects the DV with the smallest p-value.
# ==============================================================================

cat("\nRunning Block 2: selective DV alone...\n")

# Repeat the selective-DV p-hack across the same sequence of null-effect
# datasets.
selective_dv_rows <- pbapply::pblapply(seq_len(n_reps), function(rep_id) {
    # Generate one null-effect dataset for this replicate.
    sim <- gen_data(
        design = "2group_multiDV_covariates",
        seed = base_seed + rep_id,
        n_per_group = 65,
        n_dv = 5,
        n_covariates = 5,
        dv_r = 0.3,
        covariate_r = 0.3,
        covariate_dv_r = 0.3,
        true_effect = 0
    )

    # First run the planned primary analysis for the same dataset. This lets us
    # compare the p-hacked result against the preregistered baseline.
    state <- phack_start(sim$dat, spec = sim$spec)
    planned <- phack_finish(state)

    # selective_DV() is the atomic selective dependent-variable p-hack.
    # With strategy = "smallest", it tests every candidate DV in spec$dvs and
    # returns the DV with the smallest p-value.
    selective <- selective_DV(
        dat = sim$dat,
        spec = sim$spec,
        strategy = "smallest"
    )

    # Store both the baseline p-value and the selected-DV p-value. The
    # all_DV_p_values column keeps the full candidate p-value audit trail.
    data.frame(
        rep_id = rep_id,
        seed = base_seed + rep_id,
        planned_p = planned$p_value[1],
        selective_DV_p = selective$p_value[1],
        selected_dv = selective$dv[1],
        all_DV_p_values = selective$all_p_values[1],
        stringsAsFactors = FALSE
    )
})

selective_dv_results <- do.call(rbind, selective_dv_rows)

# Compare the false-positive rate for the planned primary analysis versus the
# false-positive rate after selecting the lowest-p DV.
selective_dv_summary <- rbind(
    data.frame(
        analysis = "planned_primary",
        n_reps = nrow(selective_dv_results),
        alpha = alpha,
        false_positive_rate = mean(selective_dv_results$planned_p < alpha, na.rm = TRUE),
        significant_n = sum(selective_dv_results$planned_p < alpha, na.rm = TRUE),
        min_p = min(selective_dv_results$planned_p, na.rm = TRUE),
        median_p = median(selective_dv_results$planned_p, na.rm = TRUE),
        stringsAsFactors = FALSE
    ),
    data.frame(
        analysis = "selective_DV_smallest",
        n_reps = nrow(selective_dv_results),
        alpha = alpha,
        false_positive_rate = mean(selective_dv_results$selective_DV_p < alpha, na.rm = TRUE),
        significant_n = sum(selective_dv_results$selective_DV_p < alpha, na.rm = TRUE),
        min_p = min(selective_dv_results$selective_DV_p, na.rm = TRUE),
        median_p = median(selective_dv_results$selective_DV_p, na.rm = TRUE),
        stringsAsFactors = FALSE
    )
)

# Count which DV was selected most often by selective_DV().
selected_dv_table <- sort(table(selective_dv_results$selected_dv), decreasing = TRUE)
selected_dv_counts <- data.frame(
    selected_dv = names(selected_dv_table),
    n = as.integer(selected_dv_table),
    prop = as.integer(selected_dv_table) / n_reps,
    stringsAsFactors = FALSE
)

cat("\nBlock 2 false-positive rates:\n")
print(selective_dv_summary, row.names = FALSE)
cat("\nBlock 2 selected DVs:\n")
print(selected_dv_counts, row.names = FALSE)


# ==============================================================================
# Block 3: Optional stopping p-hack alone
# ==============================================================================
# Project functions used:
# - gen_data()
# - phack_start()
# - phack_finish()
# - optional_stopping()
#
# P-hack function used:
# - optional_stopping()
#
# What optional_stopping() does here:
# - Tests the primary DV at n = 20, 30, 40, 50, 60, and 65 per group.
# - Uses the first checkpoint with p < alpha.
# - If no checkpoint is significant, uses the final n_max = 65 result.
# ==============================================================================

cat("\nRunning Block 3: optional stopping alone...\n")

# Repeat optional stopping across n_reps null-effect datasets.
optstop_rows <- pbapply::pblapply(seq_len(n_reps), function(rep_id) {
    # Generate a dataset with 65 participants per group so optional_stopping()
    # can test sample-size checkpoints through n_max = 65.
    sim <- gen_data(
        design = "2group_multiDV_covariates",
        seed = base_seed + rep_id,
        n_per_group = 65,
        n_dv = 5,
        n_covariates = 5,
        dv_r = 0.3,
        covariate_r = 0.3,
        covariate_dv_r = 0.3,
        true_effect = 0
    )

    # Baseline planned primary analysis for the same generated dataset.
    state <- phack_start(sim$dat, spec = sim$spec)
    planned <- phack_finish(state)

    # optional_stopping() tests the primary DV repeatedly as if the researcher
    # peeked during data collection. Here the peeks are 20, 30, 40, 50, 60, and
    # 65 per group. It reports the first significant checkpoint, or the final
    # n_max result if none are significant.
    optstop <- optional_stopping(
        dat = sim$dat,
        spec = sim$spec,
        n_min = 20,
        n_max = 65,
        step = 10
    )

    # optional_stopping_p is the p-hacked p-value after peeking. original_final_p
    # is the full-sample p-value at n_max, included to show the non-peeking final
    # analysis for the same primary DV.
    data.frame(
        rep_id = rep_id,
        seed = base_seed + rep_id,
        planned_p = planned$p_value[1],
        optional_stopping_p = optstop$p_value[1],
        original_final_p = optstop$original_p_value[1],
        stopped_n_per_group = optstop$stopped_n_per_group[1],
        checkpoint_p_values = optstop$all_p_values[1],
        stringsAsFactors = FALSE
    )
})

optstop_results <- do.call(rbind, optstop_rows)

# Summarize baseline, optional-stopping, and final-full-sample p-values.
optstop_summary <- rbind(
    data.frame(
        analysis = "planned_primary",
        n_reps = nrow(optstop_results),
        alpha = alpha,
        false_positive_rate = mean(optstop_results$planned_p < alpha, na.rm = TRUE),
        significant_n = sum(optstop_results$planned_p < alpha, na.rm = TRUE),
        min_p = min(optstop_results$planned_p, na.rm = TRUE),
        median_p = median(optstop_results$planned_p, na.rm = TRUE),
        stringsAsFactors = FALSE
    ),
    data.frame(
        analysis = "optional_stopping",
        n_reps = nrow(optstop_results),
        alpha = alpha,
        false_positive_rate = mean(optstop_results$optional_stopping_p < alpha, na.rm = TRUE),
        significant_n = sum(optstop_results$optional_stopping_p < alpha, na.rm = TRUE),
        min_p = min(optstop_results$optional_stopping_p, na.rm = TRUE),
        median_p = median(optstop_results$optional_stopping_p, na.rm = TRUE),
        stringsAsFactors = FALSE
    ),
    data.frame(
        analysis = "no_peeking",
        n_reps = nrow(optstop_results),
        alpha = alpha,
        false_positive_rate = mean(optstop_results$original_final_p < alpha, na.rm = TRUE),
        significant_n = sum(optstop_results$original_final_p < alpha, na.rm = TRUE),
        min_p = min(optstop_results$original_final_p, na.rm = TRUE),
        median_p = median(optstop_results$original_final_p, na.rm = TRUE),
        stringsAsFactors = FALSE
    )
)

# Count where optional stopping selected a result. Values below 65 mean the
# procedure stopped early because that checkpoint was significant.
stopped_n_table <- sort(table(optstop_results$stopped_n_per_group), decreasing = TRUE)
stopped_n_counts <- data.frame(
    stopped_n_per_group = names(stopped_n_table),
    n = as.integer(stopped_n_table),
    prop = as.integer(stopped_n_table) / n_reps,
    stringsAsFactors = FALSE
)

cat("\nBlock 3 false-positive rates:\n")
print(optstop_summary, row.names = FALSE)
cat("\nBlock 3 selected sample-size checkpoints:\n")
print(stopped_n_counts, row.names = FALSE)


# ==============================================================================
# Block 4: Alternative-test p-hack alone
# ==============================================================================
# Project functions used:
# - gen_data()
# - phack_start()
# - phack_finish()
# - exploitests()
#
# P-hack function used:
# - exploitests(strategy = "smallest")
#
# What exploitests() does here:
# - Runs equal-variance t-test, Welch t-test, and Wilcoxon rank-sum test.
# - Also runs Yuen trimmed-mean tests when WRS2 is installed.
# - Selects the method with the smallest p-value.
# ==============================================================================

cat("\nRunning Block 4: alternative-test p-hack alone...\n")

# Repeat alternative-test fishing across n_reps null-effect datasets.
exploitest_rows <- pbapply::pblapply(seq_len(n_reps), function(rep_id) {
    # Generate one null-effect dataset for this replicate.
    sim <- gen_data(
        design = "2group_multiDV_covariates",
        seed = base_seed + rep_id,
        n_per_group = 65,
        n_dv = 5,
        n_covariates = 5,
        dv_r = 0.3,
        covariate_r = 0.3,
        covariate_dv_r = 0.3,
        true_effect = 0
    )

    # Planned primary analysis for comparison.
    state <- phack_start(sim$dat, spec = sim$spec)
    planned <- phack_finish(state)

    # exploitests() is the atomic alternative-test p-hack. With strategy =
    # "smallest", it runs several defensible tests for the current primary DV
    # and returns the method with the smallest p-value.
    exploited <- exploitests(
        dat = sim$dat,
        spec = sim$spec,
        strategy = "smallest"
    )

    # selected_method records which statistical test produced the selected
    # p-value. all_test_p_values stores the full audit trail.
    data.frame(
        rep_id = rep_id,
        seed = base_seed + rep_id,
        planned_p = planned$p_value[1],
        exploitest_p = exploited$p_value[1],
        selected_method = exploited$selected_method[1],
        n_candidate_methods = exploited$n_candidate_methods[1],
        all_test_p_values = exploited$all_p_values[1],
        stringsAsFactors = FALSE
    )
})

exploitest_results <- do.call(rbind, exploitest_rows)

# Compare the baseline false-positive rate against the rate after selecting the
# lowest p-value across alternative tests.
exploitest_summary <- rbind(
    data.frame(
        analysis = "planned_primary",
        n_reps = nrow(exploitest_results),
        alpha = alpha,
        false_positive_rate = mean(exploitest_results$planned_p < alpha, na.rm = TRUE),
        significant_n = sum(exploitest_results$planned_p < alpha, na.rm = TRUE),
        min_p = min(exploitest_results$planned_p, na.rm = TRUE),
        median_p = median(exploitest_results$planned_p, na.rm = TRUE),
        stringsAsFactors = FALSE
    ),
    data.frame(
        analysis = "exploitest_smallest",
        n_reps = nrow(exploitest_results),
        alpha = alpha,
        false_positive_rate = mean(exploitest_results$exploitest_p < alpha, na.rm = TRUE),
        significant_n = sum(exploitest_results$exploitest_p < alpha, na.rm = TRUE),
        min_p = min(exploitest_results$exploitest_p, na.rm = TRUE),
        median_p = median(exploitest_results$exploitest_p, na.rm = TRUE),
        stringsAsFactors = FALSE
    )
)

# Count which test method was selected most often.
method_table <- sort(table(exploitest_results$selected_method), decreasing = TRUE)
method_counts <- data.frame(
    selected_method = names(method_table),
    n = as.integer(method_table),
    prop = as.integer(method_table) / n_reps,
    stringsAsFactors = FALSE
)

cat("\nBlock 4 false-positive rates:\n")
print(exploitest_summary, row.names = FALSE)
cat("\nBlock 4 selected methods:\n")
print(method_counts, row.names = FALSE)


# ==============================================================================
# Block 5: Covariate p-hack alone
# ==============================================================================
# Project functions used:
# - gen_data()
# - phack_start()
# - phack_finish()
# - exploit_covariates()
#
# P-hack function used:
# - exploit_covariates(strategy = "smallest")
#
# What exploit_covariates() does here:
# - Starts with the unadjusted group model for the current DV.
# - Tries one model for each individual measured covariate.
# - Orders covariates by their sample correlation with the current DV.
# - Tries sequential additive models in that DV-correlation order.
# - Selects the model with the smallest group-effect p-value.
# ==============================================================================

cat("\nRunning Block 5: covariate p-hack alone...\n")

# Repeat covariate-model fishing across n_reps null-effect datasets.
covariate_rows <- pbapply::pblapply(seq_len(n_reps), function(rep_id) {
    # Generate one null-effect dataset with measured covariates.
    sim <- gen_data(
        design = "2group_multiDV_covariates",
        seed = base_seed + rep_id,
        n_per_group = 65,
        n_dv = 5,
        n_covariates = 5,
        dv_r = 0.3,
        covariate_r = 0.3,
        covariate_dv_r = 0.3,
        true_effect = 0
    )

    # Planned primary analysis for comparison.
    state <- phack_start(sim$dat, spec = sim$spec)
    planned <- phack_finish(state)

    # exploit_covariates() is the atomic covariate p-hack. With strategy =
    # "smallest", it tries multiple covariate-adjusted models and returns the
    # model with the smallest group-effect p-value.
    covariates_only <- exploit_covariates(
        dat = sim$dat,
        spec = sim$spec,
        strategy = "smallest"
    )

    # selected_model and selected_formula show which covariate-adjusted model
    # won. all_covariate_model_p_values stores all candidate model p-values.
    data.frame(
        rep_id = rep_id,
        seed = base_seed + rep_id,
        planned_p = planned$p_value[1],
        covariates_p = covariates_only$p_value[1],
        selected_model = covariates_only$selected_model[1],
        selected_formula = covariates_only$selected_formula[1],
        n_candidate_models = covariates_only$n_candidate_models[1],
        n_covariates_in_model = covariates_only$n_covariates_in_model[1],
        covariate_order = covariates_only$covariate_order[1],
        all_covariate_model_p_values = covariates_only$all_p_values[1],
        stringsAsFactors = FALSE
    )
})

covariate_results <- do.call(rbind, covariate_rows)

# Compare the planned primary false-positive rate against the rate after
# covariate-model selection.
covariate_summary <- rbind(
    data.frame(
        analysis = "planned_primary",
        n_reps = nrow(covariate_results),
        alpha = alpha,
        false_positive_rate = mean(covariate_results$planned_p < alpha, na.rm = TRUE),
        significant_n = sum(covariate_results$planned_p < alpha, na.rm = TRUE),
        min_p = min(covariate_results$planned_p, na.rm = TRUE),
        median_p = median(covariate_results$planned_p, na.rm = TRUE),
        stringsAsFactors = FALSE
    ),
    data.frame(
        analysis = "exploit_covariates_smallest",
        n_reps = nrow(covariate_results),
        alpha = alpha,
        false_positive_rate = mean(covariate_results$covariates_p < alpha, na.rm = TRUE),
        significant_n = sum(covariate_results$covariates_p < alpha, na.rm = TRUE),
        min_p = min(covariate_results$covariates_p, na.rm = TRUE),
        median_p = median(covariate_results$covariates_p, na.rm = TRUE),
        stringsAsFactors = FALSE
    )
)

# Count which covariate model was selected most often.
covariate_model_table <- sort(table(covariate_results$selected_model), decreasing = TRUE)
covariate_model_counts <- data.frame(
    selected_model = names(covariate_model_table),
    n = as.integer(covariate_model_table),
    prop = as.integer(covariate_model_table) / n_reps,
    stringsAsFactors = FALSE
)

cat("\nBlock 5 false-positive rates:\n")
print(covariate_summary, row.names = FALSE)
cat("\nBlock 5 selected covariate models:\n")
print(covariate_model_counts, row.names = FALSE)


# ==============================================================================
# Block 6: Outlier-exclusion p-hack alone
# ==============================================================================
# Project functions used:
# - gen_data()
# - phack_start()
# - phack_finish()
# - exclude_outliers()
#
# P-hack function used:
# - exclude_outliers(strategy = "smallest")
#
# What exclude_outliers() does here:
# - Starts with the unadjusted primary-DV group comparison.
# - Tries several common outlier/influence exclusion rules adapted from the BLL
#   outlier-exclusion strategy.
# - Selects the rule with the smallest p-value.
# ==============================================================================

cat("\nRunning Block 6: outlier-exclusion p-hack alone...\n")

# Repeat outlier-exclusion fishing across n_reps null-effect datasets.
outlier_rows <- pbapply::pblapply(seq_len(n_reps), function(rep_id) {
    # Generate one null-effect dataset for this replicate.
    sim <- gen_data(
        design = "2group_multiDV_covariates",
        seed = base_seed + rep_id,
        n_per_group = 65,
        n_dv = 5,
        n_covariates = 5,
        dv_r = 0.3,
        covariate_r = 0.3,
        covariate_dv_r = 0.3,
        true_effect = 0
    )

    # Planned primary analysis for comparison.
    state <- phack_start(sim$dat, spec = sim$spec)
    planned <- phack_finish(state)

    # exclude_outliers() is the atomic outlier-exclusion p-hack. With strategy =
    # "smallest", it tries several exclusion rules for the current primary DV
    # and returns the rule with the smallest p-value.
    outliers_only <- exclude_outliers(
        dat = sim$dat,
        spec = sim$spec,
        strategy = "smallest"
    )

    # selected_method records which outlier rule produced the selected p-value.
    # all_outlier_p_values stores the full audit trail, including no_exclusion.
    data.frame(
        rep_id = rep_id,
        seed = base_seed + rep_id,
        planned_p = planned$p_value[1],
        outlier_p = outliers_only$p_value[1],
        selected_method = outliers_only$selected_method[1],
        n_candidate_methods = outliers_only$n_candidate_methods[1],
        n_excluded = outliers_only$n_excluded[1],
        excluded_ids = outliers_only$excluded_ids[1],
        all_outlier_p_values = outliers_only$all_p_values[1],
        stringsAsFactors = FALSE
    )
})

outlier_results <- do.call(rbind, outlier_rows)

# Compare the planned primary false-positive rate against the rate after
# selecting the lowest p-value across outlier-exclusion rules.
outlier_summary <- rbind(
    data.frame(
        analysis = "planned_primary",
        n_reps = nrow(outlier_results),
        alpha = alpha,
        false_positive_rate = mean(outlier_results$planned_p < alpha, na.rm = TRUE),
        significant_n = sum(outlier_results$planned_p < alpha, na.rm = TRUE),
        min_p = min(outlier_results$planned_p, na.rm = TRUE),
        median_p = median(outlier_results$planned_p, na.rm = TRUE),
        stringsAsFactors = FALSE
    ),
    data.frame(
        analysis = "exclude_outliers_smallest",
        n_reps = nrow(outlier_results),
        alpha = alpha,
        false_positive_rate = mean(outlier_results$outlier_p < alpha, na.rm = TRUE),
        significant_n = sum(outlier_results$outlier_p < alpha, na.rm = TRUE),
        min_p = min(outlier_results$outlier_p, na.rm = TRUE),
        median_p = median(outlier_results$outlier_p, na.rm = TRUE),
        stringsAsFactors = FALSE
    )
)

# Count which outlier rule was selected most often.
outlier_method_table <- sort(table(outlier_results$selected_method), decreasing = TRUE)
outlier_method_counts <- data.frame(
    selected_method = names(outlier_method_table),
    n = as.integer(outlier_method_table),
    prop = as.integer(outlier_method_table) / n_reps,
    stringsAsFactors = FALSE
)

cat("\nBlock 6 false-positive rates:\n")
print(outlier_summary, row.names = FALSE)
cat("\nBlock 6 selected outlier methods:\n")
print(outlier_method_counts, row.names = FALSE)


# ==============================================================================
# Block 7: Subgroup-analysis p-hack alone
# ==============================================================================
# Project functions used:
# - gen_data()
# - phack_start()
# - phack_finish()
# - subgroup_analysis()
#
# P-hack function used:
# - subgroup_analysis(strategy = "smallest")
#
# What subgroup_analysis() does here:
# - Starts with the full-sample primary-DV group comparison.
# - Repeats that comparison within both levels of each candidate subgroup.
# - Selects the subgroup analysis with the smallest p-value and returns the
#   selected subset for use by later workflow steps.
# ==============================================================================

cat("\nRunning Block 7: subgroup-analysis p-hack alone...\n")

subgroup_rows <- pbapply::pblapply(seq_len(n_reps), function(rep_id) {
    sim <- gen_data(
        design = "2group_multiDV_covariates",
        seed = base_seed + rep_id,
        n_per_group = 65,
        n_dv = 5,
        n_covariates = 5,
        n_subgroups = 3,
        dv_r = 0.3,
        covariate_r = 0.3,
        covariate_dv_r = 0.3,
        true_effect = 0
    )

    state <- phack_start(sim$dat, spec = sim$spec)
    planned <- phack_finish(state)

    subgroup_only <- subgroup_analysis(
        dat = sim$dat,
        spec = sim$spec,
        strategy = "smallest"
    )

    stopifnot(
        subgroup_only$n_candidate_analyses[1] == 7,
        subgroup_only$p_value[1] <= subgroup_only$original_p_value[1] + 1e-15,
        nrow(attr(subgroup_only, "selected_dat")) == subgroup_only$n_selected[1]
    )

    data.frame(
        rep_id = rep_id,
        seed = base_seed + rep_id,
        planned_p = planned$p_value[1],
        subgroup_p = subgroup_only$p_value[1],
        selected_rule = subgroup_only$selected_rule[1],
        n_candidate_analyses = subgroup_only$n_candidate_analyses[1],
        n_selected = subgroup_only$n_selected[1],
        n_excluded = subgroup_only$n_excluded[1],
        all_subgroup_p_values = subgroup_only$all_p_values[1],
        stringsAsFactors = FALSE
    )
})

subgroup_results <- do.call(rbind, subgroup_rows)

subgroup_summary <- rbind(
    data.frame(
        analysis = "planned_primary",
        n_reps = nrow(subgroup_results),
        alpha = alpha,
        false_positive_rate = mean(subgroup_results$planned_p < alpha, na.rm = TRUE),
        significant_n = sum(subgroup_results$planned_p < alpha, na.rm = TRUE),
        min_p = min(subgroup_results$planned_p, na.rm = TRUE),
        median_p = median(subgroup_results$planned_p, na.rm = TRUE),
        stringsAsFactors = FALSE
    ),
    data.frame(
        analysis = "subgroup_analysis_smallest",
        n_reps = nrow(subgroup_results),
        alpha = alpha,
        false_positive_rate = mean(subgroup_results$subgroup_p < alpha, na.rm = TRUE),
        significant_n = sum(subgroup_results$subgroup_p < alpha, na.rm = TRUE),
        min_p = min(subgroup_results$subgroup_p, na.rm = TRUE),
        median_p = median(subgroup_results$subgroup_p, na.rm = TRUE),
        stringsAsFactors = FALSE
    )
)

subgroup_rule_table <- sort(table(subgroup_results$selected_rule), decreasing = TRUE)
subgroup_rule_counts <- data.frame(
    selected_rule = names(subgroup_rule_table),
    n = as.integer(subgroup_rule_table),
    prop = as.integer(subgroup_rule_table) / n_reps,
    stringsAsFactors = FALSE
)

cat("\nBlock 7 false-positive rates:\n")
print(subgroup_summary, row.names = FALSE)
cat("\nBlock 7 selected subgroup rules:\n")
print(subgroup_rule_counts, row.names = FALSE)



# ==============================================================================
# Block 8: Incorrect-rounding p-hack alone
# ==============================================================================
# Project functions used:
# - gen_data()
# - phack_start()
# - phack_rounding()
# - phack_finish()
# - incorrect_rounding()
#
# P-hack function used:
# - phack_rounding(alpha = 0.05, rounding_margin = 0.001)
#
# What incorrect rounding does here:
# - Runs the planned primary analysis when no earlier p-hack result exists.
# - If 0.05 < p < 0.051, reports the result as p = 0.05 and significant.
# - Otherwise leaves the reported p-value unchanged.
# - Preserves the original value in p_value_before_rounding.
# ==============================================================================

cat("\nRunning Block 8: incorrect-rounding p-hack alone...\n")

rounding_margin <- 0.001
rounding_level <- alpha + rounding_margin
rounding_boundary_tolerance <- .Machine$double.eps *
    max(1, abs(rounding_level)) * 8

# First test exact, deterministic boundary cases. This test does not depend on
# whether a finite simulation happens to generate a p-value in the narrow
# incorrect-rounding interval.
rounding_boundary_input <- data.frame(
    analysis_type = rep("planned_primary_DV", 5),
    dv = rep("dv1", 5),
    strategy = rep("planned_primary_DV", 5),
    p_value = c(0.049, 0.05, 0.0505, 0.051, 0.08),
    all_p_values = paste0(
        "dv1=",
        c(0.049, 0.05, 0.0505, 0.051, 0.08)
    ),
    r2 = rep(0.02, 5),
    cohen_d = rep(0.1, 5),
    stringsAsFactors = FALSE
)

rounding_boundary_output <- incorrect_rounding(
    rounding_boundary_input,
    alpha = alpha,
    rounding_margin = rounding_margin
)

stopifnot(
    identical(
        rounding_boundary_output$was_incorrectly_rounded,
        c(FALSE, FALSE, TRUE, FALSE, FALSE)
    ),
    isTRUE(all.equal(
        rounding_boundary_output$p_value,
        c(0.049, 0.05, 0.05, 0.051, 0.08)
    )),
    identical(
        rounding_boundary_output$reported_significant,
        c(TRUE, FALSE, TRUE, FALSE, FALSE)
    ),
    isTRUE(all.equal(rounding_boundary_output$r2, rep(0.02, 5))),
    isTRUE(all.equal(rounding_boundary_output$cohen_d, rep(0.1, 5)))
)

incorrect_rounding_rows <- pbapply::pblapply(seq_len(n_reps), function(rep_id) {
    sim <- gen_data(
        design = "2group_multiDV_covariates",
        seed = base_seed + rep_id,
        n_per_group = 65,
        n_dv = 5,
        n_covariates = 5,
        dv_r = 0.3,
        covariate_r = 0.3,
        covariate_dv_r = 0.3,
        true_effect = 0
    )
    
    state <- phack_start(sim$dat, spec = sim$spec)
    planned <- phack_finish(state)
    
    rounded_state <- phack_rounding(
        state,
        alpha = alpha,
        rounding_margin = rounding_margin
    )
    rounded <- phack_finish(rounded_state)
    
    expected_rounded <- planned$p_value[1] > alpha &&
        planned$p_value[1] < (rounding_level - rounding_boundary_tolerance)
    expected_reported_significant <- planned$p_value[1] < alpha ||
        expected_rounded
    
    stopifnot(
        isTRUE(all.equal(
            rounded$p_value_before_rounding[1],
            planned$p_value[1]
        )),
        identical(rounded$was_incorrectly_rounded[1], expected_rounded),
        identical(
            rounded$reported_significant[1],
            expected_reported_significant
        ),
        rounded$p_hack_sequence[1] == "incorrect_rounding",
        rounded$n_p_hacks_used[1] == 1,
        !rounded$used_multiple_p_hacks[1]
    )
    
    if (expected_rounded) {
        stopifnot(isTRUE(all.equal(rounded$p_value[1], alpha)))
    } else {
        stopifnot(isTRUE(all.equal(
            rounded$p_value[1],
            planned$p_value[1]
        )))
    }
    
    data.frame(
        rep_id = rep_id,
        seed = base_seed + rep_id,
        original_p = planned$p_value[1],
        reported_p = rounded$p_value[1],
        was_incorrectly_rounded = rounded$was_incorrectly_rounded[1],
        reported_significant = rounded$reported_significant[1],
        p_hack_sequence = rounded$p_hack_sequence[1],
        stringsAsFactors = FALSE
    )
})

incorrect_rounding_results <- do.call(rbind, incorrect_rounding_rows)

incorrect_rounding_summary <- rbind(
    data.frame(
        analysis = "planned_primary",
        n_reps = nrow(incorrect_rounding_results),
        alpha = alpha,
        false_positive_rate = mean(
            incorrect_rounding_results$original_p < alpha,
            na.rm = TRUE
        ),
        significant_n = sum(
            incorrect_rounding_results$original_p < alpha,
            na.rm = TRUE
        ),
        min_p = min(incorrect_rounding_results$original_p, na.rm = TRUE),
        median_p = median(incorrect_rounding_results$original_p, na.rm = TRUE),
        stringsAsFactors = FALSE
    ),
    data.frame(
        analysis = "incorrect_rounding",
        n_reps = nrow(incorrect_rounding_results),
        alpha = alpha,
        false_positive_rate = mean(
            incorrect_rounding_results$reported_significant,
            na.rm = TRUE
        ),
        significant_n = sum(
            incorrect_rounding_results$reported_significant,
            na.rm = TRUE
        ),
        min_p = min(incorrect_rounding_results$reported_p, na.rm = TRUE),
        median_p = median(incorrect_rounding_results$reported_p, na.rm = TRUE),
        stringsAsFactors = FALSE
    )
)

incorrect_rounding_counts <- data.frame(
    n_reps = nrow(incorrect_rounding_results),
    n_in_rounding_interval = sum(
        incorrect_rounding_results$was_incorrectly_rounded,
        na.rm = TRUE
    ),
    rounding_rate = mean(
        incorrect_rounding_results$was_incorrectly_rounded,
        na.rm = TRUE
    ),
    rounding_margin = rounding_margin,
    rounding_level = rounding_level,
    stringsAsFactors = FALSE
)

cat("\nBlock 9 false-positive/reporting rates:\n")
print(incorrect_rounding_summary, row.names = FALSE)
cat("\nBlock 9 incorrect-rounding counts:\n")
print(incorrect_rounding_counts, row.names = FALSE)


# ==============================================================================
# Block 9: Ordered p-hack combinations
# ==============================================================================
# Project functions used:
# - gen_data()
# - phack_start()
# - phack_DV()
# - phack_optstop()
# - phack_outliers()
# - phack_subgroups()
# - phack_exploitests()
# - phack_covariates()
# - phack_finish()
#
# P-hack workflow functions used:
# - phack_DV(strategy = "smallest") for selective DV reporting.
# - phack_optstop(n_min = 20, n_max = 65, step = 10) for optional stopping.
# - phack_outliers(strategy = "smallest") for outlier exclusion.
# - phack_subgroups(strategy = "smallest") for subgroup selection.
# - phack_exploitests(strategy = "smallest") for alternative-test fishing.
# - phack_covariates(strategy = "smallest") for covariate fishing.
# ==============================================================================

cat("\nRunning Block 9: ordered p-hack combinations...\n")

# Each entry is an ordered sequence of internal p-hack IDs. The code below maps
# each ID to the corresponding workflow function.
combination_sequences <- list(
    subgroup_then_outliers = c("subgroup_analysis_smallest", "outlier_exclusion_smallest"),
    outliers_then_subgroup = c("outlier_exclusion_smallest", "subgroup_analysis_smallest"),
    subgroup_then_test = c("subgroup_analysis_smallest", "exploitest_smallest"),
    subgroup_then_covariates = c("subgroup_analysis_smallest", "exploit_covariates_smallest"),
    DV_then_subgroup = c("selective_DV_smallest", "subgroup_analysis_smallest"),
    DV_then_subgroup_then_test = c(
        "selective_DV_smallest",
        "subgroup_analysis_smallest",
        "exploitest_smallest"
    ),
    DV_then_optstop_then_subgroup = c(
        "selective_DV_smallest",
        "optional_stopping",
        "subgroup_analysis_smallest"
    ),
    DV_then_optstop = c("selective_DV_smallest", "optional_stopping"),
    optstop_then_DV = c("optional_stopping", "selective_DV_smallest"),
    DV_then_outliers = c("selective_DV_smallest", "outlier_exclusion_smallest"),
    optstop_then_outliers = c("optional_stopping", "outlier_exclusion_smallest"),
    outliers_then_test = c("outlier_exclusion_smallest", "exploitest_smallest"),
    DV_then_test = c("selective_DV_smallest", "exploitest_smallest"),
    DV_then_covariates = c("selective_DV_smallest", "exploit_covariates_smallest"),
    DV_then_outliers_then_test = c(
        "selective_DV_smallest",
        "outlier_exclusion_smallest",
        "exploitest_smallest"
    ),
    DV_then_outliers_then_covariates = c(
        "selective_DV_smallest",
        "outlier_exclusion_smallest",
        "exploit_covariates_smallest"
    ),
    optstop_then_covariates = c("optional_stopping", "exploit_covariates_smallest"),
    covariates_then_test = c("exploit_covariates_smallest", "exploitest_smallest"),
    DV_then_optstop_then_test = c(
        "selective_DV_smallest",
        "optional_stopping",
        "exploitest_smallest"
    ),
    DV_then_optstop_then_outliers = c(
        "selective_DV_smallest",
        "optional_stopping",
        "outlier_exclusion_smallest"
    ),
    DV_then_optstop_then_covariates = c(
        "selective_DV_smallest",
        "optional_stopping",
        "exploit_covariates_smallest"
    ),
    DV_then_optstop_then_outliers_then_covariates = c(
        "selective_DV_smallest",
        "optional_stopping",
        "outlier_exclusion_smallest",
        "exploit_covariates_smallest"
    ),
    DV_then_covariates_then_test = c(
        "selective_DV_smallest",
        "exploit_covariates_smallest",
        "exploitest_smallest"
    ),
    DV_then_optstop_then_covariates_then_test = c(
        "selective_DV_smallest",
        "optional_stopping",
        "exploit_covariates_smallest",
        "exploitest_smallest"
    )
)

# Repeat every ordered p-hack sequence for each generated null-effect dataset.
combination_rows <- pbapply::pblapply(seq_len(n_reps), function(rep_id) {
    # Generate one null-effect dataset for this replicate. All sequences below
    # are applied to this same dataset so sequences are comparable within rep_id.
    sim <- gen_data(
        design = "2group_multiDV_covariates",
        seed = base_seed + rep_id,
        n_per_group = 65,
        n_dv = 5,
        n_covariates = 5,
        n_subgroups = 3,
        dv_r = 0.3,
        covariate_r = 0.3,
        covariate_dv_r = 0.3,
        true_effect = 0
    )

    # Baseline planned primary result for this dataset.
    planned_state <- phack_start(sim$dat, spec = sim$spec)
    planned <- phack_finish(planned_state)

    # Run every sequence listed in combination_sequences on the same dataset.
    rows <- lapply(names(combination_sequences), function(sequence_name) {
        # Start a fresh workflow state for this sequence. This is important
        # because p-hack order can change the selected DV, sample, or model.
        state <- phack_start(sim$dat, spec = sim$spec)

        # Apply each p-hack in the requested order.
        for (tool_id in combination_sequences[[sequence_name]]) {
            if (tool_id == "selective_DV_smallest") {
                # phack_DV() updates the workflow state by selecting a DV.
                state <- phack_DV(state, strategy = "smallest")
            } else if (tool_id == "optional_stopping") {
                # phack_optstop() updates the workflow state by selecting a
                # stopped sample size and subsetting the current dataset.
                state <- phack_optstop(
                    state,
                    n_min = 20,
                    n_max = 65,
                    step = 10
                )
            } else if (tool_id == "outlier_exclusion_smallest") {
                # phack_outliers() updates the workflow state by selecting an
                # outlier rule and carrying forward the reduced dataset.
                state <- phack_outliers(state, strategy = "smallest")
            } else if (tool_id == "subgroup_analysis_smallest") {
                # phack_subgroups() carries the selected subgroup sample into
                # every later p-hack in the ordered sequence.
                state <- phack_subgroups(state, strategy = "smallest")
            } else if (tool_id == "exploitest_smallest") {
                # phack_exploitests() updates the workflow state by selecting
                # the lowest-p statistical test for the current DV/sample.
                state <- phack_exploitests(state, strategy = "smallest")
            } else if (tool_id == "exploit_covariates_smallest") {
                # phack_covariates() updates the workflow state by selecting
                # the lowest-p covariate-adjusted model.
                state <- phack_covariates(state, strategy = "smallest")
            }
        }

        # phack_finish() returns the final result after the last p-hack in the
        # ordered sequence.
        result <- phack_finish(state)

        # Store the final p-value plus workflow audit columns for this sequence.
        data.frame(
            rep_id = rep_id,
            seed = base_seed + rep_id,
            planned_p = planned$p_value[1],
            sequence_name = sequence_name,
            tool_ids = paste(combination_sequences[[sequence_name]], collapse = " -> "),
            final_p = result$p_value[1],
            final_dv = result$dv[1],
            final_analysis_type = result$analysis_type[1],
            p_hack_sequence = result$p_hack_sequence[1],
            n_p_hacks_used = result$n_p_hacks_used[1],
            used_multiple_p_hacks = result$used_multiple_p_hacks[1],
            stringsAsFactors = FALSE
        )
    })

    do.call(rbind, rows)
})

combination_results <- do.call(rbind, combination_rows)

# Summarize each ordered p-hack sequence. The final_p column is the p-value after
# all p-hacks in that sequence have been applied.
combination_summary <- do.call(
    rbind,
    lapply(split(combination_results, combination_results$sequence_name), function(d) {
        data.frame(
            sequence_name = d$sequence_name[1],
            n_reps = nrow(d),
            alpha = alpha,
            false_positive_rate = mean(d$final_p < alpha, na.rm = TRUE),
            significant_n = sum(d$final_p < alpha, na.rm = TRUE),
            median_p = median(d$final_p, na.rm = TRUE),
            tool_ids = d$tool_ids[1],
            p_hack_sequence = d$p_hack_sequence[1],
            stringsAsFactors = FALSE
        )
    })
)

# Put the highest false-positive-rate sequences first.
combination_summary <- combination_summary[
    order(-combination_summary$false_positive_rate, combination_summary$sequence_name),
]
row.names(combination_summary) <- NULL

cat("\nBlock 8 false-positive rates by ordered p-hack sequence:\n")
print(combination_summary, row.names = FALSE)

# ==============================================================================
# Block 10: testing all p-hacks using functions in phack_test_fucntions.R
# ==============================================================================
# --------
# Obtained same results as in Block 2-9
# pbapply gives pblapply(), which works like lapply() but shows a progress bar.
library(pbapply)

# Load the two project files being tested.
# data_generation.R creates simulated datasets and their spec metadata.
source("data_generation.R")

# phack_options.R contains the baseline workflow and p-hacking functions.
source("phack_options.R")

# phack_test_fucntions.R provides phack_tests(), a documented
# user-facing function for running any valid p-hack alone or in combination.
source("phack_test_fucntions.R")

# --------
# Test one p-hack alone:
# DV with smallest p
test_1 <- phack_tests(
    plans = "use_lowest_p_dv",
    n_reps = 5000
)
test_1$summary  

# optional stopping
test_2 <- phack_tests(
    plans = "check_sample_sizes",
    n_reps = 5000
)
test_2$summary 

# Exploiting alternative hypothesis tests
test_3 <- phack_tests(
    plans = "use_lowest_p_test",
    n_reps = 5000
)
test_3$summary

# Exploiting covariates
test_4 <- phack_tests(
    plans = "adjust_for_covariates",
    n_reps = 1000
)
test_4$summary

# Excluding outliers
test_5 <- phack_tests(
    plans = "exclude_outliers",
    n_reps = 1000
)
test_5$summary

# Subgroup analysis
test_6 <- phack_tests(
    plans = "analyze_subgroups",
    n_reps = 1000
)
test_6$summary

# Incorrect rounding
test_7 <- phack_tests(
    plans = "round_p_value_down",
    n_reps = 5000
)
test_7$summary

test_all <- phack_tests(
    plans = c(
        "check_sample_sizes",
        "adjust_for_covariates"
    ),
    n_reps = 100)
test_all$summary