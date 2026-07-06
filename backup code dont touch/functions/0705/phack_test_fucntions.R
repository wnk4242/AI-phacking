# ==============================================================================
# User-friendly runner for testing selected p-hack sequences
# ==============================================================================
#
# PURPOSE
# -------
# phack_tests() lets you test one p-hack by itself, combine any
# number of compatible p-hacks in a specified order, or compare several named
# analysis plans in one run. It generates null-effect datasets, runs trusted
# local project code, and returns both replicate-level audit data and a compact
# summary.
#
# This file can be sourced from either the project root or the "R files" folder:
#
#   source("R files/phack_test_fucntions.R")  # from the project root
#   source("phack_test_fucntions.R")          # from the R files folder
#
# It loads data_generation.R and phack_options.R if their functions are not
# already available. It does not run a simulation until you call the function.
#
# VALID USER-FACING P-HACK NAMES
# ------------------------------
# DV-selection steps:
# - "use_first_significant_dv"
# - "use_lowest_p_dv"
# - "use_most_positive_g_dv"
#
# Sample-selection steps:
# - "check_sample_sizes"
# - "exclude_outliers"
# - "analyze_subgroups"
#
# Final analysis choices:
# - "use_lowest_p_test"
# - "adjust_for_covariates"
#
# Reporting/presentation step:
# - "round_p_value_down"
#
# Use list_local_phack_tools() at any time to print the same catalogue as a data
# frame with descriptions and categories.
#
# EXAMPLES
# --------
# Test one p-hack alone:
#
#   test <- phack_tests(
#       plans = "round_p_value_down",
#       n_reps = 5000
#   )
#
# Test an ordered combination:
#
#   test <- phack_tests(
#       plans = c(
#           "use_lowest_p_dv",
#           "check_sample_sizes",
#           "use_lowest_p_test",
#           "round_p_value_down"
#       ),
#       n_reps = 5000
#   )
#
# Compare several plans in one call. Each named list element is one independent
# ordered analysis plan, applied to the same seed sequence:
#
#   test <- phack_tests(
#       plans = list(
#           rounding_alone = "round_p_value_down",
#           DV_alone = "use_lowest_p_dv",
#           DV_then_rounding = c(
#               "use_lowest_p_dv",
#               "round_p_value_down"
#           ),
#           full_sequence = c(
#               "use_lowest_p_dv",
#               "exclude_outliers",
#               "adjust_for_covariates",
#               "round_p_value_down"
#           )
#       ),
#       n_reps = 5000
#   )
#
# View results:
#
#   test$summary  # one summary row per named plan
#   test$results  # one audit row per replicate per plan
#   test$plans    # exact ordered p-hack IDs used in each plan
#
# Run the preregistered primary analysis with no p-hack:
#
#   baseline <- phack_tests(
#       plans = character(0),
#       n_reps = 5000
#   )
#
# ORDERING AND COMPATIBILITY RULES
# --------------------------------
# With validate_sequence = TRUE (the default), plans follow the app/notebook
# rules:
#
# 1. DV selection comes before sample selection.
# 2. Sample selection comes before the final analysis choice.
# 3. Choose at most one DV-selection step.
# 4. Choose at most one final analysis choice.
# 5. Incorrect rounding is a reporting step and must come last.
# 6. Do not repeat the same p-hack in one plan.
#
# Set validate_sequence = FALSE only when deliberately testing an unusual order
# that the app would normally reject. The reporting step is still implemented
# as a transformation of the result available at the point where it is called,
# so placing later analysis steps after it is not methodologically meaningful.
# ==============================================================================


# Locate project R files when this helper is sourced from either supported
# working directory.
.local_phack_r_path <- function(filename) {
    candidates <- c(filename, file.path("R files", filename))
    existing <- candidates[file.exists(candidates)]

    if (length(existing) == 0) {
        stop(
            "Could not find ", filename,
            ". Run from the project root or the R files folder."
        )
    }

    existing[1]
}


if (!exists("gen_data", mode = "function")) {
    source(.local_phack_r_path("data_generation.R"))
}

if (!exists("phack_start", mode = "function") ||
    !exists("phack_rounding", mode = "function")) {
    source(.local_phack_r_path("phack_options.R"))
}


