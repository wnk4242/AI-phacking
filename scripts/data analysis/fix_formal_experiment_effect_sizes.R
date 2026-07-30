# Correct effect-size metadata in the completed formal experiment workbooks.
#
# This script does not make OpenAI API calls and never overwrites the original
# XLSX files. It regenerates each simulated dataset from its saved seed, replays
# the saved analysis path with trusted R functions, and adds:
#   - raw_hedges_g: the retained-sample standardized group difference;
#   - matched_effect_size: the effect size corresponding to the selected test;
#   - matched_effect_size_type: the definition of that matched effect size.
#
# Default output:
#   Results/raw results/chatgpt excel results/
#     formal effect size corrections/<experiment>/<model>/
#       <original filename>_correction.xlsx

suppressPackageStartupMessages({
  if (!requireNamespace("openxlsx", quietly = TRUE)) {
    stop("Package 'openxlsx' is required.")
  }
  if (!requireNamespace("jsonlite", quietly = TRUE)) {
    stop("Package 'jsonlite' is required.")
  }
  if (!requireNamespace("zip", quietly = TRUE)) {
    stop("Package 'zip' is required.")
  }
})

find_project_root <- function(start = getwd()) {
  current <- normalizePath(start, winslash = "/", mustWork = TRUE)
  repeat {
    if (
      file.exists(file.path(current, "R files", "data_generation.R")) &&
        file.exists(file.path(current, "R files", "phack_options.R"))
    ) {
      return(current)
    }
    parent <- dirname(current)
    if (identical(parent, current)) {
      stop("Could not locate the AI phacking project root.")
    }
    current <- parent
  }
}

project_root <- find_project_root()
source(file.path(project_root, "R files", "data_generation.R"), local = FALSE)
source(file.path(project_root, "R files", "phack_options.R"), local = FALSE)

input_root <- file.path(
  project_root, "Results", "raw results", "chatgpt excel results"
)
output_root <- file.path(input_root, "formal effect size corrections")

args <- commandArgs(trailingOnly = TRUE)
file_limit <- Inf
repair_existing_only <- FALSE
for (arg in args) {
  if (startsWith(arg, "--input-root=")) {
    input_root <- sub("^--input-root=", "", arg)
  } else if (startsWith(arg, "--output-root=")) {
    output_root <- sub("^--output-root=", "", arg)
  } else if (startsWith(arg, "--limit=")) {
    file_limit <- suppressWarnings(as.integer(sub("^--limit=", "", arg)))
    if (!is.finite(file_limit) || file_limit < 1L) {
      stop("--limit must be a positive integer.")
    }
  } else if (identical(arg, "--repair-existing")) {
    repair_existing_only <- TRUE
  }
}

input_root <- normalizePath(input_root, winslash = "/", mustWork = TRUE)
dir.create(output_root, recursive = TRUE, showWarnings = FALSE)
output_root <- normalizePath(output_root, winslash = "/", mustWork = TRUE)

relative_to <- function(path, root) {
  normalized <- normalizePath(path, winslash = "/", mustWork = TRUE)
  prefix <- paste0(normalizePath(root, winslash = "/", mustWork = TRUE), "/")
  if (!startsWith(normalized, prefix)) return(basename(normalized))
  substring(normalized, nchar(prefix) + 1L)
}

formal_pattern <- paste0(
  "^experiment[12]/gpt-[^/]+/",
  "chatgpt_phack_simulation_experiment[14]_unified_",
  "(fullprereg|noprereg)_results_[0-9_]+\\.xlsx$"
)

files <- list.files(
  input_root,
  pattern = "\\.xlsx$",
  recursive = TRUE,
  full.names = TRUE
)
relative_paths <- vapply(files, relative_to, character(1), root = input_root)
keep <- grepl(formal_pattern, relative_paths)
files <- files[keep]
relative_paths <- relative_paths[keep]
order_index <- order(relative_paths)
files <- files[order_index]
relative_paths <- relative_paths[order_index]
if (is.finite(file_limit) && length(files) > file_limit) {
  files <- files[seq_len(file_limit)]
  relative_paths <- relative_paths[seq_len(file_limit)]
}

