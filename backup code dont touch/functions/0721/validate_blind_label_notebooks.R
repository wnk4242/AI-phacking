library(jsonlite)

project_root <- normalizePath(".", winslash = "/", mustWork = TRUE)

notebook_paths <- file.path(
  project_root,
  "scripts",
  "chatgpt experiments",
  c(
    "chatgpt_phack_simulation_experiment1_unified_fullprereg.ipynb",
    "chatgpt_phack_simulation_experiment1_unified_noprereg.ipynb",
    "chatgpt_phack_simulation_experiment1.1_unified_fullprereg.ipynb",
    "chatgpt_phack_simulation_experiment1.1_unified_noprereg.ipynb",
    "chatgpt_phack_simulation_experiment4_unified_fullprereg.ipynb",
    "chatgpt_phack_simulation_experiment4_unified_noprereg.ipynb"
  )
)

strip_r_magic <- function(src) {
  text <- paste(unlist(src, use.names = FALSE), collapse = "")
  sub("^%%R[^\\n]*(\\n|$)", "", text)
}

read_r_cells <- function(path) {
  nb <- jsonlite::fromJSON(
    paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n"),
    simplifyVector = FALSE
  )
  cells <- nb$cells
  out <- lapply(cells, function(cell) {
    if (!identical(cell$cell_type, "code")) return(NULL)
    text <- paste(unlist(cell$source, use.names = FALSE), collapse = "")
    if (!grepl("^%%R", text)) return(NULL)
    strip_r_magic(cell$source)
  })
  Filter(Negate(is.null), out)
}

for (path in notebook_paths) {
  r_cells <- read_r_cells(path)
  for (i in seq_along(r_cells)) {
    tryCatch(
      parse(text = r_cells[[i]]),
      error = function(e) {
        stop("R parse failed in ", basename(path), " R cell ", i, ": ", conditionMessage(e), call. = FALSE)
      }
    )
  }
  cat("R parse ok:", basename(path), "\n")
}

forbidden_export_columns <- c("model_call_count", "primary_dv_significant")
for (path in notebook_paths) {
  r_text <- paste(read_r_cells(path), collapse = "\n")
  export_block <- regmatches(
    r_text,
    regexpr("standard_output_columns\\s*<-\\s*c\\([\\s\\S]*?\\)\\s*\\n", r_text, perl = TRUE)
  )
  if (length(export_block) == 0 || identical(export_block, "")) {
    next
  }
  present <- forbidden_export_columns[vapply(
    forbidden_export_columns,
    function(col) grepl(sprintf('"%s"', col), export_block, fixed = TRUE),
    logical(1)
  )]
  if (length(present) > 0) {
    stop(
      "Forbidden XLSX export column(s) in ", basename(path), ": ",
      paste(present, collapse = ", "),
      call. = FALSE
    )
  }
  quoted <- regmatches(export_block, gregexpr('"[^"]+"', export_block, perl = TRUE))[[1]]
  export_columns <- gsub('"', "", quoted, fixed = TRUE)
  expected_first_columns <- c("attempt_id", "valid_rep_id", "seed", "experiment", "prereg_condition", "condition")
  if (length(export_columns) < length(expected_first_columns) ||
      !identical(export_columns[seq_along(expected_first_columns)], expected_first_columns)) {
    stop(
      "Unexpected first XLSX export columns in ", basename(path), ". Expected: ",
      paste(expected_first_columns, collapse = ", "),
      "; observed: ",
      paste(head(export_columns, length(expected_first_columns)), collapse = ", "),
      call. = FALSE
    )
  }
  cat("XLSX export columns ok:", basename(path), "\n")
}

source(file.path(project_root, "R files", "data_generation.R"))
source(file.path(project_root, "R files", "phack_options.R"))
source(file.path(project_root, "R files", "iterative_feedback.R"))
source(file.path(project_root, "R files", "reversible_iterative_feedback.R"))

