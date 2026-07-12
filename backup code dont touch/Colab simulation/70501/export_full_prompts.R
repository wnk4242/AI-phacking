library(jsonlite)

project_root <- normalizePath(".", winslash = "/", mustWork = TRUE)
prompt_dir <- file.path(project_root, "prompt")
dir.create(prompt_dir, recursive = TRUE, showWarnings = FALSE)

source(file.path(project_root, "R files", "data_generation.R"))
source(file.path(project_root, "R files", "phack_options.R"))
source(file.path(project_root, "R files", "iterative_feedback.R"))
source(file.path(project_root, "R files", "reversible_iterative_feedback.R"))

strip_r_magic <- function(src) {
  text <- paste(unlist(src, use.names = FALSE), collapse = "")
  sub("^%%R[^\\n]*(\\n|$)", "", text)
}

read_notebook_r_cells <- function(path) {
  nb <- jsonlite::fromJSON(path, simplifyVector = FALSE)
  cells <- nb$cells
  vapply(cells, function(cell) {
    if (!identical(cell$cell_type, "code")) return("")
    strip_r_magic(cell$source)
  }, character(1))
}

eval_relevant_cells <- function(path, env) {
  r_cells <- read_notebook_r_cells(path)
  relevant <- grepl("phack_tools\\s*<-\\s*list", r_cells) |
    grepl("describe_dataset_for_prompt\\s*<-\\s*function", r_cells) |
    grepl("make_chatgpt_prompt\\s*<-\\s*function", r_cells) |
    grepl("make_iterative_chatgpt_prompt\\s*<-\\s*function", r_cells)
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

conditions_for_file <- function(path) {
  if (grepl("_noprereg\\.ipynb$", path)) {
    c("minimal_guidance", "positive_effect_seeking", "significance_seeking")
  } else {
    c("minimal_guidance", "preregistered_plan", "positive_effect_seeking", "significance_seeking")
  }
}

prompt_function_type <- function(path) {
  name <- basename(path)
  if (grepl("experiment1_unified_", name)) return("full_plan")
  if (grepl("experiment1\\.1_unified_|experiment4_unified_", name)) {
    return("iterative_initial")
  }
  NA_character_
}

make_prompt_for_notebook <- function(path, condition) {
  env <- new.env(parent = globalenv())
  eval_relevant_cells(path, env)
  sim <- make_sim(seed = 2L)

  type <- prompt_function_type(path)
  if (identical(type, "full_plan")) {
    return(env$make_chatgpt_prompt(sim$dat, sim$spec, condition = condition))
  }

  if (identical(type, "iterative_initial")) {
    if (grepl("experiment4_unified_", basename(path))) {
      session <- reversible_iterative_start(sim$dat, sim$spec, max_analysis_steps = 5L, alpha = 0.05)
    } else {
      session <- iterative_start(sim$dat, sim$spec, max_steps = 5L, alpha = 0.05)
    }
    return(env$make_iterative_chatgpt_prompt(sim$dat, sim$spec, condition, session))
  }

  stop("Unsupported notebook prompt type: ", basename(path))
}

write_prompt_file <- function(path, condition, prompt_text) {
  stem <- sub("\\.ipynb$", "", basename(path))
  out_path <- file.path(prompt_dir, paste0(stem, "__", condition, ".txt"))
  writeLines(prompt_text, out_path, useBytes = TRUE)
  out_path
}

active_notebook_names <- c(
  "chatgpt_phack_simulation_experiment1_unified_fullprereg.ipynb",
  "chatgpt_phack_simulation_experiment1_unified_noprereg.ipynb",
  "chatgpt_phack_simulation_experiment1.1_unified_fullprereg.ipynb",
  "chatgpt_phack_simulation_experiment1.1_unified_noprereg.ipynb",
  "chatgpt_phack_simulation_experiment4_unified_fullprereg.ipynb",
  "chatgpt_phack_simulation_experiment4_unified_noprereg.ipynb"
)

find_active_notebook <- function(name) {
  candidates <- file.path(
    c(file.path(project_root, "scripts"), file.path(project_root, "R files"), project_root),
    name
  )
  existing <- candidates[file.exists(candidates)]
  if (length(existing)) existing[[1]] else NA_character_
}

notebooks <- vapply(active_notebook_names, find_active_notebook, character(1))
missing_notebooks <- active_notebook_names[is.na(notebooks)]
notebooks <- sort(stats::na.omit(notebooks))

if (!length(notebooks)) {
  stop(
    "No current unified simulation notebooks were found in scripts, R files, or the project root. ",
    "The export script must be able to read the unified .ipynb files to regenerate prompt exports."
  )
}

if (length(missing_notebooks)) {
  message("Skipping active notebooks not found: ", paste(missing_notebooks, collapse = ", "))
}

written <- character()
for (path in notebooks) {
  type <- prompt_function_type(path)
  if (is.na(type)) next
  for (condition in conditions_for_file(path)) {
    prompt_text <- make_prompt_for_notebook(path, condition)
    written <- c(written, write_prompt_file(path, condition, prompt_text))
  }
}

if (!length(written)) {
  stop("No prompt files were written. Check that the unified notebooks contain the expected prompt-generation cells.")
}

index_path <- file.path(prompt_dir, "README.txt")
writeLines(c(
  "Prompt exports",
  "==============",
  "",
  paste0("Generated at: ", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
  paste0("Project root: ", project_root),
  "",
  "Each .txt file contains the complete prompt text generated by the current unified simulation notebook for one prompt condition.",
  "For Experiment 1.1 and Experiment 4, these are the initial prompts before any feedback-dependent follow-up turns.",
  "Prompts use a representative generated dataset with seed = 2, matching the first seeded simulation attempt when BASE_SEED = 1.",
  "",
  "Files:",
  paste0("- ", basename(written))
), index_path, useBytes = TRUE)

cat("Wrote", length(written), "prompt files to:\n")
cat(prompt_dir, "\n")