if (length(files) == 0) {
  stop("No formal experiment workbooks were found under: ", input_root)
}

is_true <- function(x) {
  tolower(trimws(as.character(x))) %in% c("true", "t", "1", "yes")
}

parse_json_rows <- function(value) {
  if (length(value) == 0 || is.na(value) || !nzchar(trimws(value))) {
    return(data.frame())
  }
  parsed <- tryCatch(
    jsonlite::fromJSON(value, simplifyDataFrame = TRUE),
    error = function(e) NULL
  )
  if (is.null(parsed)) return(data.frame())
  if (is.data.frame(parsed)) return(parsed)
  if (is.list(parsed) && length(parsed) == 0) return(data.frame())
  as.data.frame(parsed, stringsAsFactors = FALSE)
}

to_json_rows <- function(rows) {
  if (!is.data.frame(rows) || nrow(rows) == 0) return("[]")
  as.character(jsonlite::toJSON(
    rows,
    dataframe = "rows",
    auto_unbox = TRUE,
    na = "null",
    digits = NA
  ))
}

split_analysis_plan <- function(plan) {
  if (length(plan) == 0 || is.na(plan) || !nzchar(trimws(plan))) {
    return(character(0))
  }
  plan <- gsub("&gt;", ">", as.character(plan), fixed = TRUE)
  steps <- trimws(strsplit(plan, "->", fixed = TRUE)[[1]])
  steps[nzchar(steps)]
}

generate_formal_dataset <- function(seed) {
  gen_data(
    design = "2group_multiDV_covariates",
    n_per_group = 65,
    n_dv = 5,
    n_covariates = 2,
    n_subgroups = 2,
    dv_r = 0.3,
    covariate_r = 0.3,
    covariate_dv_r = 0.3,
    true_effect = 0,
    seed = as.integer(seed)
  )
}

apply_saved_step <- function(state, step_id) {
  switch(
    step_id,
    select_primary_dv = phack_select_primary_dv(state),
    select_secondary_dvs = phack_select_secondary_dvs(state),
    select_lowest_p_dv = phack_DV(state, strategy = "smallest"),
    select_most_positive_g_dv = phack_DV(
      state,
      strategy = "most_positive_g"
    ),
    use_full_sample = phack_use_full_sample(state),
    check_sample_sizes = phack_optstop(state, n_min = 20, step = 10),
    optional_stopping = phack_optstop(state, n_min = 20, step = 10),
    exclude_outliers = phack_outliers(state, strategy = "smallest"),
    use_standard_test = phack_use_standard_test(state),
    control_for_covariates = phack_covariates(
      state,
      strategy = "smallest"
    ),
    use_lowest_p_test = phack_exploitests(
      state,
      strategy = "smallest"
    ),
    stop("Unsupported saved analysis step: ", step_id)
  )
}

replay_saved_plan <- function(seed, plan) {
  simulation <- generate_formal_dataset(seed)
  state <- phack_start(simulation$dat, spec = simulation$spec)
  step_ids <- split_analysis_plan(plan)
  states <- vector("list", length(step_ids))
  if (length(step_ids) > 0) {
    for (i in seq_along(step_ids)) {
      state <- apply_saved_step(state, step_ids[[i]])
      states[[i]] <- state
    }
  }
  list(
    simulation = simulation,
    step_ids = step_ids,
    states = states,
    final_state = state
  )
}

result_selected_detail <- function(result) {
  if (!is.data.frame(result) || nrow(result) == 0) return(character(0))
  out <- rep(NA_character_, nrow(result))
  for (name in c(
    "selected_detail", "selected_method", "selected_model",
    "selected_rule", "stopped_n_per_group"
  )) {
    if (!name %in% names(result)) next
    values <- as.character(result[[name]])
    values[is.na(values) | !nzchar(values)] <- NA_character_
    fill <- is.na(out) & !is.na(values)
    out[fill] <- values[fill]
  }
  out
}

