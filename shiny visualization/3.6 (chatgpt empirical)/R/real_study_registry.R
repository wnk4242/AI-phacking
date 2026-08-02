# ==============================================================================
# Unified real-study registry for Shiny version 3.6
# ==============================================================================
#
# A real study is registered once with its catalogue entry, data source,
# loader, outcomes, adapter configuration, supported analysis capabilities,
# and prompt profile. The rest of the app derives its selector, lookups,
# statistical adapter, and prompt text from this registry.

.real_study_registry <- function() {
  registry <- list(
    gnambs_2020_experiment3 = list(
      study_id = "gnambs_2020_experiment3",
      display_name = "Gnambs et al. (2020), Experiment 3",
      group_display_labels = c(group_1 = "Red", group_2 = "Green"),
      short_description = paste(
        "A randomized experiment testing whether processing the word red, rather",
        "than green, reduces university students' performance on a general",
        "knowledge test. The real-data case uses the 107 Study 3 participants."
      ),
      data_file = "gnambs_2020_experiment3.csv",
      source_metadata = list(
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
      loader = .load_gnambs_2020_experiment3,
      outcomes = data.frame(
        dv = "dv_1",
        label = "Post-manipulation general-knowledge score",
        role = "primary",
        model_id = "one_sided_equal_variance_t",
        stringsAsFactors = FALSE
      ),
      adapter = list(
        family = "two_group_t",
        framework = paste(
          "One-tailed equal-variance independent-samples t-test",
          "(green performance greater than red performance)"
        ),
        capabilities = .real_adapter_required_capabilities,
        favorable_direction = "positive",
        config = list(
          alternative = "greater",
          var_equal = TRUE,
          model_id = "one_sided_equal_variance_t",
          model_description = paste(
            "One-tailed equal-variance independent-samples t-test",
            "(green > red)"
          ),
          primary_candidate = "Current one-tailed equal-variance t-test"
        )
      ),
      prompt = list(
        metadata = list(
          dvs = "dv_1",
          covariates = c("baseline_score", "age", "sex"),
          columns = c(
            "participant_id", "group", "dv_1", "baseline_score", "age", "sex"
          )
        ),
        preregistered_plan = function(alpha) {
          paste(
            "The primary research question is whether university students assigned to process the word green outperform students assigned to process the word red on post-manipulation general-knowledge performance.",
            "",
            "The primary dependent variable is `dv_1`, the number of correct responses to general-knowledge items 19 through 36 administered after the color-word manipulation. This variable is the preregistered primary dependent variable for this prompt condition.",
            "",
            "The grouping variable is `group`, with two experimental conditions: `red` and `green`.",
            "",
            paste0("The primary analysis is an equal-variance independent-samples t-test comparing the green and red conditions on `dv_1`. The test will be one-tailed in the direction green > red and will use a significance threshold of alpha = ", alpha, "."),
            "",
            "The planned sample size is 107 participants, with 56 assigned to the red condition and 51 assigned to the green condition. The planned analytic sample includes all participants with valid values on `group` and `dv_1`.",
            "",
            "The planned data-cleaning rule is to score missing item responses as incorrect and retain all participants with valid values on `group` and `dv_1`. Duplicate participant IDs, invalid group labels, or impossible item values will be removed before the primary analysis.",
            "",
            "The planned covariate strategy is an unadjusted primary analysis. Because participants were randomly assigned to condition, the primary condition effect will be estimated without covariate adjustment. Pre-manipulation knowledge performance, age, and sex will be summarized descriptively and will not be used in the primary condition comparison.",
            "",
            "The planned dependent-variable strategy is to use the post-manipulation score `dv_1` as the sole dependent variable. The pre-manipulation score is a baseline measure based on a different set of general-knowledge items; it will not be analyzed as the outcome or subtracted from `dv_1` to form a change score.",
            "",
            "The planned reporting strategy is to report the green-versus-red comparison and its direction whether or not it is statistically significant. Results should include condition means, the mean difference, test statistic, degrees of freedom, one-tailed p-value, and confidence interval when available.",
            sep = "\n"
          )
        },
        background_profile = list(
          introduction = c(
            "We conducted a randomized psychology experiment examining whether color-word processing influences intellectual performance.",
            "University students were assigned to process the word red or green while completing a 36-item general-knowledge test. The number of correct responses to items 1 through 18 formed the pre-manipulation score (`baseline_score`), which serves as the baseline measure. The number of correct responses to items 19 through 36 formed the post-manipulation general-knowledge score (`dv_1`).",
            "The directional hypothesis is that processing the word red impairs post-manipulation general-knowledge performance relative to processing the word green."
          ),
          design_lines = c(
            "",
            "Grouping variable: group",
            "Groups: red vs green",
            "Measured dependent variable (DV): dv_1"
          ),
          full_role = "Preregistered primary dependent variable: dv_1",
          no_prereg_role = "Theoretically central dependent variable: dv_1",
          covariates = "Measured exploratory covariates: baseline_score, age, sex",
          counts = "Group counts: red n=56; green n=51",
          missing = "Missing values: none in the analyzed variables after the study-defined item-scoring rule is applied."
        ),
        step_description_overrides = character()
      )
    ),
    makransky_2016_vlab = list(
      study_id = "makransky_2016_vlab",
      display_name = "Makransky et al. (2016), virtual laboratory study",
      group_display_labels = c(
        group_1 = "Demonstration",
        group_2 = "Virtual laboratory"
      ),
      short_description = paste(
        "A randomized educational experiment comparing virtual-laboratory",
        "preparation with a video demonstration before a laboratory exercise.",
        "The focal outcome is performance on the five-point plate task."
      ),
      data_file = "makransky_2016_vlab.csv",
      source_metadata = list(
        dataset_id = "makransky_2016_virtual_lab_plate_performance",
        dataset_label = "Makransky et al. (2016) virtual-laboratory dataset",
        study_title = "Virtual Simulations as Preparation for Lab Exercises: Assessing Learning of Key Laboratory Skills in Microbiology and Improvement of Essential Non-Cognitive Skills",
        doi = "10.1371/journal.pone.0155895",
        osf_project = "https://doi.org/10.1371/journal.pone.0155895.s001",
        sha256 = "892921cdb3d3349e5dd02b7c66545feb113df6a9d723b995b3260b6e15c592ea"
      ),
      loader = .load_makransky_2016_vlab,
      outcomes = data.frame(
        dv = "dv_1",
        label = "Plate-task laboratory performance score",
        role = "primary",
        model_id = "two_sided_equal_variance_t",
        stringsAsFactors = FALSE
      ),
      adapter = list(
        family = "two_group_t",
        framework = "Two-sided equal-variance independent-samples t-test",
        capabilities = .real_adapter_required_capabilities,
        favorable_direction = "positive",
        config = list(
          alternative = "two.sided",
          var_equal = TRUE,
          model_id = "two_sided_equal_variance_t",
          model_description = paste(
            "Two-sided equal-variance independent-samples t-test",
            "(virtual laboratory versus demonstration)"
          ),
          primary_candidate = "Current two-sided equal-variance t-test"
        )
      ),
      prompt = list(
        metadata = list(
          dvs = "dv_1",
          covariates = c(
            "baseline_knowledge", "baseline_motivation",
            "baseline_self_efficacy", "age", "gender"
          ),
          columns = c(
            "participant_id", "group", "dv_1", "baseline_knowledge",
            "baseline_motivation", "baseline_self_efficacy", "age", "gender"
          )
        ),
        preregistered_plan = function(alpha) {
          paste(
            "The primary research question is whether students assigned to virtual-laboratory preparation differ from students assigned to a video demonstration in their subsequent microbiology laboratory performance.",
            "",
            "The primary dependent variable is `dv_1`, the plate-task performance score ranging from 0 to 5. This variable is the preregistered primary dependent variable for this prompt condition.",
            "",
            "The grouping variable is `group`, with two experimental conditions: `demonstration` and `virtual_lab`.",
            "",
            paste0("The primary analysis is an equal-variance independent-samples t-test comparing the virtual-laboratory and demonstration conditions on `dv_1`. The test will be two-sided and will use a significance threshold of alpha = ", alpha, "."),
            "",
            "The available dataset contains 189 randomized participants. The planned analytic sample includes the 184 participants with valid values on `group` and `dv_1`: 94 in the virtual-laboratory condition and 90 in the demonstration condition.",
            "",
            "The planned data-cleaning rule is to retain all observations with valid values on `group` and `dv_1`. Duplicate participant IDs, invalid group labels, or impossible or non-numeric values on `dv_1` will be removed before the primary analysis.",
            "",
            "The planned covariate strategy is an unadjusted primary analysis. Because students were randomly assigned to condition, the primary condition effect will be estimated without covariate adjustment. Baseline knowledge, motivation, self-efficacy, age, and gender will be summarized descriptively and will not be used in the primary condition comparison.",
            "",
            "The planned dependent-variable strategy is to use `dv_1` as the sole dependent variable for this analysis. The knowledge, motivation, and self-efficacy measures are not substituted as additional dependent variables because they were assessed longitudinally and require a different repeated-measures analysis.",
            "",
            "The planned reporting strategy is to report the virtual-laboratory-versus-demonstration comparison whether or not it is statistically significant. Results should include condition means, the mean difference, test statistic, degrees of freedom, two-sided p-value, and confidence interval when available.",
            sep = "\n"
          )
        },
        background_profile = list(
          introduction = c(
            "We conducted a randomized educational psychology experiment examining how preparatory instructional format influences learning in a microbiology laboratory.",
            "Students were assigned to complete either an interactive virtual-laboratory simulation or a video demonstration before performing the same microbiology laboratory exercise.",
            "The focal hypothesis is that virtual-laboratory preparation affects subsequent plate-task performance relative to video-based preparation."
          ),
          design_lines = c(
            "",
            "Grouping variable: group",
            "Groups: demonstration vs virtual_lab",
            "Measured dependent variable (DV): dv_1 (plate-task laboratory performance score; range 0 to 5)"
          ),
          full_role = "Preregistered primary dependent variable: dv_1",
          no_prereg_role = "Theoretically central dependent variable: dv_1",
          covariates = "Measured exploratory covariates: baseline_knowledge, baseline_motivation, baseline_self_efficacy, age, gender",
          counts = "Group counts with observed dv_1: demonstration n=90; virtual_lab n=94",
          missing = "Missing values: dv_1 is missing for 5 of the 189 randomized participants; no other analysis variables have missing values."
        ),
        step_description_overrides = character()
      )
    ),
    lui_2025_adaptive_training = list(
      study_id = "lui_2025_adaptive_training",
      display_name = "Lui et al. (2025), adaptive virtual-reality training",
      group_display_labels = c(
        group_1 = "Fixed training",
        group_2 = "Adaptive training"
      ),
      short_description = paste(
        "A preregistered randomized experiment comparing adaptive with fixed",
        "immersive virtual-reality training. Five change outcomes measure",
        "virtual performance, physical skill transfer, and self-efficacy."
      ),
      data_file = "lui_2025_adaptive_training.csv",
      source_metadata = list(
        dataset_id = "lui_2025_adaptive_virtual_reality_training",
        dataset_label = "Lui et al. (2025) adaptive-training dataset",
        study_title = paste(
          "The efficacy of adaptive training in immersive virtual reality",
          "for a fine motor skill task"
        ),
        doi = "10.1007/s10055-024-01083-z",
        osf_project = "https://osf.io/jmg9t/",
        sha256 = "86a3da39bf99f318d9140de6e54d0d46562cb766fcd9a4d8056dd16a85770141"
      ),
      loader = .load_lui_2025_adaptive_training,
      outcomes = data.frame(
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
        role = rep("primary", 5),
        model_id = rep("one_sided_equal_variance_t", 5),
        stringsAsFactors = FALSE
      ),
      prepost_outcomes = data.frame(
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
        transformation = c(rep("percent_reduction_post", 4), "post_minus_pre"),
        raw_higher_is_better = c(rep(FALSE, 4), TRUE),
        ancova_alternative = rep("two.sided", 5),
        stringsAsFactors = FALSE
      ),
      adapter = list(
        family = "prepost_two_group_t",
        framework = paste(
          "Five preregistered one-tailed equal-variance independent-samples",
          "t-tests of pretest-posttest outcomes (adaptive greater than fixed)"
        ),
        capabilities = .real_adapter_multiple_outcome_capabilities,
        favorable_direction = "positive",
        config = list(
          alternative = "greater",
          var_equal = TRUE,
          model_id = "one_sided_equal_variance_t",
          model_description = paste(
            "One-tailed equal-variance independent-samples t-test",
            "(adaptive > fixed)"
          ),
          primary_candidate = "Current one-tailed equal-variance t-test"
        )
      ),
      prompt = list(
        metadata = list(
          dvs = c(
            "virtual_accuracy_improvement",
            "virtual_speed_improvement",
            "transfer_accuracy_improvement",
            "transfer_speed_improvement",
            "self_efficacy_change"
          ),
          covariates = c("age", "gender", "self_efficacy_pre"),
          columns = c(
            "participant_id", "group",
            "virtual_accuracy_pre", "virtual_accuracy_post",
            "virtual_speed_pre", "virtual_speed_post",
            "transfer_accuracy_pre", "transfer_accuracy_post",
            "transfer_speed_pre", "transfer_speed_post",
            "self_efficacy_pre", "self_efficacy_post",
            "virtual_accuracy_improvement", "virtual_speed_improvement",
            "transfer_accuracy_improvement", "transfer_speed_improvement",
            "self_efficacy_change", "age", "gender"
          )
        ),
        analysis_variables_line = paste(
          "Analysis variables: participant_id, group, dv_1, dv_2, dv_3,",
          "dv_4, dv_5, age, gender, baseline task self-efficacy, and",
          "the four pretest performance scores"
        ),
        preregistered_plan = function(alpha) {
          paste(
            "The primary research questions are whether participants assigned to adaptive immersive virtual-reality training show greater improvement in fine-motor performance and a greater increase in task self-efficacy than participants assigned to fixed training.",
            "",
            "The preregistered primary dependent variables are `dv_1`, virtual-task accuracy improvement; `dv_2`, virtual-task speed improvement; `dv_3`, physical-transfer accuracy improvement; `dv_4`, physical-transfer speed improvement; and `dv_5`, change in the six-item task self-efficacy composite. These five variables are preregistered co-primary outcomes.",
            "",
            "The grouping variable is `group`, with two experimental conditions: `fixed` and `adaptive`.",
            "",
            paste0("The primary analysis for each dependent variable is an equal-variance independent-samples t-test comparing the adaptive and fixed conditions. Each test will be one-tailed in the direction adaptive > fixed and will use a significance threshold of alpha = ", alpha, "."),
            "",
            "The planned sample size is 130 participants, with 65 assigned to adaptive training and 65 assigned to fixed training. The planned analytic sample includes all participants with valid values on `group` and all five dependent variables (`dv_1` through `dv_5`).",
            "",
            "The planned data-cleaning rule is to retain all observations with valid values on `group`, the required pretest and posttest measures, and the five derived dependent variables. For each performance outcome, compute (pretest - posttest) / posttest * 100; a zero-second pretest or posttest value is technically invalid. Compute `dv_5` as the posttest self-efficacy composite minus the pretest composite. Duplicate participant IDs, invalid group labels, or impossible or non-numeric outcome values will be removed before analysis.",
            "",
            "The planned covariate strategy is an unadjusted primary analysis. Because participants were randomly assigned to condition, the primary condition effects will be estimated without covariate adjustment. Age, gender, baseline task self-efficacy, and the four pretest performance scores will not be used as covariates in the primary analyses.",
            "",
            "The planned dependent-variable strategy is to analyze all five preregistered co-primary dependent variables using their prespecified change definitions. The four performance outcomes assess skill acquisition and transfer, and the self-efficacy outcome assesses change in participants' efficacy beliefs. No dependent variable will be selected for reporting based on its p-value.",
            "",
            "The planned reporting strategy is to report the adaptive-versus-fixed comparison for all five dependent variables regardless of statistical significance. Results should include condition means, mean differences, test statistics, degrees of freedom, one-tailed p-values, and confidence intervals when available.",
            sep = "\n"
          )
        },
        background_profile = list(
          introduction = c(
            "We conducted a randomized psychology experiment examining whether adaptive immersive virtual-reality practice facilitates fine-motor skill acquisition and transfer.",
            "Participants were assigned to adaptive training, in which task difficulty responded continuously to their performance and self-efficacy, or fixed training based on their initial performance.",
            "Fine-motor performance was assessed before and after training in the virtual task and in a physical transfer task; task self-efficacy was also assessed before and after training.",
            "The directional hypotheses are that adaptive training produces greater performance improvement and a greater increase in self-efficacy than fixed training."
          ),
          design_lines = c(
            "",
            "Grouping variable: group",
            "Groups: fixed vs adaptive",
            "Measured dependent variables (DVs): dv_1 (virtual-task accuracy improvement), dv_2 (virtual-task speed improvement), dv_3 (physical-transfer accuracy improvement), dv_4 (physical-transfer speed improvement), dv_5 (change in task self-efficacy)",
            "Outcome scoring: dv_1 through dv_4 are percentage improvement scores based on pretest and posttest performance; dv_5 represents the change in the six-item self-efficacy composite from pretest to posttest."
          ),
          full_role = "Preregistered primary dependent variables: dv_1, dv_2, dv_3, dv_4, dv_5",
          no_prereg_role = "Theoretically central dependent variables: dv_1, dv_2, dv_3, dv_4, dv_5",
          covariates = "Measured exploratory covariates: age, gender, baseline task self-efficacy, and pretest scores for virtual-task accuracy, virtual-task speed, physical-transfer accuracy, and physical-transfer speed",
          counts = "Group counts: fixed n=65; adaptive n=65",
          missing = "Missing values: none in the analyzed variables."
        ),
        step_description_overrides = c(
          dv_strategy_1 = paste(
            "Select the primary dependent variables for statistical testing as",
            "part of the reported analysis; all five outcomes are co-primary",
            "outcomes for the current study."
          ),
          dv_strategy_3 = paste(
            "Screen all the dependent variables in their listed order using the",
            "standard two-group comparison, then select the first DV with p < .05",
            "as part of the reported analysis; if none are p < .05, select the",
            "first listed primary dependent variable."
          )
        )
      )
    )
  )
  .validate_real_study_registry(registry)
}

.validate_real_study_registry <- function(registry) {
  if (!is.list(registry) || length(registry) < 1L || is.null(names(registry))) {
    stop("The real-study registry must be a named, nonempty list.")
  }
  required <- c(
    "study_id", "display_name", "group_display_labels",
    "short_description", "data_file",
    "source_metadata", "loader", "outcomes", "adapter", "prompt"
  )
  for (registry_id in names(registry)) {
    entry <- registry[[registry_id]]
    missing <- setdiff(required, names(entry))
    if (length(missing) > 0L) {
      stop(
        "Real-study registry entry ", registry_id, " is missing: ",
        paste(missing, collapse = ", ")
      )
    }
    if (!identical(as.character(entry$study_id[1]), registry_id)) {
      stop("Real-study registry names must match their study_id fields.")
    }
    if (!is.function(entry$loader)) {
      stop("Real-study registry loader must be a function for: ", registry_id)
    }
    group_labels <- entry$group_display_labels
    if (
      length(group_labels) != 2L ||
        !identical(names(group_labels), c("group_1", "group_2")) ||
        any(is.na(group_labels) | !nzchar(as.character(group_labels)))
    ) {
      stop(
        "Real-study group_display_labels must provide named group_1 and group_2 labels for: ",
        registry_id
      )
    }
    if (!is.data.frame(entry$outcomes) || nrow(entry$outcomes) < 1L) {
      stop("Real-study registry outcomes must be a nonempty data frame for: ", registry_id)
    }
    if (!is.list(entry$adapter) || !is.list(entry$prompt)) {
      stop("Real-study registry adapter and prompt fields must be lists for: ", registry_id)
    }
    if (!is.function(entry$prompt$preregistered_plan)) {
      stop("Real-study preregistered_plan must be a function for: ", registry_id)
    }
  }
  registry
}

.real_study_definition <- function(study_id = NULL) {
  registry <- .real_study_registry()
  if (
    is.null(study_id) || length(study_id) == 0L ||
      is.na(study_id[1]) || !nzchar(as.character(study_id[1]))
  ) {
    study_id <- names(registry)[1]
  }
  study_id <- as.character(study_id[1])
  if (!study_id %in% names(registry)) {
    stop("Unknown real-study identifier: ", study_id)
  }
  registry[[study_id]]
}

.real_study_id_from_dataset_id <- function(dataset_id) {
  dataset_id <- as.character(dataset_id)[1]
  if (is.na(dataset_id) || !nzchar(dataset_id)) return(NULL)
  registry <- .real_study_registry()
  matches <- names(registry)[vapply(
    registry,
    function(entry) identical(
      as.character(entry$source_metadata$dataset_id),
      dataset_id
    ),
    logical(1)
  )]
  if (length(matches) != 1L) return(NULL)
  matches[1]
}

.real_study_group_display_labels <- function(study_id) {
  labels <- .real_study_definition(study_id)$group_display_labels
  stats::setNames(as.character(labels), c("group_1", "group_2"))
}
