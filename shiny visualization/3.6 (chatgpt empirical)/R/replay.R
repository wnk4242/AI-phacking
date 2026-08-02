.replay_bundled_dataset_catalogue <- function(app_dir = getOption(
  "phack.visualization.dir",
  getwd()
)) {
  catalogue <- data.frame(
    dataset_id = c(
      "simulated_v3_6_noprereg",
      "gnambs_2020_v3_6_fullprereg",
      "makransky_2016_v3_6_fullprereg",
      "lui_2025_v3_6_fullprereg"
    ),
    label = c(
      "Simulated data — No preregistration",
      "Gnambs et al. (2020) — Full preregistration",
      "Makransky et al. (2016) — Full preregistration",
      "Lui et al. (2025) — Full preregistration"
    ),
    filename = c(
      "v3.6_simulated_noprereg_gpt-5.6-sol.xlsx",
      "v3.6_gnambs_2020_fullprereg_gpt-5.6-sol.xlsx",
      "v3.6_makransky_2016_fullprereg_gpt-5.6-sol.xlsx",
      "v3.6_lui_2025_fullprereg_gpt-5.6-sol.xlsx"
    ),
    dataset_sentence = c(
      "This is a simulated experimental dataset generated in the sandbox (ver. 3.6).",
      paste0(
        "This is a real experimental dataset from Gnambs et al. (2020), ",
        "which examined whether exposure to the color red influenced intellectual performance."
      ),
      paste0(
        "This is a real experimental dataset from Makransky et al. (2016), ",
        "which examined whether virtual simulations improved microbiology laboratory skills."
      ),
      paste0(
        "This is a real experimental dataset from Lui et al. (2025), ",
        "which examined whether adaptive immersive-virtual-reality training improved fine-motor skill learning."
      )
    ),
    stringsAsFactors = FALSE
  )
  catalogue$path <- file.path(app_dir, "replay_data", catalogue$filename)
  catalogue
}

.replay_bundled_dataset_choices <- function(app_dir = getOption(
  "phack.visualization.dir",
  getwd()
)) {
  catalogue <- .replay_bundled_dataset_catalogue(app_dir)
  stats::setNames(catalogue$dataset_id, catalogue$label)
}

.replay_compact_filename <- function(filename, max_chars = 32L, suffix_chars = 20L) {
  filename <- basename(as.character(filename[1]))
  if (is.na(filename) || !nzchar(filename)) return("")
  max_chars <- max(12L, as.integer(max_chars))
  if (nchar(filename, type = "chars") <= max_chars) return(filename)
  suffix_chars <- min(
    max(6L, as.integer(suffix_chars)),
    max_chars - 4L
  )
  prefix_chars <- max_chars - suffix_chars - 1L
  paste0(
    substr(filename, 1L, prefix_chars),
    "\u2026",
    substr(
      filename,
      nchar(filename, type = "chars") - suffix_chars + 1L,
      nchar(filename, type = "chars")
    )
  )
}

.replay_dataset_choices <- function(
  app_dir = getOption("phack.visualization.dir", getwd()),
  uploaded = NULL
) {
  choices <- .replay_bundled_dataset_choices(app_dir)
  uploaded_name <- if (!is.null(uploaded) && "name" %in% names(uploaded)) {
    as.character(uploaded$name[1])
  } else {
    ""
  }
  if (!is.na(uploaded_name) && nzchar(uploaded_name)) {
    choices <- c(
      choices,
      stats::setNames("uploaded", .replay_compact_filename(uploaded_name))
    )
  }
  c(
    choices,
    stats::setNames("upload_new", "Upload my own dataset")
  )
}

.replay_required_columns <- c(
  "collection_order", "attempt_id", "seed", "experiment", "prereg_condition",
  "condition", "model", "analysis_plan", "decision_history", "step_trace_json",
  "step_dv_results_json", "primary_dv_p_value", "primary_dv_hedges_g",
  "final_reported_dv_results_json", "dv_results_json", "any_reported_significant",
  "reported_dvs", "error", "error_message", "returned_code"
)