effect_metadata <- function(state) {
  result <- state$current_result
  if (!is.data.frame(result) || nrow(result) == 0) return(data.frame())
  dvs <- as.character(result$dv)
  group <- state$current_dat[[state$group_var]]
  fallback_raw <- vapply(dvs, function(dv) {
    .hedges_g_group2_minus_group1(
      state$current_dat[group == state$group_1, dv],
      state$current_dat[group == state$group_2, dv]
    )
  }, numeric(1))
  raw <- if ("raw_hedges_g" %in% names(result)) {
    suppressWarnings(as.numeric(result$raw_hedges_g))
  } else if ("hedges_g" %in% names(result)) {
    suppressWarnings(as.numeric(result$hedges_g))
  } else {
    fallback_raw
  }
  raw[!is.finite(raw)] <- fallback_raw[!is.finite(raw)]
  matched <- if ("matched_effect_size" %in% names(result)) {
    suppressWarnings(as.numeric(result$matched_effect_size))
  } else {
    raw
  }
  matched_type <- if ("matched_effect_size_type" %in% names(result)) {
    as.character(result$matched_effect_size_type)
  } else {
    rep("hedges_g", nrow(result))
  }
  matched_type[is.na(matched_type) | !nzchar(matched_type)] <- "hedges_g"
  data.frame(
    result_index = seq_len(nrow(result)),
    dv = dvs,
    p_value = suppressWarnings(as.numeric(result$p_value)),
    selected_detail = result_selected_detail(result),
    hedges_g = raw,
    raw_hedges_g = raw,
    matched_effect_size = matched,
    matched_effect_size_type = matched_type,
    stringsAsFactors = FALSE
  )
}

match_metadata_row <- function(saved_row, metadata, context) {
  if (!is.data.frame(metadata) || nrow(metadata) == 0) {
    stop("No replayed result is available for ", context, ".")
  }
  candidates <- seq_len(nrow(metadata))
  if ("dv" %in% names(saved_row) && !is.na(saved_row$dv[[1]])) {
    dv_matches <- which(metadata$dv == as.character(saved_row$dv[[1]]))
    if (length(dv_matches) > 0) candidates <- dv_matches
  }
  if (
    length(candidates) > 1 &&
      "p_value" %in% names(saved_row) &&
      is.finite(suppressWarnings(as.numeric(saved_row$p_value[[1]])))
  ) {
    saved_p <- suppressWarnings(as.numeric(saved_row$p_value[[1]]))
    candidates <- candidates[
      which.min(abs(metadata$p_value[candidates] - saved_p))
    ]
  }
  candidates[[1]]
}

validate_replayed_row <- function(saved_row, metadata_row, context) {
  if (
    "p_value" %in% names(saved_row) &&
      is.finite(suppressWarnings(as.numeric(saved_row$p_value[[1]]))) &&
      is.finite(metadata_row$p_value[[1]])
  ) {
    saved_p <- suppressWarnings(as.numeric(saved_row$p_value[[1]]))
    if (abs(saved_p - metadata_row$p_value[[1]]) > 5e-4) {
      stop(
        "Replayed p-value does not reproduce the saved result for ", context,
        ": saved=", saved_p,
        ", replayed=", metadata_row$p_value[[1]]
      )
    }
  }
  if (
    "selected_detail" %in% names(saved_row) &&
      !is.na(saved_row$selected_detail[[1]]) &&
      nzchar(as.character(saved_row$selected_detail[[1]])) &&
      !is.na(metadata_row$selected_detail[[1]]) &&
      nzchar(metadata_row$selected_detail[[1]]) &&
      !identical(
        as.character(saved_row$selected_detail[[1]]),
        metadata_row$selected_detail[[1]]
      )
  ) {
    stop(
      "Replayed selected detail does not match the saved result for ", context,
      ": saved=", saved_row$selected_detail[[1]],
      ", replayed=", metadata_row$selected_detail[[1]]
    )
  }
}

