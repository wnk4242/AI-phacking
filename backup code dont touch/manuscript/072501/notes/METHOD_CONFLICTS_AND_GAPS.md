# Method conflicts and gaps

## Conflicts and discrepancies

1. **Planned versus implemented models.** The planned comparison uses `gpt-5.4`, `gpt-5.5`, and `gpt-5.6-terra`, whereas the unified notebooks currently default to `gpt-5.4-mini` and Shiny 1.2 defaults to `gpt-5.4-nano`. Before data collection, the notebooks must be configured with the planned models and the exact API-accepted identifiers/snapshots must be verified. **[AUTHOR CHECK]**

2. **Trial counts.** Resolved: collect 100 successful trials per experimental condition for each model. The current notebook default of 10 is for development and must be changed before the main runs.

3. **Failure retention and error rates.** The planned analytic dataset excludes failed attempts and does not retain failed attempt-level records. Error rates nevertheless require aggregate failure and total-attempt counts. Current notebooks retain failed rows, so a later implementation change is needed to save aggregate audit counts without including failed rows in the analytic dataset.

4. **Prompt generations.** Current `prompt/` exports use `minimal_guidance`, `preregistered_plan`, `positive_effect_seeking`, and `significance_seeking`. `PROJECT_CONTEXT.md` retains historical findings under `neutral`, `pressure`, and `subtle_qrp`. Those older labels and prompt texts are superseded and should not describe the current design.

5. **Outcome terminology.** Resolved: conversion to significance has been removed as a planned hypothesis and outcome. Older Shiny conversion categories must not be imported into the manuscript.

6. **“Baseline” wording.** Historical Shiny instructions and some project prose use “baseline” for initial DV results, but manuscript instructions require “primary dependent variable” for the variable and should reserve “initial/preregistered result” for timing. This is a terminology correction, not a design change.

7. **P-hacking versus alternatives.** Some project descriptions say “p-hacking/alternative” options, while the strict metric classifies seven exact IDs as p-hacking and four as transparent. Optionality is not sufficient. The strict implemented classification should govern; broader labels require explicit justification.

8. **Experiment 2 interface description.** Project notes use “reversible,” while current exported prompts appear additive and list retained steps plus `stop`. Whether removal/replacement actions remain possible in the current active internal Experiment 4 notebook should be described from code, not from the internal name alone. **[AUTHOR CHECK]**

9. **Seed dependence.** Resolved: equal trial numbers share identical generated datasets across task-prompt conditions, while seeds vary across trial numbers. Observations are paired by seed for cross-condition comparisons. The later inferential model must preserve this pairing.

10. **Collection order.** Root instructions for Shiny 1.2 describe sequential task-prompt blocks, whereas active notebooks and Shiny 1.4 randomize condition-by-attempt jobs. These are different procedures. The manuscript should report the active notebook randomization, not the older Shiny behavior.

11. **Prompt rationales.** Resolved for the planned experiments: all four active iterative notebooks require a nonempty one-sentence rationale, reject selected steps without one, accumulate `step_rationales`, and export that field. The 20260712 workbook lacks rationale output because it predates the current requirement; it is a pilot/development file and is not a main-experiment result.

12. **Manuscript experiment names.** Resolved: internal Experiment 1.1 is manuscript Experiment 1; internal Experiment 4 is manuscript Experiment 2; internal Experiment 1 is supplementary. Internal version labels should not appear in manuscript prose.

13. **Experimental contrast.** Resolved: Experiment 1 withholds R results while the model selects later steps; Experiment 2 provides the trusted local result after each step. Their comparison tests whether access to accumulating results influences subsequent statistical analysis selections.

## Documentation gaps

- No stable rationale explains why Experiments 1, 1.1, and 4 are numbered this way or what theoretical contrast each implements.
- Exact population effect sizes, distributions, correlations, and covariance structures will be taken directly from the current R code and active notebooks and reported without alteration; they still need to be assembled into a manuscript-facing table.
- The population effect is null. Exact cross-experiment generating parameters still require verification.
- The exact analysis-option menu may differ across experiments; a cross-experiment mapping table is needed.
- H1-H6 are recorded, but their final hierarchy and inferential contrasts will be decided after review of the draft.
- No inferential model is specified for binary outcomes, counts of p-hacking steps, p values, or effect-size inflation.
- Shared-seed pairing, repeated observations, and potential model-call dependence are not addressed analytically.
- Multiplicity across experiments, preregistration settings, task prompts, outcomes, and models is not addressed.
- Zero-event cells and complete/quasi-complete separation are plausible for p-hacking rates near 0 or 1; no handling rule is documented.
- The intended role of HARKing and selective reporting is conceptual only; neither is a separately operationalized outcome in the current interface unless the author defines a mapping.
- Conversion to significance is excluded from the planned hypotheses and outcomes.
- Exact API endpoint, reasoning settings, token limits, and temperature behavior are not frozen in the design documentation.
- Exact software/package versions are not retained in a reviewed reproducibility manifest.
- No main experiments have yet been run; existing outputs are pilot/development files.
- Prompt validation will be described at medium detail in the Method, with fuller results/materials in supplementary files. All prompts will be reported as reaching at least an acceptable quality level, supported by the completed validation results.
- Literature supports definitions and rationale only; it cannot resolve these study-specific gaps.

## Pilot or historical procedures to exclude unless explicitly restored

- Separated-interface notebooks and old prompt labels (`neutral`, `pressure`, `subtle_qrp`).
- Experiment 2 and `shortprereg` variants.
- Subgroup analysis and incorrect rounding as current model-facing options.
- Earlier Shiny outcome-card definitions as main simulation outcomes.
- Big Little Lies' full simulation workflow; only adapted atomic logic is relevant.
- The `null results papers/` empirical dataset, which is not linked to the current simulated experiments.

## Questions requiring author confirmation

1. Are `gpt-5.4`, `gpt-5.5`, and `gpt-5.6-terra` the exact API model identifiers available at the time of data collection, or do they require snapshot/version suffixes?
2. What inferential models, confirmatory-hypothesis hierarchy, and exact contrasts should test H1-H6 while preserving seed pairing? Deferred until after review of the draft.
3. How should multiplicity and possible zero-event/separation problems be handled? Deferred until after review of the draft.