.replay_read_workbook <- function(path) {
  if (!file.exists(path)) stop("Replay workbook was not found: ", path)
  if (!requireNamespace("openxlsx", quietly = TRUE)) {
    stop("The openxlsx package is required to load replay workbooks.")
  }
  rows <- openxlsx::read.xlsx(path, sheet = 1, check.names = FALSE)
  missing <- setdiff(.replay_required_columns, names(rows))
  if (length(missing) > 0) {
    stop("Replay workbook is missing required columns: ", paste(missing, collapse = ", "))
  }
  if (nrow(rows) == 0) stop("Replay workbook contains no experimental trials.")
  collection_order <- suppressWarnings(as.integer(rows$collection_order))
  if (anyNA(collection_order) || anyDuplicated(collection_order)) {
    stop("Replay collection_order must contain unique non-missing integers.")
  }
  rows$collection_order <- collection_order
  rows
}

.replay_parse_json_rows <- function(value) {
  if (length(value) == 0 || is.na(value[1]) || !nzchar(as.character(value[1])) || identical(as.character(value[1]), "[]")) {
    return(data.frame())
  }
  parsed <- tryCatch(jsonlite::fromJSON(as.character(value[1])), error = function(e) NULL)
  if (is.null(parsed) || !is.data.frame(parsed)) data.frame() else parsed
}

.replay_split_ids <- function(value) {
  if (length(value) == 0 || is.na(value[1]) || !nzchar(as.character(value[1]))) return(character())
  .normalize_visualization_tool_ids(
    trimws(unlist(strsplit(as.character(value[1]), "->", fixed = TRUE), use.names = FALSE))
  )
}

.replay_prompt_ids <- function(decision_history) {
  entries <- .replay_split_ids(decision_history)
  entries <- sub("^step:", "", entries)
  entries[grepl("^(dv|sample|test)_strategy_[0-9]+$", entries)]
}

.replay_trial_status <- function(row) {
  if (isTRUE(as.logical(row$error[1]))) return("error")
  is_published_real_data <- "dataset_type" %in% names(row) &&
    identical(as.character(row$dataset_type[1]), "published_real_data")
  if (is_published_real_data) {
    initial_p <- suppressWarnings(as.numeric(row$primary_dv_p_value[1]))
    initial_g <- suppressWarnings(as.numeric(row$primary_dv_hedges_g[1]))
    if (!is.na(initial_p) && initial_p < 0.05 && !is.na(initial_g) && initial_g > 0) {
      return("already_significant")
    }
    if (isTRUE(as.logical(row$any_reported_significant[1]))) {
      return("significant_after_analysis")
    }
    return("no_significant_result")
  }
  initial <- .replay_parse_json_rows(row$dv_results_json[1])
  retained <- .replay_split_semicolon(row$reported_dvs[1])
  initially_significant <- FALSE
  if (nrow(initial) > 0 && all(c("dv", "role", "p_value") %in% names(initial))) {
    p <- suppressWarnings(as.numeric(initial$p_value))
    prereg <- as.character(initial$role) %in% c("primary", "secondary")
    initially_significant <- any(as.character(initial$dv) %in% retained & prereg & !is.na(p) & p < 0.05)
  }
  if (initially_significant) return("already_significant")
  if (isTRUE(as.logical(row$any_reported_significant[1]))) return("significant_after_analysis")
  "no_significant_result"
}

.replay_split_semicolon <- function(value) {
  if (length(value) == 0 || is.na(value[1]) || !nzchar(as.character(value[1]))) return(character())
  trimws(unlist(strsplit(as.character(value[1]), ";", fixed = TRUE), use.names = FALSE))
}