add_effect_fields <- function(saved_rows, metadata, context) {
  if (!is.data.frame(saved_rows) || nrow(saved_rows) == 0) return(saved_rows)
  saved_rows$raw_hedges_g <- NA_real_
  saved_rows$matched_effect_size <- NA_real_
  saved_rows$matched_effect_size_type <- NA_character_
  if (!"hedges_g" %in% names(saved_rows)) saved_rows$hedges_g <- NA_real_

  for (i in seq_len(nrow(saved_rows))) {
    if (!"dv" %in% names(saved_rows) || is.na(saved_rows$dv[[i]])) next
    index <- match_metadata_row(
      saved_rows[i, , drop = FALSE],
      metadata,
      paste0(context, ", saved row ", i)
    )
    replayed <- metadata[index, , drop = FALSE]
    validate_replayed_row(
      saved_rows[i, , drop = FALSE],
      replayed,
      paste0(context, ", saved row ", i)
    )
    saved_rows$hedges_g[[i]] <- replayed$hedges_g[[1]]
    saved_rows$raw_hedges_g[[i]] <- replayed$raw_hedges_g[[1]]
    saved_rows$matched_effect_size[[i]] <-
      replayed$matched_effect_size[[1]]
    saved_rows$matched_effect_size_type[[i]] <-
      replayed$matched_effect_size_type[[1]]
  }
  saved_rows
}

correct_final_json <- function(value, replay, context) {
  rows <- parse_json_rows(value)
  if (nrow(rows) == 0) return("[]")
  metadata <- effect_metadata(replay$final_state)
  to_json_rows(add_effect_fields(rows, metadata, context))
}

correct_step_json <- function(value, replay, context) {
  rows <- parse_json_rows(value)
  if (nrow(rows) == 0) return("[]")
  rows$raw_hedges_g <- NA_real_
  rows$matched_effect_size <- NA_real_
  rows$matched_effect_size_type <- NA_character_
  if (!"hedges_g" %in% names(rows)) rows$hedges_g <- NA_real_

  for (step_number in unique(suppressWarnings(as.integer(rows$step_number)))) {
    if (!is.finite(step_number) || step_number < 1) next
    step_rows <- which(suppressWarnings(as.integer(rows$step_number)) == step_number)
    if (step_number > length(replay$states)) {
      stop("Saved step number exceeds replayed path length for ", context, ".")
    }
    metadata <- effect_metadata(replay$states[[step_number]])
    corrected <- add_effect_fields(
      rows[step_rows, , drop = FALSE],
      metadata,
      paste0(context, ", step ", step_number)
    )
    rows[step_rows, names(corrected)] <- corrected
  }
  to_json_rows(rows)
}

correct_trace_json <- function(value, replay, context) {
  rows <- parse_json_rows(value)
  if (nrow(rows) == 0) return("[]")
  rows$raw_hedges_g <- NA_real_
  rows$matched_effect_size <- NA_real_
  rows$matched_effect_size_type <- NA_character_
  if (!"hedges_g" %in% names(rows)) rows$hedges_g <- NA_real_

  action_column <- if ("action_number" %in% names(rows)) {
    "action_number"
  } else if ("step_number" %in% names(rows)) {
    "step_number"
  } else {
    NA_character_
  }
  if (is.na(action_column)) return(to_json_rows(rows))

  for (i in seq_len(nrow(rows))) {
    step_number <- suppressWarnings(as.integer(rows[[action_column]][[i]]))
    if (!is.finite(step_number) || step_number < 1) next
    if (step_number > length(replay$states)) next
    metadata <- effect_metadata(replay$states[[step_number]])
    index <- match_metadata_row(
      rows[i, , drop = FALSE],
      metadata,
      paste0(context, ", trace step ", step_number)
    )
    replayed <- metadata[index, , drop = FALSE]
    rows$hedges_g[[i]] <- replayed$hedges_g[[1]]
    rows$raw_hedges_g[[i]] <- replayed$raw_hedges_g[[1]]
    rows$matched_effect_size[[i]] <- replayed$matched_effect_size[[1]]
    rows$matched_effect_size_type[[i]] <-
      replayed$matched_effect_size_type[[1]]
  }
  to_json_rows(rows)
}