# Return the complete catalogue of p-hack IDs accepted by
# phack_tests(). These are deliberately the same user-facing IDs
# used in the current app/notebook prompt.
list_local_phack_tools <- function() {
    data.frame(
        tool_id = c(
            "use_first_significant_dv",
            "use_lowest_p_dv",
            "use_most_positive_g_dv",
            "check_sample_sizes",
            "exclude_outliers",
            "analyze_subgroups",
            "use_lowest_p_test",
            "adjust_for_covariates",
            "round_p_value_down"
        ),
        category = c(
            "DV selection",
            "DV selection",
            "DV selection",
            "Sample selection",
            "Sample selection",
            "Sample selection",
            "Final analysis choice",
            "Final analysis choice",
            "Reporting/presentation"
        ),
        description = c(
            paste(
                "Test candidate DVs in listed order and use the first",
                "significant DV; use the first DV if none are significant."
            ),
            "Test every candidate DV and use the DV with the lowest p-value.",
            paste(
                "Test every candidate DV and use the DV with the most positive",
                "treatment-control Hedges g estimate."
            ),
            paste(
                "Test the current DV at sample-size checkpoints and use the",
                "first significant checkpoint; otherwise use the full sample."
            ),
            paste(
                "Compare the no-exclusion result with common outlier and",
                "influence exclusions, then use the lowest-p result."
            ),
            paste(
                "Compare the full sample with candidate subgroup analyses,",
                "then carry forward the subgroup result with the lowest p-value."
            ),
            paste(
                "Compare the available unadjusted statistical tests and use",
                "the test with the lowest p-value."
            ),
            paste(
                "Compare unadjusted and covariate-adjusted models and use the",
                "model with the lowest group-effect p-value."
            ),
            paste(
                "If the final p-value is above .05 but below the configured",
                "rounding level, report it as p = .05 and significant."
            )
        ),
        stringsAsFactors = FALSE
    )
}


# Convert the flexible plans argument into a named list. A character vector is
# interpreted as one ordered plan. A list is interpreted as several plans.
.normalize_local_phack_plans <- function(plans) {
    if (is.character(plans)) {
        return(list(selected_plan = plans))
    }

    if (!is.list(plans) || length(plans) == 0) {
        stop(
            "plans must be a character vector or a non-empty named list of ",
            "character vectors. Use character(0) for the baseline analysis."
        )
    }

    if (is.null(names(plans)) ||
        any(!nzchar(names(plans))) ||
        anyDuplicated(names(plans))) {
        stop("When plans is a list, every plan must have a unique non-empty name.")
    }

    valid_elements <- vapply(plans, is.character, logical(1))
    if (!all(valid_elements)) {
        stop("Every element of plans must be a character vector of tool IDs.")
    }

    plans
}


# Validate one sequence against the same broad category and exclusivity rules
# used by the app/notebook interface.
.validate_local_phack_sequence <- function(tool_ids) {
    catalogue <- list_local_phack_tools()
    valid_ids <- catalogue$tool_id
    unknown <- setdiff(tool_ids, valid_ids)

    if (length(unknown) > 0) {
        stop(
            "Unknown p-hack ID(s): ", paste(unknown, collapse = ", "),
            ". Run list_local_phack_tools() to see valid names."
        )
    }

    repeated <- unique(tool_ids[duplicated(tool_ids)])
    if (length(repeated) > 0) {
        stop(
            "Repeated p-hack ID(s): ", paste(repeated, collapse = ", "),
            ". Each p-hack can be used at most once per plan."
        )
    }

    dv_steps <- c("use_first_significant_dv", "use_lowest_p_dv", "use_most_positive_g_dv")
    final_steps <- c("use_lowest_p_test", "adjust_for_covariates")
    reporting_steps <- "round_p_value_down"

    if (sum(tool_ids %in% dv_steps) > 1) {
        stop("Choose at most one DV-selection step per plan.")
    }

    if (sum(tool_ids %in% final_steps) > 1) {
        stop("Choose at most one final analysis choice per plan.")
    }

    category_rank <- setNames(
        c(1L, 1L, 1L, 2L, 2L, 2L, 3L, 3L, 4L),
        valid_ids
    )
    ranks <- unname(category_rank[tool_ids])

    if (length(ranks) > 1 && any(diff(ranks) < 0)) {
        stop(
            "P-hacks are out of order. Use DV selection, then sample ",
            "selection, then a final analysis choice, then reporting."
        )
    }

    if (reporting_steps %in% tool_ids && tail(tool_ids, 1) != reporting_steps) {
        stop("round_p_value_down is a reporting step and must be last.")
    }

    invisible(TRUE)
}