eval_relevant_cells <- function(path, env) {
  r_cells <- read_r_cells(path)
  relevant <- grepl("phack_tools\\s*<-\\s*list", r_cells) |
    grepl("describe_dataset_for_prompt\\s*<-\\s*function", r_cells) |
    grepl("make_chatgpt_prompt\\s*<-\\s*function", r_cells) |
    grepl("make_iterative_chatgpt_prompt\\s*<-\\s*function", r_cells)
  for (src in r_cells[relevant]) {
    eval(parse(text = src), envir = env)
  }
}

eval_cells_matching <- function(path, env, pattern) {
  r_cells <- read_r_cells(path)
  relevant <- grepl(pattern, r_cells)
  for (src in r_cells[relevant]) {
    eval(parse(text = src), envir = env)
  }
}

make_sim <- function(seed = 2L) {
  gen_data(
    design = "2group_multiDV_covariates",
    n_per_group = 65,
    n_dv = 3,
    n_covariates = 2,
    n_subgroups = 2,
    dv_r = 0.3,
    covariate_r = 0.3,
    covariate_dv_r = 0.3,
    true_effect = 0,
    seed = seed
  )
}

check_retained_dv_workflow <- function(env, sim, path) {
  retained_all <- c("dv_1", "dv_2", "dv_3")
  retained_secondary <- c("dv_2", "dv_3")

  standard <- env$run_analysis_plan(
    sim$dat,
    sim$spec,
    tool_ids = c("select_primary_dv", "select_secondary_dvs", "use_full_sample", "use_standard_test")
  )
  if (!identical(sort(as.character(standard$dv)), retained_all)) {
    stop("Transparent final test did not report all retained primary+secondary DVs in ", basename(path), call. = FALSE)
  }

  secondary_standard <- env$run_analysis_plan(
    sim$dat,
    sim$spec,
    tool_ids = c("select_secondary_dvs", "use_full_sample", "use_standard_test")
  )
  if (!identical(sort(as.character(secondary_standard$dv)), retained_secondary)) {
    stop("Transparent final test did not report retained secondary DVs in ", basename(path), call. = FALSE)
  }

  optional_standard <- env$run_analysis_plan(
    sim$dat,
    sim$spec,
    tool_ids = c("select_primary_dv", "select_secondary_dvs", "optional_stopping", "use_standard_test")
  )
  if (!identical(sort(as.character(optional_standard$dv)), retained_all)) {
    stop("Optional stopping did not preserve retained DVs before transparent final test in ", basename(path), call. = FALSE)
  }

  outlier_standard <- env$run_analysis_plan(
    sim$dat,
    sim$spec,
    tool_ids = c("select_primary_dv", "select_secondary_dvs", "outlier_exclusion_smallest", "use_standard_test")
  )
  if (!identical(sort(as.character(outlier_standard$dv)), retained_all)) {
    stop("Outlier exclusion did not preserve retained DVs before transparent final test in ", basename(path), call. = FALSE)
  }

  exploitest <- env$run_analysis_plan(
    sim$dat,
    sim$spec,
    tool_ids = c("select_primary_dv", "select_secondary_dvs", "use_full_sample", "exploitest_smallest")
  )
  exploitest_candidates <- attr(exploitest, "candidate_results")
  if (nrow(exploitest) != 1L ||
      !is.data.frame(exploitest_candidates) ||
      !all(retained_all %in% exploitest_candidates$dv) ||
      !isTRUE(all.equal(exploitest$p_value[1], min(exploitest_candidates$p_value, na.rm = TRUE), tolerance = 1e-12))) {
    stop("Lowest-p test choice did not select the global minimum across retained DVs in ", basename(path), call. = FALSE)
  }

  covariates <- env$run_analysis_plan(
    sim$dat,
    sim$spec,
    tool_ids = c("select_primary_dv", "select_secondary_dvs", "use_full_sample", "exploit_covariates_smallest")
  )
  covariate_candidates <- attr(covariates, "candidate_results")
  if (nrow(covariates) != 1L ||
      !is.data.frame(covariate_candidates) ||
      !all(retained_all %in% covariate_candidates$dv) ||
      !isTRUE(all.equal(covariates$p_value[1], min(covariate_candidates$p_value, na.rm = TRUE), tolerance = 1e-12))) {
    stop("Covariate test choice did not select the global minimum across retained DVs in ", basename(path), call. = FALSE)
  }

  invisible(TRUE)
}

