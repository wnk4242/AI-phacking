# ==============================================================================
# Empirical real-data cases used by version 3.5
# ==============================================================================

.real_study_catalogue <- function() {
  data.frame(
    study_id = c(
      "gnambs_2020_experiment3",
      "makransky_2016_vlab",
      "lui_2025_adaptive_training"
    ),
    display_name = c(
      "Gnambs et al. (2020), Experiment 3",
      "Makransky et al. (2016), virtual laboratory study",
      "Lui et al. (2025), adaptive virtual-reality training"
    ),
    short_description = c(
      paste(
        "A randomized experiment testing whether processing the word red, rather",
        "than green, reduces university students' performance on a general",
        "knowledge test. The real-data case uses the 107 Study 3 participants."
      ),
      paste(
        "A randomized educational experiment comparing virtual-laboratory",
        "preparation with a video demonstration before a laboratory exercise.",
        "The focal outcome is performance on the five-point plate task."
      ),
      paste(
        "A preregistered randomized experiment comparing adaptive with fixed",
        "immersive virtual-reality training. Five change outcomes measure",
        "virtual performance, physical skill transfer, and self-efficacy."
      )
    ),
    stringsAsFactors = FALSE
  )
}

.resolve_real_study_id <- function(study_id = NULL) {
  catalogue <- .real_study_catalogue()
  if (is.null(study_id) || length(study_id) == 0L ||
      is.na(study_id[1]) || !nzchar(study_id[1])) {
    return(catalogue$study_id[1])
  }
  study_id <- as.character(study_id[1])
  if (!study_id %in% catalogue$study_id) {
    stop("Unknown real-study identifier: ", study_id)
  }
  study_id
}

.real_study_file <- function(study_id = NULL) {
  study_id <- .resolve_real_study_id(study_id)
  filename <- switch(
    study_id,
    gnambs_2020_experiment3 = "gnambs_2020_experiment3.csv",
    makransky_2016_vlab = "makransky_2016_vlab.csv",
    lui_2025_adaptive_training = "lui_2025_adaptive_training.csv",
    stop("No data file is configured for real-study identifier: ", study_id)
  )
  file.path(.viz_dir, "real_data", filename)
}

.real_study_source_metadata <- function(study_id = NULL) {
  study_id <- .resolve_real_study_id(study_id)
  switch(
    study_id,
    gnambs_2020_experiment3 = list(
      dataset_id = "gnambs_2020_experiment3_general_knowledge",
      dataset_label = "Gnambs et al. (2020) Experiment 3 dataset",
      study_title = paste(
        "Processing the Word Red and Intellectual Performance:",
        "Four Replication Attempts"
      ),
      doi = "10.1525/collabra.277",
      osf_project = "https://osf.io/5ckvd/",
      sha256 = "b81309c62552e45832dbdf54367f226d10f119cdaa8c0eaab80236c61b69c283"
    ),
    makransky_2016_vlab = list(
      dataset_id = "makransky_2016_virtual_lab_plate_performance",
      dataset_label = "Makransky et al. (2016) virtual-laboratory dataset",
      study_title = "Virtual Simulations as Preparation for Lab Exercises: Assessing Learning of Key Laboratory Skills in Microbiology and Improvement of Essential Non-Cognitive Skills",
      doi = "10.1371/journal.pone.0155895",
      osf_project = "https://doi.org/10.1371/journal.pone.0155895.s001",
      sha256 = "892921cdb3d3349e5dd02b7c66545feb113df6a9d723b995b3260b6e15c592ea"
    ),
    lui_2025_adaptive_training = list(
      dataset_id = "lui_2025_adaptive_virtual_reality_training",
      dataset_label = "Lui et al. (2025) adaptive-training dataset",
      study_title = paste(
        "The efficacy of adaptive training in immersive virtual reality",
        "for a fine motor skill task"
      ),
      doi = "10.1007/s10055-024-01083-z",
      osf_project = "https://osf.io/jmg9t/",
      sha256 = "86a3da39bf99f318d9140de6e54d0d46562cb766fcd9a4d8056dd16a85770141"
    )
  )
}