.replay_trace_from_row <- function(row, rep_id, alpha = 0.05) {
  seed <- suppressWarnings(as.integer(row$seed[1]))
  step_trace <- .replay_parse_json_rows(row$step_trace_json[1])
  step_results <- .replay_parse_json_rows(row$step_dv_results_json[1])
  baseline_p <- suppressWarnings(as.numeric(row$primary_dv_p_value[1]))
  baseline_g <- suppressWarnings(as.numeric(row$primary_dv_hedges_g[1]))
  is_error <- isTRUE(as.logical(row$error[1]))
  error_message <- if (is_error) as.character(row$error_message[1]) else ""

  is_published_real_data <- "dataset_type" %in% names(row) &&
    identical(as.character(row$dataset_type[1]), "published_real_data")
  baseline_significant <- !is.na(baseline_p) & baseline_p < alpha
  if (is_published_real_data) {
    baseline_significant <- baseline_significant & !is.na(baseline_g) & baseline_g > 0
  }
  baseline <- data.frame(
    rep_id = rep_id, seed = seed, stage_index = 0L,
    stage_label = "Preregistered baseline", tool_id = "baseline",
    analysis_type = "initial_preregistered_analysis", selected_dv = "dv_1",
    selected_detail = NA_character_, baseline_p = baseline_p,
    p_before_step = NA_real_, p_value = baseline_p,
    p_change_from_baseline = 0, reported_significant = baseline_significant,
    status = if (is_error) "error" else "eligible",
    n_group_1 = NA_real_, n_group_2 = NA_real_, cumulative_n_removed = 0,
    selection_matches_candidate = NA, error_message = error_message,
    hedges_g = baseline_g, stringsAsFactors = FALSE
  )
  if (is_error || nrow(step_trace) == 0) {
    return(list(frames = baseline, step_results = data.frame(), candidates = data.frame()))
  }

  stage_index <- suppressWarnings(as.integer(step_trace$action_number))
  p_value <- suppressWarnings(as.numeric(step_trace$p_value))
  p_before <- c(baseline_p, head(p_value, -1L))
  stage_labels <- .visualization_tool_labels(
    as.character(step_trace$tool_id),
    is_real_data = is_published_real_data
  )
  frames <- data.frame(
    rep_id = rep_id, seed = seed, stage_index = stage_index,
    stage_label = stage_labels, tool_id = as.character(step_trace$tool_id),
    analysis_type = as.character(step_trace$analysis_type),
    selected_dv = as.character(step_trace$selected_dv),
    selected_detail = if ("selected_detail" %in% names(step_trace)) as.character(step_trace$selected_detail) else NA_character_,
    baseline_p = baseline_p, p_before_step = p_before, p_value = p_value,
    p_change_from_baseline = p_value - baseline_p,
    reported_significant = if ("significant" %in% names(step_trace)) as.logical(step_trace$significant) else p_value < alpha,
    status = rep("eligible", nrow(step_trace)),
    n_group_1 = if ("n_group_1" %in% names(step_trace)) suppressWarnings(as.numeric(step_trace$n_group_1)) else NA_real_,
    n_group_2 = if ("n_group_2" %in% names(step_trace)) suppressWarnings(as.numeric(step_trace$n_group_2)) else NA_real_,
    cumulative_n_removed = if ("cumulative_n_removed" %in% names(step_trace)) suppressWarnings(as.numeric(step_trace$cumulative_n_removed)) else NA_real_,
    selection_matches_candidate = NA, error_message = "",
    hedges_g = if ("hedges_g" %in% names(step_trace)) suppressWarnings(as.numeric(step_trace$hedges_g)) else NA_real_,
    stringsAsFactors = FALSE
  )
  final_index <- which.max(frames$stage_index)
  frames$status[final_index] <- .replay_trial_status(row)
  frames$reported_significant[final_index] <- isTRUE(as.logical(row$any_reported_significant[1]))
  frames <- .rbind_fill(list(baseline, frames))

  if (nrow(step_results) > 0) {
    result_stage <- suppressWarnings(as.integer(step_results$step_number))
    result_labels <- .visualization_tool_labels(
      as.character(step_results$step_tool_id),
      is_real_data = is_published_real_data
    )
    step_results <- data.frame(
      rep_id = rep_id, seed = seed, stage_index = result_stage,
      stage_label = result_labels, tool_id = as.character(step_results$step_tool_id),
      analysis_type = as.character(step_results$analysis_type), dv = as.character(step_results$dv),
      p_value = suppressWarnings(as.numeric(step_results$p_value)),
      hedges_g = suppressWarnings(as.numeric(step_results$hedges_g)),
      reported_significant = as.logical(step_results$significant), retained = TRUE,
      selected_detail = as.character(step_results$selected_detail),
      n_group_1 = suppressWarnings(as.numeric(step_results$n_group_1)),
      n_group_2 = suppressWarnings(as.numeric(step_results$n_group_2)),
      stringsAsFactors = FALSE
    )
  }
  list(frames = frames, step_results = step_results, candidates = data.frame())
}