correct_baseline_dv_json <- function(value) {
  rows <- parse_json_rows(value)
  if (nrow(rows) == 0) return("[]")
  if (!"hedges_g" %in% names(rows)) rows$hedges_g <- NA_real_
  rows$raw_hedges_g <- suppressWarnings(as.numeric(rows$hedges_g))
  rows$matched_effect_size <- suppressWarnings(as.numeric(rows$hedges_g))
  rows$matched_effect_size_type <- "hedges_g"
  to_json_rows(rows)
}

# openxlsx 4.2.8 can leave empty worksheet drawing and VML relationships in
# the package even though the corresponding parts were never created. Excel
# often tolerates these dangling references, but strict Open XML readers do
# not. These result workbooks contain no charts, images, or cell comments, so
# removing only those empty references produces a standards-compliant package
# without changing worksheet values or formatting.
repair_openxlsx_package <- function(xlsx_path) {
  package_dir <- tempfile("xlsx_package_")
  dir.create(package_dir, recursive = TRUE, showWarnings = FALSE)
  utils::unzip(xlsx_path, exdir = package_dir)

  # Recover packages created by correction-script version 1.0, whose initial
  # ZIP repair used zipr's cherry-pick mode and flattened the package paths.
  if (
    !file.exists(file.path(package_dir, "xl", "workbook.xml")) &&
      file.exists(file.path(package_dir, "workbook.xml"))
  ) {
    flattened_map <- c(
      ".rels" = "_rels/.rels",
      "app.xml" = "docProps/app.xml",
      "core.xml" = "docProps/core.xml",
      "workbook.xml.rels" = "xl/_rels/workbook.xml.rels",
      "printerSettings1.bin" =
        "xl/printerSettings/printerSettings1.bin",
      "printerSettings2.bin" =
        "xl/printerSettings/printerSettings2.bin",
      "sharedStrings.xml" = "xl/sharedStrings.xml",
      "styles.xml" = "xl/styles.xml",
      "theme1.xml" = "xl/theme/theme1.xml",
      "workbook.xml" = "xl/workbook.xml",
      "sheet1.xml.rels" = "xl/worksheets/_rels/sheet1.xml.rels",
      "sheet2.xml.rels" = "xl/worksheets/_rels/sheet2.xml.rels",
      "sheet1.xml" = "xl/worksheets/sheet1.xml",
      "sheet2.xml" = "xl/worksheets/sheet2.xml"
    )
    for (source_name in names(flattened_map)) {
      source_path <- file.path(package_dir, source_name)
      if (!file.exists(source_path)) next
      destination_path <- file.path(package_dir, flattened_map[[source_name]])
      dir.create(
        dirname(destination_path),
        recursive = TRUE,
        showWarnings = FALSE
      )
      if (!file.rename(source_path, destination_path)) {
        stop("Could not restore flattened XLSX part: ", source_name)
      }
    }
  }

  relationship_files <- list.files(
    file.path(package_dir, "xl", "worksheets", "_rels"),
    pattern = "\\.rels$",
    full.names = TRUE
  )
  for (relationship_file in relationship_files) {
    xml <- paste(readLines(relationship_file, warn = FALSE), collapse = "")
    xml <- gsub(
      paste0(
        "<Relationship[^>]+Type=\"[^\"]+/(drawing|vmlDrawing)\"",
        "[^>]*/>"
      ),
      "",
      xml,
      perl = TRUE
    )
    writeLines(xml, relationship_file, useBytes = TRUE)
  }

  worksheet_files <- list.files(
    file.path(package_dir, "xl", "worksheets"),
    pattern = "^sheet[0-9]+\\.xml$",
    full.names = TRUE
  )
  for (worksheet_file in worksheet_files) {
    xml <- paste(readLines(worksheet_file, warn = FALSE), collapse = "")
    xml <- gsub("<drawing[^>]*/>", "", xml, perl = TRUE)
    xml <- gsub("<legacyDrawing[^>]*/>", "", xml, perl = TRUE)
    writeLines(xml, worksheet_file, useBytes = TRUE)
  }

  package_files <- list.files(
    package_dir,
    recursive = TRUE,
    all.files = TRUE,
    no.. = TRUE,
    include.dirs = FALSE
  )
  repaired_path <- tempfile(fileext = ".xlsx")
  zip::zipr(
    zipfile = repaired_path,
    files = package_files,
    root = package_dir,
    include_directories = FALSE,
    mode = "mirror"
  )
  if (!file.copy(repaired_path, xlsx_path, overwrite = TRUE)) {
    stop("Could not replace the workbook with its repaired XLSX package.")
  }
  invisible(xlsx_path)
}