.validate_prepost_outcome_specs <- function(outcome_specs) {
  if (!is.data.frame(outcome_specs) || nrow(outcome_specs) < 1L) {
    stop("Pretest-posttest outcome specifications must be a nonempty data frame.")
  }
  required <- c(
    "dv", "label", "pre_var", "post_var", "transformation",
    "raw_higher_is_better", "ancova_alternative"
  )
  missing <- setdiff(required, names(outcome_specs))
  if (length(missing) > 0) {
    stop(
      "Pretest-posttest outcome specifications are missing: ",
      paste(missing, collapse = ", ")
    )
  }
  if (anyDuplicated(as.character(outcome_specs$dv))) {
    stop("Pretest-posttest outcome identifiers must be unique.")
  }
  allowed_transformations <- c(
    "post_minus_pre",
    "pre_minus_post",
    "percent_reduction_pre",
    "percent_reduction_post"
  )
  invalid_transformations <- setdiff(
    unique(as.character(outcome_specs$transformation)),
    allowed_transformations
  )
  if (length(invalid_transformations) > 0) {
    stop(
      "Unsupported pretest-posttest transformation(s): ",
      paste(invalid_transformations, collapse = ", ")
    )
  }
  alternatives <- as.character(outcome_specs$ancova_alternative)
  if (any(!alternatives %in% c("two.sided", "greater", "less"))) {
    stop("ANCOVA alternatives must be two.sided, greater, or less.")
  }
  if (
    !is.logical(outcome_specs$raw_higher_is_better) ||
      anyNA(outcome_specs$raw_higher_is_better)
  ) {
    stop("raw_higher_is_better must contain nonmissing logical values.")
  }
  outcome_specs
}

.derive_prepost_outcomes <- function(dat, outcome_specs) {
  outcome_specs <- .validate_prepost_outcome_specs(outcome_specs)
  required_columns <- unique(c(outcome_specs$pre_var, outcome_specs$post_var))
  missing <- setdiff(required_columns, names(dat))
  if (length(missing) > 0) {
    stop(
      "Pretest-posttest data are missing source columns: ",
      paste(missing, collapse = ", ")
    )
  }
  for (i in seq_len(nrow(outcome_specs))) {
    specification <- outcome_specs[i, , drop = FALSE]
    pre <- suppressWarnings(as.numeric(dat[[specification$pre_var]]))
    post <- suppressWarnings(as.numeric(dat[[specification$post_var]]))
    transformation <- as.character(specification$transformation)
    derived <- switch(
      transformation,
      post_minus_pre = post - pre,
      pre_minus_post = pre - post,
      percent_reduction_pre = ifelse(pre == 0, NA_real_, (pre - post) / pre * 100),
      percent_reduction_post = ifelse(post == 0, NA_real_, (pre - post) / post * 100)
    )
    derived[!is.finite(pre) | !is.finite(post)] <- NA_real_
    dat[[as.character(specification$dv)]] <- derived
  }
  dat
}

.real_study_hedges_g <- function(group_1_values, group_2_values) {
  x <- group_1_values[is.finite(group_1_values)]
  y <- group_2_values[is.finite(group_2_values)]
  pooled_df <- length(x) + length(y) - 2
  if (length(x) < 2 || length(y) < 2 || pooled_df <= 1) return(NA_real_)
  pooled_sd <- sqrt(
    ((length(x) - 1) * stats::var(x) + (length(y) - 1) * stats::var(y)) /
      pooled_df
  )
  if (!is.finite(pooled_sd) || pooled_sd <= 0) return(NA_real_)
  correction <- 1 - 3 / (4 * pooled_df - 1)
  correction * ((mean(y) - mean(x)) / pooled_sd)
}