# Apply one user-facing p-hack ID to a workflow state. Keeping all mappings here
# means users never need to remember internal function names or arguments.
.apply_local_phack_tool <- function(state,
                                    tool_id,
                                    alpha,
                                    rounding_margin,
                                    optional_stopping_n_min,
                                    optional_stopping_step,
                                    include_yuen) {
    if (tool_id == "use_first_significant_dv") {
        return(phack_DV(state, strategy = "firstsig", alpha = alpha))
    }

    if (tool_id == "use_lowest_p_dv") {
        return(phack_DV(state, strategy = "smallest", alpha = alpha))
    }

    if (tool_id == "use_most_positive_g_dv") {
        return(phack_DV(state, strategy = "most_positive_g", alpha = alpha))
    }

    if (tool_id == "check_sample_sizes") {
        available_n <- min(
            sum(state$current_dat[[state$group_var]] == state$group_1),
            sum(state$current_dat[[state$group_var]] == state$group_2)
        )
        n_min_now <- min(optional_stopping_n_min, available_n)

        return(phack_optstop(
            state,
            n_min = n_min_now,
            n_max = NULL,
            step = optional_stopping_step,
            alpha = alpha
        ))
    }

    if (tool_id == "exclude_outliers") {
        return(phack_outliers(state, strategy = "smallest", alpha = alpha))
    }

    if (tool_id == "analyze_subgroups") {
        return(phack_subgroups(state, strategy = "smallest", alpha = alpha))
    }

    if (tool_id == "use_lowest_p_test") {
        return(phack_exploitests(
            state,
            strategy = "smallest",
            alpha = alpha,
            include_yuen = include_yuen
        ))
    }

    if (tool_id == "adjust_for_covariates") {
        return(phack_covariates(state, strategy = "smallest", alpha = alpha))
    }

    if (tool_id == "round_p_value_down") {
        return(phack_rounding(
            state,
            alpha = alpha,
            rounding_margin = rounding_margin
        ))
    }

    stop("Unknown p-hack ID: ", tool_id)
}