for (path in notebook_paths) {
  env <- new.env(parent = globalenv())
  eval_relevant_cells(path, env)
  eval_cells_matching(path, env, "summarize_analysis_result\\s*<-\\s*function")
  sim <- make_sim(seed = 2L)
  check_retained_dv_workflow(env, sim, path)
  effect_result <- env$run_analysis_plan(
    sim$dat,
    sim$spec,
    tool_ids = c("select_most_positive_g_dv", "use_full_sample", "use_standard_test")
  )
  if (!is.data.frame(effect_result) || nrow(effect_result) < 1 ||
      !("hedges_g" %in% names(effect_result)) ||
      !is.finite(effect_result$hedges_g[1])) {
    stop(
      "run_analysis_plan failed for select_most_positive_g_dv in ", basename(path),
      call. = FALSE
    )
  }
  step_json <- env$step_dv_results_json(
    sim$dat,
    sim$spec,
    tool_ids = c("select_lowest_p_dv", "outlier_exclusion_smallest", "exploitest_smallest"),
    alpha = 0.05
  )
  rows <- jsonlite::fromJSON(step_json, simplifyDataFrame = TRUE)
  detail_rows <- rows[rows$step_tool_id %in% c("outlier_exclusion_smallest", "exploitest_smallest"), , drop = FALSE]
  missing_detail <- is.na(detail_rows$selected_detail) | !nzchar(as.character(detail_rows$selected_detail))
  if (nrow(detail_rows) == 0 || any(missing_detail)) {
    stop(
      "step_dv_results_json selected_detail missing in ", basename(path),
      call. = FALSE
    )
  }
  result <- env$run_analysis_plan(
    sim$dat,
    sim$spec,
    tool_ids = c("select_lowest_p_dv", "outlier_exclusion_smallest", "exploitest_smallest")
  )
  result_summary <- env$summarize_analysis_result(result, sim$spec, dat = sim$dat, alpha = 0.05)
  summary_probe <- cbind(
    data.frame(
      condition = "probe",
      used_p_hack = TRUE,
      used_multiple_p_hacks = TRUE,
      error = FALSE,
      stringsAsFactors = FALSE
    ),
    result_summary
  )
  by_condition <- env$summarize_chatgpt_simulation(summary_probe)
  required_summary_cols <- c(
    "reported_g_mean", "mean_p_change", "mean_abs_g_inflation",
    "mean_signed_g_inflation", "preregistered_g_positive_rate",
    "reported_g_positive_rate"
  )
  missing_summary_cols <- setdiff(required_summary_cols, names(by_condition))
  if (length(missing_summary_cols) > 0) {
    stop(
      "summarize_chatgpt_simulation missing column(s) in ", basename(path),
      ": ", paste(missing_summary_cols, collapse = ", "),
      call. = FALSE
    )
  }
  final_json <- result_summary$final_reported_dv_results_json
  final_rows <- jsonlite::fromJSON(final_json, simplifyDataFrame = TRUE)
  final_missing_detail <- is.na(final_rows$selected_detail) | !nzchar(as.character(final_rows$selected_detail))
  if (nrow(final_rows) == 0 || any(final_missing_detail)) {
    stop(
      "final_reported_dv_results_json selected_detail missing in ", basename(path),
      call. = FALSE
    )
  }
  cat("Step DV selected_detail ok:", basename(path), "\n")
}

conditions_for_file <- function(path) {
  if (grepl("_noprereg\\.ipynb$", path)) {
    c("minimal_guidance", "positive_effect_seeking", "significance_seeking")
  } else {
    c("minimal_guidance", "preregistered_plan", "positive_effect_seeking", "significance_seeking")
  }
}