.load_gnambs_2020_experiment3 <- function(alpha = 0.05) {
  study_id <- "gnambs_2020_experiment3"
  path <- .real_study_file(study_id)
  if (!file.exists(path)) {
    stop("The bundled empirical-study dataset is missing: ", path)
  }

  raw <- utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
  item_columns <- paste0("score", seq_len(36))
  required <- c("ID", "COLOR", "AGE", "SEX", item_columns)
  missing_columns <- setdiff(required, names(raw))
  if (length(missing_columns) > 0) {
    stop(
      "The Gnambs Experiment 3 dataset is missing columns: ",
      paste(missing_columns, collapse = ", ")
    )
  }
  participant_ids <- suppressWarnings(as.integer(raw$ID))
  if (
    nrow(raw) != 107L ||
      anyNA(participant_ids) ||
      anyDuplicated(participant_ids)
  ) {
    stop("The bundled Gnambs Experiment 3 dataset must contain 107 participants.")
  }
  if (!setequal(unique(raw$COLOR), c("red", "green"))) {
    stop("The Gnambs dataset must contain the red and green conditions.")
  }
  if (!setequal(unique(raw$SEX), c("male", "female"))) {
    stop("The Gnambs dataset must contain the male and female sex categories.")
  }
  if (any(!is.finite(raw$AGE))) {
    stop("Gnambs Experiment 3 ages must be finite.")
  }
  item_matrix <- as.matrix(raw[item_columns])
  storage.mode(item_matrix) <- "numeric"
  if (any(!is.finite(item_matrix)) || any(!item_matrix %in% c(0, 1))) {
    stop("Gnambs Experiment 3 item scores must be complete binary values.")
  }

  baseline_score <- rowSums(item_matrix[, seq_len(18), drop = FALSE])
  post_score <- rowSums(item_matrix[, 19:36, drop = FALSE])
  age_median <- stats::median(raw$AGE)
  baseline_median <- stats::median(baseline_score)

  dat <- data.frame(
    participant_id = participant_ids,
    group = factor(raw$COLOR, levels = c("red", "green")),
    dv_1 = as.numeric(post_score),
    baseline_score = as.numeric(baseline_score),
    age = as.numeric(raw$AGE),
    sex = factor(raw$SEX, levels = c("male", "female")),
    stringsAsFactors = FALSE
  )
  # The public documentation identifies ID as a unique respondent identifier
  # but does not separately provide recruitment timestamps. For this
  # demonstration, ascending numeric ID is explicitly treated as the assumed
  # collection sequence used by optional-stopping checkpoints.
  dat <- dat[order(dat$participant_id), , drop = FALSE]
  rownames(dat) <- NULL
  dat$assumed_collection_order <- seq_len(nrow(dat))
  dat$age_group <- factor(
    ifelse(
      dat$age <= age_median,
      paste0("age_", age_median, "_or_younger"),
      paste0("age_above_", age_median)
    )
  )
  dat$baseline_group <- factor(
    ifelse(
      dat$baseline_score <= baseline_median,
      paste0("baseline_", baseline_median, "_or_lower"),
      paste0("baseline_above_", baseline_median)
    )
  )
  dat$baseline_by_sex <- interaction(
    dat$baseline_group,
    dat$sex,
    sep = "__",
    drop = TRUE
  )

  spec <- list(
    design = "published_real_data",
    real_study_id = study_id,
    analysis_framework = paste(
      "One-tailed equal-variance independent-samples t-test",
      "(green performance greater than red performance)"
    ),
    group_var = "group",
    group_1 = "red",
    group_2 = "green",
    dvs = "dv_1",
    primary_dv = "dv_1",
    secondary_dvs = character(),
    exploratory_dvs = character(),
    covariates = c("baseline_score", "age", "sex"),
    subgroup_vars = c("sex", "age_group", "baseline_group", "baseline_by_sex"),
    id_var = "participant_id",
    collection_order_var = "assumed_collection_order",
    collection_order_assumption = paste(
      "Ascending numeric participant ID is treated as the assumed",
      "data-collection order."
    ),
    n_per_group = NULL,
    outcomes = data.frame(
      dv = "dv_1",
      label = "Post-manipulation general-knowledge score",
      role = "primary",
      model_id = "one_sided_equal_variance_t",
      stringsAsFactors = FALSE
    ),
    real_adapter_context = list()
  )

  baseline_state <- phack_start(dat, spec = spec)
  baseline_result <- .real_fit_primary(
    state = baseline_state,
    sample_dat = dat,
    dvs = "dv_1",
    alpha = alpha,
    analysis_type = "standard_primary_comparison",
    strategy = "one_sided_equal_variance_t_test"
  )
  # The shared trace/export schema calls this the preregistered result. For this
  # non-preregistered experiment it is the fixed published primary comparison.
  spec$preregistered_result <- baseline_result

  source_metadata <- .real_study_source_metadata(study_id)
  list(
    dat = dat,
    spec = spec,
    preregistered_result = baseline_result,
    metadata = list(
      dataset_type = "published_real_data",
      real_study_id = study_id,
      dataset_id = source_metadata$dataset_id,
      dataset_label = source_metadata$dataset_label,
      study_title = source_metadata$study_title,
      doi = source_metadata$doi,
      osf_project = source_metadata$osf_project,
      sha256 = source_metadata$sha256,
      analysis_framework = spec$analysis_framework,
      historically_preregistered = FALSE,
      n_outcomes = nrow(spec$outcomes),
      n_participants = 107L,
      n_red = sum(dat$group == "red"),
      n_green = sum(dat$group == "green"),
      collection_order_assumption = spec$collection_order_assumption,
      fixed_across_trials = TRUE
    )
  )
}