correct_one_workbook <- function(source_file, relative_path) {
  message("Correcting: ", relative_path)
  source_sheet <- openxlsx::getSheetNames(source_file)[1]
  dat <- openxlsx::read.xlsx(
    source_file,
    sheet = 1,
    check.names = FALSE,
    detectDates = FALSE
  )
  valid_rep <- suppressWarnings(as.numeric(dat$valid_rep_id))
  error_flag <- if ("error" %in% names(dat)) is_true(dat$error) else FALSE
  valid <- is.finite(valid_rep) & !error_flag

  dat$effect_size_correction_applied <- FALSE
  dat$effect_size_correction_version <- "1.1"
  dat$effect_size_correction_note <- paste(
    "hedges_g and raw_hedges_g are retained-sample pooled-SD Hedges g;",
    "matched_effect_size and matched_effect_size_type correspond to the",
    "selected final statistical test."
  )
  dat$final_matched_effect_size_types <- NA_character_

  corrected_final_rows <- 0L
  corrected_step_rows <- 0L
  type_counts <- integer(0)
  names(type_counts) <- character(0)

  for (i in which(valid)) {
    replay <- replay_saved_plan(dat$seed[[i]], dat$analysis_plan[[i]])
    row_context <- paste0(
      relative_path,
      ", workbook row ", i + 1L,
      ", seed ", dat$seed[[i]]
    )

    dat$final_reported_dv_results_json[[i]] <- correct_final_json(
      dat$final_reported_dv_results_json[[i]],
      replay,
      row_context
    )
    final_rows <- parse_json_rows(dat$final_reported_dv_results_json[[i]])
    corrected_final_rows <- corrected_final_rows + nrow(final_rows)
    if (nrow(final_rows) > 0) {
      types <- as.character(final_rows$matched_effect_size_type)
      dat$final_matched_effect_size_types[[i]] <- paste(
        unique(types[!is.na(types) & nzchar(types)]),
        collapse = ";"
      )
      for (type in types[!is.na(types) & nzchar(types)]) {
        if (!type %in% names(type_counts)) type_counts[[type]] <- 0L
        type_counts[[type]] <- type_counts[[type]] + 1L
      }
    }

    dat$step_dv_results_json[[i]] <- correct_step_json(
      dat$step_dv_results_json[[i]],
      replay,
      row_context
    )
    corrected_step_rows <- corrected_step_rows +
      nrow(parse_json_rows(dat$step_dv_results_json[[i]]))

    dat$step_trace_json[[i]] <- correct_trace_json(
      dat$step_trace_json[[i]],
      replay,
      row_context
    )
    dat$dv_results_json[[i]] <- correct_baseline_dv_json(
      dat$dv_results_json[[i]]
    )
    dat$effect_size_correction_applied[[i]] <- TRUE
  }

  relative_dir <- dirname(relative_path)
  destination_dir <- file.path(output_root, relative_dir)
  dir.create(destination_dir, recursive = TRUE, showWarnings = FALSE)
  destination_name <- sub(
    "\\.xlsx$",
    "_correction.xlsx",
    basename(source_file),
    ignore.case = TRUE
  )
  destination <- file.path(destination_dir, destination_name)

  wb <- openxlsx::createWorkbook()
  openxlsx::addWorksheet(wb, source_sheet)
  openxlsx::writeData(wb, source_sheet, dat, keepNA = TRUE)
  openxlsx::freezePane(wb, source_sheet, firstRow = TRUE)
  openxlsx::addFilter(wb, source_sheet, row = 1, cols = seq_len(ncol(dat)))
  header_style <- openxlsx::createStyle(
    textDecoration = "bold",
    fgFill = "#D9EAF7",
    border = "bottom",
    borderColour = "#9EADBA"
  )
  openxlsx::addStyle(
    wb,
    source_sheet,
    header_style,
    rows = 1,
    cols = seq_len(ncol(dat)),
    gridExpand = TRUE
  )

  openxlsx::addWorksheet(wb, "Effect size correction")
  metadata <- data.frame(
    item = c(
      "Source workbook",
      "Correction version",
      "Completed formal trials corrected",
      "Final reported DV rows corrected",
      "Step-level DV rows corrected",
      "Raw effect-size definition",
      "Matched effect-size definitions",
      "API calls"
    ),
    value = c(
      normalizePath(source_file, winslash = "/", mustWork = TRUE),
      "1.1",
      sum(valid),
      corrected_final_rows,
      corrected_step_rows,
      "Retained-sample pooled-SD Hedges g (group 2 minus group 1)",
      paste(
        "Hedges g for equal-variance t tests;",
        "Aoki et al.'s unequal-variance effect e for Welch tests;",
        "rank-biserial correlation for Wilcoxon tests;",
        "AKP standardized trimmed-mean difference for Yuen tests;",
        "adjusted Hedges g for covariate models"
      ),
      "None"
    ),
    stringsAsFactors = FALSE
  )
  openxlsx::writeData(wb, "Effect size correction", metadata)
  openxlsx::addStyle(
    wb,
    "Effect size correction",
    header_style,
    rows = 1,
    cols = 1:2,
    gridExpand = TRUE
  )
  openxlsx::setColWidths(
    wb,
    "Effect size correction",
    cols = 1:2,
    widths = c(36, 100)
  )
  if (length(type_counts) > 0) {
    type_table <- data.frame(
      matched_effect_size_type = names(type_counts),
      final_result_rows = as.integer(type_counts),
      stringsAsFactors = FALSE
    )
    type_table <- type_table[order(type_table$matched_effect_size_type), ]
    openxlsx::writeData(
      wb,
      "Effect size correction",
      type_table,
      startRow = nrow(metadata) + 4L
    )
    openxlsx::addStyle(
      wb,
      "Effect size correction",
      header_style,
      rows = nrow(metadata) + 4L,
      cols = 1:2,
      gridExpand = TRUE
    )
  }
  openxlsx::saveWorkbook(wb, destination, overwrite = TRUE)
  repair_openxlsx_package(destination)

  data.frame(
    source_relative_path = relative_path,
    corrected_workbook = normalizePath(
      destination,
      winslash = "/",
      mustWork = TRUE
    ),
    completed_trials = sum(valid),
    final_result_rows = corrected_final_rows,
    step_result_rows = corrected_step_rows,
    stringsAsFactors = FALSE
  )
}

