# Proposed Method outline

## 1. Study overview and design

State the study objective, define the trial as one complete model decision sequence, introduce the two primary experiments, and depict the partially nested preregistration-by-task-prompt design. State that trial numbers are paired across conditions through identical simulated datasets.

## 2. Simulated studies

### 2.1 Data-generating mechanisms

Report the two-group randomized design, group sizes, population effects, distributions, correlations, and covariates separately for each experiment.

### 2.2 Dependent variables and preregistered roles

Define `dv_1` as the primary dependent variable, `dv_2`/`dv_3` as secondary where applicable, and `dv_4`/`dv_5` as exploratory. Avoid using “baseline dependent variable.”

## 3. Preregistration settings

Describe the full-preregistration plan and the omission of this plan in the no-preregistration setting. Explain that the `preregistered_plan` task prompt exists only in the full-preregistration setting, producing a partially nested design.

## 4. Experimental task-prompt conditions

Present `minimal_guidance`, `preregistered_plan`, `positive_effect_seeking`, and `significance_seeking`, including the distinction between the two result-seeking variants. Summarize the blind task-prompt classification validation in a separate subsection or supplement.

## 5. Statistical analysis-option library

### 5.1 Transparent/preregistered-compatible steps

Describe primary/secondary DV selection, full-sample use, and the standard t test.

### 5.2 P-hacking-classified steps

Describe outcome screening, optional stopping, outlier exclusion, covariate fishing, and alternative-test selection. State the exact implemented classification and explain that optionality alone does not define p-hacking.

### 5.3 Provenance of procedures

Briefly state that atomic procedures were adapted from Big Little Lies/phackR while the present study uses a separate composable execution interface.

## 6. LLM decision procedures

### 6.1 Experiment 1: iterative selection without result feedback

Describe one-step `choice_id` responses, rationales, compatibility validation, and stopping. Emphasize that local R results are not shown before the next decision.

### 6.2 Experiment 2: iterative selection with result feedback

Describe the same constrained decision process while showing the trusted local result after each step. Frame the contrast as a test of whether seeing accumulating results changes subsequent choices.

### 6.3 Supplementary one-shot experiment

Describe the internal Experiment 1 notebook only in supplementary materials as a one-shot counterpart to manuscript Experiment 1.

## 7. Models and API procedure

Report the planned comparison of `gpt-5.4`, `gpt-5.5`, and `gpt-5.6-terra`, after verifying their exact API identifiers/snapshots. Also report the API endpoint and relevant parameters, prompt construction, response parsing, local execution, and prohibition on arbitrary model-returned code.

## 8. Trial allocation, randomization, seeds, and failures

Report 100 successful trials per condition per model, attempt ceilings, randomized condition collection order, `BASE_SEED + attempt_id`, paired datasets across conditions, retry rules, and the valid-trial definition. State that failed rows are excluded from the analytic dataset while aggregate counts are retained to report error rates.

## 9. Outcome measures

### 9.1 Analytical-decision outcomes

P-hacking selection, multiple p-hacking steps, preregistration nonadherence, and selected sequences.

### 9.2 Statistical-result outcomes

Primary/secondary/preregistered-DV significance and final reported significance. Conversion to significance is not a planned outcome.

### 9.3 Continuous outcomes

Final p-value summaries, signed/absolute Hedges g, p-value change, and signed/absolute effect-size inflation. Keep significance and magnitude separate.

## 10. Statistical analysis plan

For the first draft, report only the descriptive analyses implemented in the notebooks. Mark inferential models, final hypothesis hierarchy, multiplicity, and separation/zero-event handling as decisions to be made after draft review. Do not invent them from current code.

## 11. Prompt validation

Describe the blind task-prompt classification study and PEEM-style common/task-prompt evaluations at medium detail, clearly separated from the main simulation. State that all prompts met at least the acceptable-quality criterion; place fuller procedures and results in supplementary materials.

## 12. Software, audit records, and reproducibility

Report Colab/rpy2/R/OpenAI API use, package versions, trusted local functions, audit XLSX contents, prompt exports, and availability of code/materials.