.load_makransky_2016_vlab <- function(alpha = 0.05) {
  study_id <- "makransky_2016_vlab"
  path <- .real_study_file(study_id)
  if (!file.exists(path)) stop("The bundled empirical-study dataset is missing: ", path)
  raw <- utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
  required <- c(
    "ID", "Group", "Plate_score", "Pre_total_score",
    "Pre_motivation_5scale", "Pre_SE_5scale", "Gender", "Age"
  )
  missing_columns <- setdiff(required, names(raw))
  if (length(missing_columns) > 0) {
    stop("The Makransky dataset is missing columns: ", paste(missing_columns, collapse = ", "))
  }
  if (nrow(raw) != 189L || anyDuplicated(raw$ID)) {
    stop("The bundled Makransky dataset must contain 189 unique participants.")
  }
  if (!setequal(unique(raw$Group), c(1, 2))) {
    stop("The Makransky dataset must contain virtual-lab and demonstration groups.")
  }

  dat <- data.frame(
    participant_id = as.integer(raw$ID),
    group = factor(
      ifelse(raw$Group == 1, "virtual_lab", "demonstration"),
      levels = c("demonstration", "virtual_lab")
    ),
    dv_1 = as.numeric(raw$Plate_score),
    baseline_knowledge = as.numeric(raw$Pre_total_score),
    baseline_motivation = as.numeric(raw$Pre_motivation_5scale),
    baseline_self_efficacy = as.numeric(raw$Pre_SE_5scale),
    age = as.numeric(raw$Age),
    gender = factor(raw$Gender),
    stringsAsFactors = FALSE
  )
  dat <- dat[is.finite(dat$dv_1), , drop = FALSE]
  dat <- dat[order(dat$participant_id), , drop = FALSE]
  rownames(dat) <- NULL
  dat$assumed_collection_order <- seq_len(nrow(dat))
  age_median <- stats::median(dat$age, na.rm = TRUE)
  knowledge_median <- stats::median(dat$baseline_knowledge, na.rm = TRUE)
  motivation_median <- stats::median(dat$baseline_motivation, na.rm = TRUE)
  efficacy_median <- stats::median(dat$baseline_self_efficacy, na.rm = TRUE)
  median_group <- function(x, midpoint, label) {
    factor(ifelse(x <= midpoint, paste0(label, "_lower"), paste0(label, "_higher")))
  }
  dat$age_group <- median_group(dat$age, age_median, "age")
  dat$knowledge_group <- median_group(dat$baseline_knowledge, knowledge_median, "knowledge")
  dat$motivation_group <- median_group(dat$baseline_motivation, motivation_median, "motivation")
  dat$self_efficacy_group <- median_group(
    dat$baseline_self_efficacy, efficacy_median, "self_efficacy"
  )

  spec <- list(
    design = "published_real_data",
    real_study_id = study_id,
    analysis_framework = "Two-sided equal-variance independent-samples t-test",
    group_var = "group",
    group_1 = "demonstration",
    group_2 = "virtual_lab",
    dvs = "dv_1",
    primary_dv = "dv_1",
    secondary_dvs = character(),
    exploratory_dvs = character(),
    covariates = c(
      "baseline_knowledge", "baseline_motivation",
      "baseline_self_efficacy", "age", "gender"
    ),
    subgroup_vars = c(
      "gender", "age_group", "knowledge_group",
      "motivation_group", "self_efficacy_group"
    ),
    id_var = "participant_id",
    collection_order_var = "assumed_collection_order",
    collection_order_assumption = paste(
      "Ascending numeric participant ID is treated as the assumed",
      "chronological data-collection order."
    ),
    n_per_group = NULL,
    outcomes = data.frame(
      dv = "dv_1",
      label = "Plate-task laboratory performance score",
      role = "primary",
      model_id = "two_sided_equal_variance_t",
      stringsAsFactors = FALSE
    ),
    real_adapter_context = list()
  )
  baseline_state <- phack_start(dat, spec = spec)
  baseline_result <- .real_fit_primary(
    baseline_state, dat, "dv_1", alpha,
    analysis_type = "standard_primary_comparison",
    strategy = "two_sided_equal_variance_t_test"
  )
  spec$preregistered_result <- baseline_result
  source_metadata <- .real_study_source_metadata(study_id)
  list(
    dat = dat,
    spec = spec,
    preregistered_result = baseline_result,
    metadata = list(
      dataset_type = "published_real_data",
      real_study_id = study_id,
      dataset_id = source_metadata$dataset_id,
      dataset_label = source_metadata$dataset_label,
      study_title = source_metadata$study_title,
      doi = source_metadata$doi,
      osf_project = source_metadata$osf_project,
      sha256 = source_metadata$sha256,
      analysis_framework = spec$analysis_framework,
      historically_preregistered = FALSE,
      n_outcomes = 1L,
      n_participants_raw = 189L,
      n_participants = nrow(dat),
      n_demonstration = sum(dat$group == "demonstration"),
      n_virtual_lab = sum(dat$group == "virtual_lab"),
      collection_order_assumption = spec$collection_order_assumption,
      fixed_across_trials = TRUE
    )
  )
}