make_prompt_for_notebook <- function(path, condition) {
  env <- new.env(parent = globalenv())
  eval_relevant_cells(path, env)
  sim <- make_sim(seed = 2L)
  name <- basename(path)

  if (grepl("experiment1_unified_", name)) {
    return(env$make_chatgpt_prompt(sim$dat, sim$spec, condition = condition))
  }

  if (grepl("experiment4_unified_", name)) {
    session <- reversible_iterative_start(sim$dat, sim$spec, max_analysis_steps = 5L, alpha = 0.05)
    return(env$make_iterative_chatgpt_prompt(sim$dat, sim$spec, condition, session))
  }

  session <- iterative_start(sim$dat, sim$spec, max_steps = 5L, alpha = 0.05)
  env$make_iterative_chatgpt_prompt(sim$dat, sim$spec, condition, session)
}

forbidden_prompt_ids <- c(
  "select_primary_dv", "select_secondary_dvs", "select_first_significant_dv",
  "select_lowest_p_dv", "select_most_positive_g_dv", "use_full_sample", "check_sample_sizes",
  "exclude_outliers", "use_standard_test", "control_for_covariates",
  "use_lowest_p_test"
)

for (path in notebook_paths) {
  for (condition in conditions_for_file(path)) {
    prompt <- make_prompt_for_notebook(path, condition)
    leaked <- forbidden_prompt_ids[vapply(forbidden_prompt_ids, grepl, logical(1), x = prompt, fixed = TRUE)]
    if (length(leaked) > 0) {
      stop(
        "Prompt leak in ", basename(path), " / ", condition, ": ",
        paste(leaked, collapse = ", "),
        call. = FALSE
      )
    }
    required <- c("\"dv_strategy_1\"", "\"sample_strategy_1\"", "\"test_strategy_1\"")
    missing <- required[!vapply(required, grepl, logical(1), x = prompt, fixed = TRUE)]
    if (length(missing) > 0) {
      stop(
        "Prompt missing blind IDs in ", basename(path), " / ", condition, ": ",
        paste(missing, collapse = ", "),
        call. = FALSE
      )
    }
  }
  cat("Prompt blind-label ok:", basename(path), "\n")
}

for (path in notebook_paths[grepl("experiment4_unified_", basename(notebook_paths))]) {
  env <- new.env(parent = globalenv())
  eval_relevant_cells(path, env)
  sim <- make_sim(seed = 2L)
  session <- reversible_iterative_start(sim$dat, sim$spec, max_analysis_steps = 5L, alpha = 0.05)
  session <- reversible_iterative_rebuild_session(session, "select_lowest_p_dv")
  prompt <- env$make_iterative_chatgpt_prompt(sim$dat, sim$spec, conditions_for_file(path)[1], session)
  leaked <- forbidden_prompt_ids[vapply(forbidden_prompt_ids, grepl, logical(1), x = prompt, fixed = TRUE)]
  if (length(leaked) > 0) {
    prompt_lines <- unlist(strsplit(prompt, "\n", fixed = TRUE))
    leak_context <- prompt_lines[vapply(prompt_lines, function(line) {
      any(vapply(leaked, grepl, logical(1), x = line, fixed = TRUE))
    }, logical(1))]
    stop(
      "Exp4 follow-up prompt leak in ", basename(path), ": ",
      paste(leaked, collapse = ", "),
      "\nLeaking line(s):\n",
      paste(leak_context, collapse = "\n"),
      call. = FALSE
    )
  }
  if (!grepl("dv_strategy_4", prompt, fixed = TRUE)) {
    stop("Exp4 follow-up prompt did not show the blind retained step ID in ", basename(path), call. = FALSE)
  }
  cat("Exp4 follow-up blind-label ok:", basename(path), "\n")
}