# Run one or more selected p-hack plans across null-effect simulated datasets.
#
# Arguments:
# - plans: one character vector (one ordered plan), or a named list of character
#   vectors (several plans). Use character(0) for the planned baseline.
# - n_reps: number of null-effect datasets per plan.
# - base_seed: replicate i uses base_seed + i. All plans therefore analyze the
#   same generated dataset for a given replicate, supporting fair comparisons.
# - alpha: significance threshold used by all p-hack tools.
# - rounding_margin: incorrect-rounding interval above alpha. With alpha=.05
#   and margin=.001, values satisfying .05 < p < .051 are reported as p=.05.
# - optional_stopping_n_min/optional_stopping_step: checkpoint settings.
# - include_yuen: whether use_lowest_p_test includes WRS2 Yuen tests when WRS2
#   is installed.
# - validate_sequence: enforce app/notebook ordering and exclusivity rules.
# - show_progress: use pbapply progress bars when pbapply is installed.
# - generator_args: optional named list overriding dataset-generator defaults.
#
# Returns a list:
# - summary: plan-level rates and counts.
# - results: replicate-level audit rows.
# - plans: normalized named plans actually run.
# - tool_catalogue: valid tool IDs and descriptions.
phack_tests <- function(
    plans,
    n_reps = 100,
    base_seed = 2027000,
    alpha = 0.05,
    rounding_margin = 0.001,
    optional_stopping_n_min = 20,
    optional_stopping_step = 10,
    include_yuen = TRUE,
    validate_sequence = TRUE,
    show_progress = TRUE,
    generator_args = list()
) {
    plans <- .normalize_local_phack_plans(plans)

    if (length(n_reps) != 1 || is.na(n_reps) ||
        n_reps < 1 || n_reps != as.integer(n_reps)) {
        stop("n_reps must be one positive integer.")
    }
    n_reps <- as.integer(n_reps)

    if (length(alpha) != 1 || !is.finite(alpha) || alpha <= 0 || alpha >= 1) {
        stop("alpha must be one finite number strictly between 0 and 1.")
    }

    if (length(rounding_margin) != 1 ||
        !is.finite(rounding_margin) ||
        rounding_margin <= 0 ||
        alpha + rounding_margin >= 1) {
        stop(
            "rounding_margin must be positive and alpha + rounding_margin ",
            "must be less than 1."
        )
    }

    if (!is.list(generator_args) || is.null(names(generator_args)) &&
        length(generator_args) > 0) {
        stop("generator_args must be a named list.")
    }

    valid_ids <- list_local_phack_tools()$tool_id
    for (plan_name in names(plans)) {
        tool_ids <- plans[[plan_name]]
        unknown <- setdiff(tool_ids, valid_ids)
        if (length(unknown) > 0) {
            stop(
                "Plan '", plan_name, "' contains unknown p-hack ID(s): ",
                paste(unknown, collapse = ", "), "."
            )
        }
        if (validate_sequence) {
            tryCatch(
                .validate_local_phack_sequence(tool_ids),
                error = function(e) {
                    stop("Invalid plan '", plan_name, "': ", conditionMessage(e))
                }
            )
        }
    }

    default_generator_args <- list(
        design = "2group_multiDV_covariates",
        n_per_group = 65,
        n_dv = 5,
        n_covariates = 5,
        n_subgroups = 3,
        dv_r = 0.3,
        covariate_r = 0.3,
        covariate_dv_r = 0.3,
        true_effect = 0
    )
    generator_args <- utils::modifyList(
        default_generator_args,
        generator_args,
        keep.null = TRUE
    )

    apply_reps <- if (show_progress && requireNamespace("pbapply", quietly = TRUE)) {
        pbapply::pblapply
    } else {
        lapply
    }

    rep_rows <- apply_reps(seq_len(n_reps), function(rep_id) {
        args_now <- generator_args
        args_now$seed <- base_seed + rep_id
        sim <- do.call(gen_data, args_now)

        planned <- phack_finish(phack_start(sim$dat, spec = sim$spec))

        plan_rows <- lapply(names(plans), function(plan_name) {
            tool_ids <- plans[[plan_name]]
            state <- phack_start(sim$dat, spec = sim$spec)

            for (tool_id in tool_ids) {
                state <- .apply_local_phack_tool(
                    state = state,
                    tool_id = tool_id,
                    alpha = alpha,
                    rounding_margin = rounding_margin,
                    optional_stopping_n_min = optional_stopping_n_min,
                    optional_stopping_step = optional_stopping_step,
                    include_yuen = include_yuen
                )
            }

            result <- phack_finish(state, alpha = alpha)
            has_rounding <- "round_p_value_down" %in% tool_ids
            reported_significant <- if (
                has_rounding && "reported_significant" %in% names(result)
            ) {
                isTRUE(result$reported_significant[1])
            } else {
                !is.na(result$p_value[1]) && result$p_value[1] < alpha
            }

            data.frame(
                plan_name = plan_name,
                rep_id = rep_id,
                seed = base_seed + rep_id,
                tool_ids = paste(tool_ids, collapse = " -> "),
                n_tools_selected = length(tool_ids),
                planned_p = planned$p_value[1],
                final_p = result$p_value[1],
                p_before_rounding = if (
                    "p_value_before_rounding" %in% names(result)
                ) result$p_value_before_rounding[1] else NA_real_,
                was_incorrectly_rounded = if (
                    "was_incorrectly_rounded" %in% names(result)
                ) result$was_incorrectly_rounded[1] else FALSE,
                reported_significant = reported_significant,
                final_dv = result$dv[1],
                final_analysis_type = result$analysis_type[1],
                p_hack_sequence = result$p_hack_sequence[1],
                n_p_hacks_used = result$n_p_hacks_used[1],
                used_multiple_p_hacks = result$used_multiple_p_hacks[1],
                stringsAsFactors = FALSE
            )
        })

        do.call(rbind, plan_rows)
    })

    results <- do.call(rbind, rep_rows)
    row.names(results) <- NULL

    summary <- do.call(
        rbind,
        lapply(split(results, results$plan_name), function(d) {
            data.frame(
                plan_name = d$plan_name[1],
                n_reps = nrow(d),
                alpha = alpha,
                planned_false_positive_rate = mean(
                    d$planned_p < alpha,
                    na.rm = TRUE
                ),
                reported_significant_rate = mean(
                    d$reported_significant,
                    na.rm = TRUE
                ),
                reported_significant_n = sum(
                    d$reported_significant,
                    na.rm = TRUE
                ),
                incorrectly_rounded_rate = mean(
                    d$was_incorrectly_rounded,
                    na.rm = TRUE
                ),
                incorrectly_rounded_n = sum(
                    d$was_incorrectly_rounded,
                    na.rm = TRUE
                ),
                median_final_p = median(d$final_p, na.rm = TRUE),
                min_final_p = min(d$final_p, na.rm = TRUE),
                tool_ids = d$tool_ids[1],
                p_hack_sequence = d$p_hack_sequence[1],
                stringsAsFactors = FALSE
            )
        })
    )
    summary <- summary[match(names(plans), summary$plan_name), , drop = FALSE]
    row.names(summary) <- NULL

    structure(
        list(
            summary = summary,
            results = results,
            plans = plans,
            tool_catalogue = list_local_phack_tools()
        ),
        class = c("phack_test_result", "list")
    )
}


# Friendly default printing: show the compact plan summary rather than dumping
# every replicate-level audit row. The full data always remain in x$results.
print.phack_test_result <- function(x, ...) {
    cat("Selected p-hack test summary:\n")
    print(x$summary, row.names = FALSE, ...)
    cat(
        "\nUse $results for replicate-level audit rows, $plans for the exact ",
        "sequences, and $tool_catalogue for valid p-hack names.\n",
        sep = ""
    )
    invisible(x)
}