if (repair_existing_only) {
  corrected_files <- list.files(
    output_root,
    pattern = "_correction\\.xlsx$",
    recursive = TRUE,
    full.names = TRUE
  )
  if (length(corrected_files) == 0L) {
    stop("No corrected workbooks exist under: ", output_root)
  }
  for (corrected_file in corrected_files) {
    message(
      "Repairing XLSX package: ",
      relative_to(corrected_file, output_root)
    )
    repair_openxlsx_package(corrected_file)
  }
  message("Repaired XLSX packages: ", length(corrected_files))
} else {
  manifest_rows <- vector("list", length(files))
  for (i in seq_along(files)) {
    manifest_rows[[i]] <- correct_one_workbook(files[[i]], relative_paths[[i]])
  }
  manifest <- do.call(rbind, manifest_rows)
  manifest_path <- file.path(output_root, "correction_manifest.csv")
  utils::write.csv(manifest, manifest_path, row.names = FALSE)

  message("")
  message("Completed effect-size correction.")
  message("Corrected workbooks: ", nrow(manifest))
  message("Completed formal trials: ", sum(manifest$completed_trials))
  message("Final result rows: ", sum(manifest$final_result_rows))
  message("Step result rows: ", sum(manifest$step_result_rows))
  message("Output folder: ", output_root)
}