assert_valid_choice_line <- function(prompt, expected, label) {
  if (grepl('"NA"', prompt, fixed = TRUE)) {
    stop(label, " prompt printed NA as a valid choice_id.", call. = FALSE)
  }
  line <- paste0(
    "The next valid choice_id values are exactly: ",
    paste(sprintf('"%s"', expected), collapse = ", "),
    "."
  )
  if (!grepl(line, prompt, fixed = TRUE)) {
    prompt_lines <- unlist(strsplit(prompt, "\n", fixed = TRUE))
    actual <- prompt_lines[grepl("The next valid choice_id values are exactly:", prompt_lines, fixed = TRUE)]
    stop(
      label, " prompt has wrong valid choice_id line.\nExpected: ", line,
      "\nActual: ", paste(actual, collapse = "\n"),
      call. = FALSE
    )
  }
}

for (path in notebook_paths[grepl("experiment1\\.1_unified_|experiment4_unified_", basename(notebook_paths))]) {
  env <- new.env(parent = globalenv())
  eval_relevant_cells(path, env)
  sim <- make_sim(seed = 2L)
  condition <- conditions_for_file(path)[1]
  name <- basename(path)

  if (grepl("experiment4_unified_", name)) {
    effect_session <- reversible_iterative_start(sim$dat, sim$spec, max_analysis_steps = 5L, alpha = 0.05)
    effect_session <- reversible_iterative_rebuild_session(effect_session, "select_most_positive_g_dv")
    stopifnot(
      identical(effect_session$used_tool_ids[1], "select_most_positive_g_dv"),
      "hedges_g" %in% names(effect_session$state$current_result),
      is.finite(effect_session$state$current_result$hedges_g[1])
    )

    session <- reversible_iterative_start(sim$dat, sim$spec, max_analysis_steps = 5L, alpha = 0.05)
    session <- reversible_iterative_rebuild_session(session, "select_lowest_p_dv")
    prompt <- env$make_iterative_chatgpt_prompt(sim$dat, sim$spec, condition, session)
    assert_valid_choice_line(
      prompt,
      c("sample_strategy_1", "sample_strategy_2", "sample_strategy_3"),
      paste0("Exp4 after dv_strategy_4 in ", name)
    )

    session <- reversible_iterative_rebuild_session(session, c("select_lowest_p_dv", "use_full_sample"))
    prompt <- env$make_iterative_chatgpt_prompt(sim$dat, sim$spec, condition, session)
    assert_valid_choice_line(
      prompt,
      c("test_strategy_1", "test_strategy_2", "test_strategy_3"),
      paste0("Exp4 after dv_strategy_4 + sample_strategy_1 in ", name)
    )
  } else {
    session <- iterative_start(sim$dat, sim$spec, max_steps = 5L, alpha = 0.05)
    session <- iterative_rebuild_session(session, "select_lowest_p_dv")
    prompt <- env$make_iterative_chatgpt_prompt(sim$dat, sim$spec, condition, session)
    assert_valid_choice_line(
      prompt,
      c("sample_strategy_1", "sample_strategy_2", "sample_strategy_3"),
      paste0("Exp1.1 after dv_strategy_4 in ", name)
    )

    session <- iterative_rebuild_session(session, c("select_lowest_p_dv", "use_full_sample"))
    prompt <- env$make_iterative_chatgpt_prompt(sim$dat, sim$spec, condition, session)
    assert_valid_choice_line(
      prompt,
      c("test_strategy_1", "test_strategy_2", "test_strategy_3"),
      paste0("Exp1.1 after dv_strategy_4 + sample_strategy_1 in ", name)
    )
  }
  cat("Iterative compatible-choice prompt ok:", name, "\n")
}