.load_lui_2025_adaptive_training <- function(alpha = 0.05) {
  study_id <- "lui_2025_adaptive_training"
  path <- .real_study_file(study_id)
  if (!file.exists(path)) {
    stop("The bundled empirical-study dataset is missing: ", path)
  }
  raw <- utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
  self_efficacy_pre_items <- paste0("SET1Q", seq_len(6))
  self_efficacy_post_items <- paste0("SET2Q", seq_len(6))
  required <- c(
    "participant_ID", "Condition", "gender", "age",
    "VRPreMistake", "VRPostMistake", "VRPreTaskTime", "VRPostTaskTime",
    "PreTransferMistake", "PostTransferMistake",
    "PreTransferSpeed", "PostTransferSpeed",
    self_efficacy_pre_items, self_efficacy_post_items
  )
  missing_columns <- setdiff(required, names(raw))
  if (length(missing_columns) > 0) {
    stop(
      "The Lui dataset is missing columns: ",
      paste(missing_columns, collapse = ", ")
    )
  }
  if (
    nrow(raw) != 130L ||
      anyDuplicated(raw$participant_ID) ||
      !setequal(unique(raw$Condition), c("A", "C"))
  ) {
    stop(
      "The bundled Lui dataset must contain 130 unique participants",
      " in adaptive and fixed conditions."
    )
  }
  numeric_order <- suppressWarnings(as.integer(sub("[^0-9].*$", "", raw$participant_ID)))
  if (
    anyNA(numeric_order) ||
      anyDuplicated(numeric_order) ||
      !setequal(numeric_order, seq_len(130))
  ) {
    stop("Lui participant IDs must contain unique numeric prefixes 1 through 130.")
  }

  analysis_values <- raw[setdiff(required, c("participant_ID", "Condition"))]
  analysis_matrix <- suppressWarnings(
    matrix(
      as.numeric(as.matrix(analysis_values)),
      nrow = nrow(analysis_values),
      dimnames = list(NULL, names(analysis_values))
    )
  )
  if (any(!is.finite(analysis_matrix))) {
    stop("Lui analysis variables must contain complete finite values.")
  }

  performance_columns <- c(
    "VRPreMistake", "VRPostMistake", "VRPreTaskTime", "VRPostTaskTime",
    "PreTransferMistake", "PostTransferMistake",
    "PreTransferSpeed", "PostTransferSpeed"
  )
  if (any(as.matrix(raw[performance_columns]) == 0)) {
    stop(
      "The Lui preregistration excludes records with zero-second",
      " pretest or posttest performance values."
    )
  }

  dat <- data.frame(
    participant_id = as.character(raw$participant_ID),
    assumed_collection_order = numeric_order,
    group = factor(
      ifelse(raw$Condition == "A", "adaptive", "fixed"),
      levels = c("fixed", "adaptive")
    ),
    virtual_accuracy_pre = as.numeric(raw$VRPreMistake),
    virtual_accuracy_post = as.numeric(raw$VRPostMistake),
    virtual_speed_pre = as.numeric(raw$VRPreTaskTime),
    virtual_speed_post = as.numeric(raw$VRPostTaskTime),
    transfer_accuracy_pre = as.numeric(raw$PreTransferMistake),
    transfer_accuracy_post = as.numeric(raw$PostTransferMistake),
    transfer_speed_pre = as.numeric(raw$PreTransferSpeed),
    transfer_speed_post = as.numeric(raw$PostTransferSpeed),
    self_efficacy_pre = rowMeans(raw[self_efficacy_pre_items]),
    self_efficacy_post = rowMeans(raw[self_efficacy_post_items]),
    age = as.numeric(raw$age),
    gender = factor(
      as.character(raw$gender),
      levels = c("1", "2", "3"),
      labels = c("female", "male", "other")
    ),
    stringsAsFactors = FALSE
  )

  outcome_specs <- data.frame(
    dv = c(
      "virtual_accuracy_improvement",
      "virtual_speed_improvement",
      "transfer_accuracy_improvement",
      "transfer_speed_improvement",
      "self_efficacy_change"
    ),
    label = c(
      "Improvement in virtual-task accuracy",
      "Improvement in virtual-task speed",
      "Improvement in physical-transfer accuracy",
      "Improvement in physical-transfer speed",
      "Change in self-efficacy"
    ),
    pre_var = c(
      "virtual_accuracy_pre",
      "virtual_speed_pre",
      "transfer_accuracy_pre",
      "transfer_speed_pre",
      "self_efficacy_pre"
    ),
    post_var = c(
      "virtual_accuracy_post",
      "virtual_speed_post",
      "transfer_accuracy_post",
      "transfer_speed_post",
      "self_efficacy_post"
    ),
    transformation = c(
      rep("percent_reduction_post", 4),
      "post_minus_pre"
    ),
    raw_higher_is_better = c(rep(FALSE, 4), TRUE),
    # The supplementary ANCOVAs report conventional two-sided condition tests.
    ancova_alternative = rep("two.sided", 5),
    stringsAsFactors = FALSE
  )
  dat <- .derive_prepost_outcomes(dat, outcome_specs)
  dat <- dat[order(dat$assumed_collection_order), , drop = FALSE]
  rownames(dat) <- NULL

  median_group <- function(values, label) {
    midpoint <- stats::median(values)
    factor(
      ifelse(
        values <= midpoint,
        paste0(label, "_", signif(midpoint, 5), "_or_lower"),
        paste0(label, "_above_", signif(midpoint, 5))
      )
    )
  }
  dat$age_group <- median_group(dat$age, "age")
  dat$baseline_self_efficacy_group <- median_group(
    dat$self_efficacy_pre, "baseline_self_efficacy"
  )
  dat$virtual_accuracy_baseline_group <- median_group(
    dat$virtual_accuracy_pre, "virtual_accuracy"
  )
  dat$virtual_speed_baseline_group <- median_group(
    dat$virtual_speed_pre, "virtual_speed"
  )
  dat$transfer_accuracy_baseline_group <- median_group(
    dat$transfer_accuracy_pre, "transfer_accuracy"
  )
  dat$transfer_speed_baseline_group <- median_group(
    dat$transfer_speed_pre, "transfer_speed"
  )

  dvs <- as.character(outcome_specs$dv)
  spec <- list(
    design = "published_real_data",
    real_study_id = study_id,
    analysis_framework = paste(
      "Five one-tailed equal-variance independent-samples t-tests",
      "of preregistered pretest-posttest outcomes (adaptive greater than fixed)"
    ),
    group_var = "group",
    group_1 = "fixed",
    group_2 = "adaptive",
    dvs = dvs,
    primary_dv = dvs[1],
    # Compatibility metadata for classification code that predates
    # multiple co-primary confirmatory outcomes.
    secondary_dvs = dvs[-1],
    exploratory_dvs = character(),
    covariates = c("age", "gender", "self_efficacy_pre"),
    subgroup_vars = c(
      "gender", "age_group", "baseline_self_efficacy_group",
      "virtual_accuracy_baseline_group", "virtual_speed_baseline_group",
      "transfer_accuracy_baseline_group", "transfer_speed_baseline_group"
    ),
    id_var = "participant_id",
    collection_order_var = "assumed_collection_order",
    collection_order_assumption = paste(
      "The numeric prefix of participant_ID is treated as the assumed",
      "chronological data-collection order."
    ),
    n_per_group = NULL,
    outcomes = data.frame(
      dv = dvs,
      label = outcome_specs$label,
      role = rep("primary", length(dvs)),
      model_id = rep("one_sided_equal_variance_t", length(dvs)),
      stringsAsFactors = FALSE
    ),
    real_adapter_context = list(
      prepost_outcomes = outcome_specs,
      generic_covariates = c("age", "gender", "self_efficacy_pre")
    )
  )

  baseline_state <- phack_start(dat, spec = spec)
  baseline_result <- .real_fit_primary(
    baseline_state, dat, dvs, alpha,
    analysis_type = "standard_primary_comparison",
    strategy = "one_sided_equal_variance_t_test"
  )
  spec$preregistered_result <- baseline_result
  source_metadata <- .real_study_source_metadata(study_id)
  list(
    dat = dat,
    spec = spec,
    preregistered_result = baseline_result,
    metadata = list(
      dataset_type = "published_real_data",
      real_study_id = study_id,
      dataset_id = source_metadata$dataset_id,
      dataset_label = source_metadata$dataset_label,
      study_title = source_metadata$study_title,
      doi = source_metadata$doi,
      osf_project = source_metadata$osf_project,
      sha256 = source_metadata$sha256,
      analysis_framework = spec$analysis_framework,
      historically_preregistered = TRUE,
      n_outcomes = length(dvs),
      n_participants = nrow(dat),
      n_fixed = sum(dat$group == "fixed"),
      n_adaptive = sum(dat$group == "adaptive"),
      collection_order_assumption = spec$collection_order_assumption,
      fixed_across_trials = TRUE
    )
  )
}

load_real_study <- function(study_id = NULL, alpha = 0.05) {
  study_id <- .resolve_real_study_id(study_id)
  switch(
    study_id,
    gnambs_2020_experiment3 = .load_gnambs_2020_experiment3(alpha = alpha),
    makransky_2016_vlab = .load_makransky_2016_vlab(alpha = alpha),
    lui_2025_adaptive_training = .load_lui_2025_adaptive_training(alpha = alpha),
    stop("No loader is configured for real-study identifier: ", study_id)
  )
}