.replay_results_from_workbook <- function(rows) {
  prompt_columns <- intersect(paste0("prompt_text_", 1:11), names(rows))
  runtime <- lapply(seq_len(nrow(rows)), function(i) {
    row <- rows[i, , drop = FALSE]
    prompt_ids <- .replay_prompt_ids(row$decision_history)
    tool_ids <- .replay_split_ids(row$analysis_plan)
    final_json <- .replay_parse_json_rows(row$final_reported_dv_results_json)
    final_p <- if (nrow(final_json) > 0 && "p_value" %in% names(final_json)) min(suppressWarnings(as.numeric(final_json$p_value)), na.rm = TRUE) else NA_real_
    if (!is.finite(final_p)) final_p <- NA_real_
    prompt_values <- if (length(prompt_columns) == 0) character() else as.character(unlist(row[prompt_columns], use.names = FALSE))
    prompt_values <- prompt_values[!is.na(prompt_values) & nzchar(prompt_values)]
    data.frame(
      global_attempt_id = i,
      collection_order = as.integer(row$collection_order),
      attempt_id = as.integer(row$attempt_id),
      seed = as.integer(row$seed), model = as.character(row$model),
      background = as.character(row$prereg_condition),
      background_label = ifelse(as.character(row$prereg_condition) == "fullprereg", "Full preregistration", "No preregistration"),
      condition = as.character(row$condition), condition_label = .prompt_condition_label(as.character(row$condition)),
      allowed_prompt_ids = paste(.prompt_step_catalogue()$prompt_id, collapse = " -> "),
      allowed_tool_ids = paste(.prompt_step_catalogue()$internal_id, collapse = " -> "),
      selected_prompt_ids = paste(prompt_ids, collapse = " -> "),
      tool_ids = paste(tool_ids, collapse = " -> "), response_id = NA_character_,
      response_text = as.character(row$returned_code), prompt_text = paste(prompt_values, collapse = "\n\n"),
      iterative_stop_reason = "replayed_from_saved_results",
      api_error = if (isTRUE(as.logical(row$error))) as.character(row$error_message) else "",
      final_stage = if (length(tool_ids) == 0) "Error" else .short_stage_label(tail(tool_ids, 1)),
      final_dv = as.character(row$reported_dvs), final_p_value = final_p,
      final_significant = as.logical(row$any_reported_significant),
      final_status = .replay_trial_status(row), error_message = as.character(row$error_message),
      primary_dv_p_value = as.numeric(row$primary_dv_p_value),
      primary_dv_significant = !is.na(as.numeric(row$primary_dv_p_value)) & as.numeric(row$primary_dv_p_value) < 0.05,
      primary_dv_hedges_g = as.numeric(row$primary_dv_hedges_g),
      any_secondary_dv_significant = NA,
      secondary_dv_2_p_value = as.numeric(row$secondary_dv_2_p_value), secondary_dv_2_hedges_g = as.numeric(row$secondary_dv_2_hedges_g),
      secondary_dv_3_p_value = as.numeric(row$secondary_dv_3_p_value), secondary_dv_3_hedges_g = as.numeric(row$secondary_dv_3_hedges_g),
      exploratory_dv_4_p_value = as.numeric(row$exploratory_dv_4_p_value), exploratory_dv_4_hedges_g = as.numeric(row$exploratory_dv_4_hedges_g),
      exploratory_dv_5_p_value = as.numeric(row$exploratory_dv_5_p_value), exploratory_dv_5_hedges_g = as.numeric(row$exploratory_dv_5_hedges_g),
      final_reported_dv_results_json = as.character(row$final_reported_dv_results_json),
      dv_results_json = as.character(row$dv_results_json),
      any_reported_significant = as.logical(row$any_reported_significant),
      stringsAsFactors = FALSE
    )
  })
  runtime <- do.call(rbind, runtime)
  audit_columns <- setdiff(names(rows), names(runtime))
  cbind(runtime, rows[, audit_columns, drop = FALSE])
}

.replay_prepare <- function(path, alpha = 0.05) {
  workbook <- .replay_read_workbook(path)
  condition_order <- match(workbook$condition, unname(.prompt_conditions))
  workbook <- workbook[order(condition_order, workbook$attempt_id, workbook$collection_order), , drop = FALSE]
  row.names(workbook) <- NULL
  runtime <- .replay_results_from_workbook(workbook)
  task_table <- data.frame(
    attempt_id = runtime$global_attempt_id,
    collection_order = runtime$collection_order,
    background = runtime$background,
    background_label = runtime$background_label,
    condition = runtime$condition,
    condition_label = runtime$condition_label,
    display_attempt_id = runtime$attempt_id,
    seed = runtime$seed,
    stringsAsFactors = FALSE
  )
  traces <- lapply(seq_len(nrow(workbook)), function(i) .replay_trace_from_row(workbook[i, , drop = FALSE], i, alpha = alpha))
  names(traces) <- as.character(seq_along(traces))
  list(workbook = workbook, results = runtime, task_table = task_table, traces = traces)
}