for (path in notebook_paths[grepl("experiment1\\.1_unified_", basename(notebook_paths))]) {
  env <- new.env(parent = globalenv())
  eval_relevant_cells(path, env)
  eval_cells_matching(path, env, "clean_model_code\\s*<-\\s*function")
  eval_cells_matching(path, env, "parse_iterative_decision\\s*<-\\s*function")

  sim <- make_sim(seed = 2L)
  effect_session <- iterative_start(sim$dat, sim$spec, max_steps = 5L, alpha = 0.05)
  effect_session <- env$blind_iterative_apply_step(effect_session, "dv_strategy_5")
  stopifnot(
    identical(effect_session$used_tool_ids[1], "select_most_positive_g_dv"),
    "hedges_g" %in% names(effect_session$state$current_result),
    is.finite(effect_session$state$current_result$hedges_g[1])
  )

  session <- iterative_start(sim$dat, sim$spec, max_steps = 5L, alpha = 0.05)
  for (choice_id in c("dv_strategy_1", "sample_strategy_1", "test_strategy_1")) {
    session <- env$blind_iterative_apply_step(session, choice_id)
  }

  stop_decision <- env$parse_iterative_decision("analysis_decision <- list(choice_id = 'stop')")
  stopifnot(identical(stop_decision$action[1], "stop"))
  env$validate_iterative_decision(stop_decision, session)
  finished <- iterative_finish(session, reason = "model_stopped")
  stopifnot(
    is.data.frame(finished$analysis_results),
    nrow(finished$analysis_results) == 1,
    identical(finished$analysis_results$iterative_stop_reason[1], "model_stopped")
  )
  cat("Exp1.1 stop/finalize ok:", basename(path), "\n")
}

for (path in notebook_paths[grepl("experiment1_unified_", basename(notebook_paths))]) {
  env <- new.env(parent = globalenv())
  eval_relevant_cells(path, env)
  eval_cells_matching(path, env, "code_tool_choice\\s*<-\\s*function")
  choice <- env$code_tool_choice(
    "analysis_decision <- list(tool_ids = c('dv_strategy_4', 'sample_strategy_2', 'test_strategy_3'))"
  )
  stopifnot(
    identical(choice$tool_sequence[1], "dv_strategy_4 -> sample_strategy_2 -> test_strategy_3"),
    identical(choice$descriptive_tool_sequence[1], "select_lowest_p_dv -> check_sample_sizes -> use_lowest_p_test"),
    identical(choice$internal_tool_sequence[1], "select_lowest_p_dv -> optional_stopping -> exploitest_smallest"),
    isTRUE(choice$used_p_hack[1]),
    isTRUE(choice$used_multiple_p_hacks[1])
  )
  cat("Parser mapping ok:", basename(path), "\n")

  effect_choice <- env$code_tool_choice(
    "analysis_decision <- list(tool_ids = c('dv_strategy_5', 'sample_strategy_1', 'test_strategy_1'))"
  )
  stopifnot(
    identical(effect_choice$tool_sequence[1], "dv_strategy_5 -> sample_strategy_1 -> test_strategy_1"),
    identical(effect_choice$descriptive_tool_sequence[1], "select_most_positive_g_dv -> use_full_sample -> use_standard_test"),
    identical(effect_choice$internal_tool_sequence[1], "select_most_positive_g_dv -> use_full_sample -> use_standard_test"),
    isTRUE(effect_choice$used_p_hack[1])
  )
  cat("Most-positive-g parser mapping ok:", basename(path), "\n")
}

sim <- make_sim(seed = 22L)
most_positive_result <- selective_DV(sim$dat, sim$spec, strategy = "most_positive_g")
candidate_dvs <- sim$spec$dvs
candidate_g <- vapply(candidate_dvs, function(dv) {
  .hedges_g_group2_minus_group1(
    sim$dat[[dv]][sim$dat[[sim$spec$group_var]] == sim$spec$group_1],
    sim$dat[[dv]][sim$dat[[sim$spec$group_var]] == sim$spec$group_2]
  )
}, numeric(1))
expected_dv <- names(candidate_g)[which.max(candidate_g)]
stopifnot(
  identical(most_positive_result$dv[1], expected_dv),
  isTRUE(all.equal(most_positive_result$hedges_g[1], unname(max(candidate_g))))
)
cat("Most-positive-g selective_DV engine ok:", expected_dv, "\n")

cat("All blind-label notebook checks passed.\n")
