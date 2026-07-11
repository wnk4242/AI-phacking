# ==============================================================================
# Validation helpers for visualization traces
# ==============================================================================

validate_phack_grid_simulation <- function(simulation, tolerance = 1e-12) {
  problems <- character()
  frames <- simulation$frames

  required <- c(
    "rep_id", "stage_index", "tool_id", "baseline_p", "p_value",
    "reported_significant", "status", "selection_matches_candidate"
  )
  missing <- setdiff(required, names(frames))
  if (length(missing) > 0) {
    problems <- c(problems, paste("Missing frame columns:", paste(missing, collapse = ", ")))
  }

  expected_stages <- seq.int(0L, length(simulation$tool_ids))
  by_rep <- split(frames, frames$rep_id)
  for (rep_frames in by_rep) {
    if (!identical(as.integer(rep_frames$stage_index), expected_stages)) {
      problems <- c(problems, paste("Unexpected stage sequence for replicate", rep_frames$rep_id[1]))
    }
    if (length(unique(rep_frames$baseline_p[!is.na(rep_frames$baseline_p)])) > 1) {
      problems <- c(problems, paste("Baseline p-value changed within replicate", rep_frames$rep_id[1]))
    }
  }

  checked <- !is.na(frames$selection_matches_candidate)
  if (any(!frames$selection_matches_candidate[checked])) {
    bad <- frames[checked & !frames$selection_matches_candidate, c("rep_id", "tool_id")]
    problems <- c(
      problems,
      paste("Selected result does not match its candidate table:",
            paste(paste0("rep ", bad$rep_id, " ", bad$tool_id), collapse = "; "))
    )
  }

  candidates <- simulation$candidates
  if (nrow(candidates) > 0 && all(c("tool_id", "p_value", "selected") %in% names(candidates))) {
    smallest_tools <- c(
      "select_lowest_p_dv", "analyze_subgroups", "exclude_outliers",
      "use_lowest_p_test", "adjust_for_covariates"
    )
    groups <- split(candidates, interaction(candidates$rep_id, candidates$stage_index, drop = TRUE))
    for (group in groups) {
      if (group$tool_id[1] %in% smallest_tools) {
        selected_p <- group$p_value[group$selected]
        expected_p <- min(group$p_value, na.rm = TRUE)
        if (length(selected_p) != 1 || abs(selected_p - expected_p) > tolerance) {
          problems <- c(
            problems,
            paste("Smallest-p rule failed for replicate", group$rep_id[1], group$tool_id[1])
          )
        }
      }
      if (group$tool_id[1] == "check_sample_sizes") {
        significant <- which(!is.na(group$p_value) & group$p_value < simulation$alpha)
        expected_index <- if (length(significant) > 0) significant[1] else nrow(group)
        if (!isTRUE(group$selected[expected_index])) {
          problems <- c(problems, paste("Optional-stopping rule failed for replicate", group$rep_id[1]))
        }
      }
    }
  }

  data.frame(
    passed = length(problems) == 0,
    n_problems = length(problems),
    details = if (length(problems) == 0) "All trace invariants passed." else paste(unique(problems), collapse = " | "),
    stringsAsFactors = FALSE
  )
}
