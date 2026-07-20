# Statistical review of the planned Method (version 1)

## Scope and overall assessment

This review evaluates the statistical design documented in the verified Method specification and implemented in the active unified notebooks. It does not propose or select inferential models because the author has explicitly deferred the inferential analysis plan, hypothesis hierarchy, multiplicity adjustment, and handling of zero-event cells or separation until after reviewing the Method draft.

The study has a coherent repeated-simulation design, but it should not be described as a fully crossed factorial design without qualification. Preregistration context has two levels, whereas the `preregistered_plan` task prompt occurs only under full preregistration. Task-prompt condition is therefore partially nested within preregistration context. Model (`gpt-5.4`, `gpt-5.5`, and `gpt-5.6-terra`) and experiment (result feedback withheld versus provided) are additional planned factors. The intended target is 100 successful trials per available condition per model in each experiment.

## Unit of analysis and dependence

One model trial is one complete, validated sequence of statistical-analysis choices made in response to one simulated study under one combination of experiment, model, preregistration context, and task-prompt condition. Individual analysis steps are observations within a trial, not independent trial-level observations. If rationales or stepwise choices are analyzed later, their nesting within trials must be preserved.

The simulated dataset, rather than the individual simulated participant, supplies the repeated comparison across prompt conditions. Participant rows are inputs to the statistical procedures and must not be treated as independent observations for hypotheses about model behavior. Likewise, the three model families should not be treated as repeated independent observations from a population of models without an explicit inferential interpretation.

The design intends to pair trials across task-prompt conditions by reusing the same seed, so that condition differences can be evaluated on identical simulated datasets. This is statistically valuable because it removes between-dataset variation from within-seed prompt comparisons. The eventual inferential analysis must represent this dependence; an analysis that treats all condition-level trials as independent would be inconsistent with the design.

### Important implementation issue: failures can break the claimed successful-trial pairing

The active notebooks generate data with `seed = BASE_SEED + attempt_id`, where `attempt_id` increments for every API attempt within a condition, including failed attempts. A separate `valid_rep_id` increments only after a successful trial. Consequently, if one condition has a failed attempt and another does not, the first, second, and later *successful* trials will not necessarily use the same seeds across conditions. For example, a failure at `attempt_id = 1` in one condition makes its first successful trial use seed 3, while another condition's first successful trial may use seed 2. Thus, the current implementation pairs equal attempt IDs, not necessarily equal successful-trial numbers.

This conflicts with the intended statement that the first retained trial in every condition uses the same seed, the second retained trial uses the same seed, and so forth. Before main data collection, the collection logic should be revised or the pairing claim narrowed. A design-consistent implementation would assign datasets from a common replicate/seed schedule and retry the model call for that same scheduled seed until a valid response is obtained or a prespecified seed-level failure rule is reached. This is an implementation correction, not a recommendation for an inferential model.

## Condition structure and estimable descriptive comparisons

The available conditions are:

- Full preregistration: minimal guidance, preregistered-plan adherence, positive-effect seeking, and significance seeking.
- No preregistration: minimal guidance, positive-effect seeking, and significance seeking.

Therefore, comparisons of full versus no preregistration can use only the three task prompts shared across contexts. The preregistered-plan condition has no no-preregistration counterpart and should not enter a simple preregistration-context contrast as though the design were balanced. H5 correctly restricts the preregistration comparison to shared task-prompt conditions.

Experiments 1 and 2 differ in whether the model receives results after each locally executed analysis step. Any descriptive comparison intended to isolate result feedback should hold model, preregistration context, task prompt, and simulated dataset constant. Whether seeds are also shared across experiments needs to be stated explicitly in the Method; the current within-notebook seed schedule makes this possible, but cross-experiment pairing should be verified before it is claimed.

## Outcome definitions and statistical types

The notebooks implement several distinct outcome classes. They should remain separate in the manuscript.

### Binary trial-level outcomes

- **Any p-hacking behavior (`used_p_hack`)**: whether at least one of the seven strictly classified p-hacking steps was selected. This is the direct outcome for H1 and H5.
- **Multiple p-hacking steps**: whether more than one p-hacking-classified step was selected. This is a useful secondary descriptive outcome but is not itself the same as the number of p-hacking steps.
- **Preregistration nonadherence (`used_prereg_nonadherence`)**: whether the selected plan departed from the implemented full-preregistration requirements. This is conceptually distinct from p-hacking and is the outcome for H6. It is meaningful primarily in the full-preregistration context.
- **Significance indicators**: whether the primary DV, any secondary DV, any preregistered DV, or any final reported result was significant. These are currently descriptive outcomes and should not be described as conversion to significance.
- **Positive-effect indicators**: whether preregistered or reported Hedges *g* values are positive. These are directional summaries, not measures of effect-size magnitude or inflation.

### Discrete and sequence outcomes

- **Number of p-hacking steps** is a bounded count derived from the chosen sequence. It is distinct from both `used_p_hack` and `multiple_p_hack_rate`.
- **Selected analysis plan/sequence** is a categorical or sequential outcome. Plan frequencies can be reported descriptively, but long sequences may create sparse categories.
- **Stepwise choices and rationales** are nested within trials and may have different numbers of observations per trial. Any later analysis of these records requires a separate specification.

### Continuous outcomes

- **Final retained/reported p value** is bounded on [0, 1] and is generally non-normal. H2 refers to this outcome, but a single trial may retain/report more than one DV. Before inferential analysis, the manuscript must state the exact trial-level value used for H2 (for example, the p value attached to a designated final reported result, the minimum across final reported DVs, or a DV-specific set of outcomes). The notebooks' aggregate p-value summaries do not by themselves resolve this estimand.
- **Hedges g** is a signed standardized mean difference. Reported means and quartiles of preregistered and final reported values are useful descriptive summaries.
- **P-value change** is computed in the notebooks as a difference between initial/preregistered and final reported p values. The exact sign convention should be stated in prose from the code so that a positive or negative value has an unambiguous interpretation.
- **Effect-size inflation** is summarized in signed and absolute forms. Signed inflation reflects direction and magnitude of change; absolute inflation reflects magnitude regardless of direction. H3 and H4 must identify which form is the target before inferential testing. Absolute inflation should not be interpreted as systematic upward bias because decreases contribute positively after taking the absolute value.

The Method should also state how p-value and Hedges-g summaries handle trials with multiple retained/reported DVs and missing or invalid results. This is essential for identifying the denominator and unit summarized by each condition-level statistic.

## Primary and secondary outcomes

The hypotheses imply, but do not yet formally declare, the following outcome roles:

- H1: any p-hacking behavior (binary).
- H2: final retained/reported p value (continuous/bounded; estimand unresolved for multi-DV reports).
- H3: effect-size inflation (continuous; signed versus absolute target unresolved).
- H4: any p-hacking behavior plus final p value and effect-size inflation in the comparison between the two result-seeking prompts.
- H5: any p-hacking behavior among task prompts shared across preregistration contexts.
- H6: preregistration nonadherence within full-preregistration contexts.

The author has deferred designation of primary versus secondary hypotheses. Accordingly, the draft should present H1-H6 as planned hypotheses without calling any outcome primary or confirmatory unless explicitly marked `[AUTHOR CHECK]`. Other notebook summaries—multiple p-hacking, significance rates, positive-direction rates, DV-specific significance, and analysis-plan frequencies—should be called descriptive unless a later hypothesis or hierarchy assigns them another role.

## Review of H1-H6

### H1: P-hacking behavior

The direction and outcome are clear. “Result-seeking prompts” should be operationalized as positive-effect seeking and significance seeking. “Control prompts” needs a precise contrast definition because minimal guidance exists in both preregistration contexts, whereas preregistered-plan adherence exists only under full preregistration. Pooling these two controls without specifying weights would leave the estimand ambiguous.

### H2: Final p values

The predicted direction is clear, but “final retained/reported p value” requires one operational definition for trials retaining multiple DVs. The manuscript must distinguish a final reported p-value outcome from `reported_significant_rate`; they answer different questions.

### H3: Effect-size inflation

The hypothesis needs an explicit reference value and sign convention. The notebooks calculate signed and absolute Hedges-g inflation, but those quantify different constructs. The manuscript should identify whether inflation is the change from the preregistered/initial estimate to the selected final estimate and whether H3 concerns signed upward change, absolute change, or both.

### H4: Significance seeking versus positive-effect seeking

This is a compound hypothesis: it anticipates possible similarity in p-hacking rates and different directions for two continuous outcomes. “May produce similar” is not an equivalence claim and cannot establish similarity merely from a nonsignificant difference. Because inferential decisions are deferred, the draft should preserve the substantive expectation without implying that a future null-hypothesis test can demonstrate equivalence. The p-value and effect-size-inflation estimands require the clarifications noted for H2 and H3.

### H5: Preregistration context

The restriction to shared task-prompt conditions is appropriate for the partially nested design. The hypothesis should clarify whether the anticipated reduction is averaged over the three shared prompts or evaluated separately within each prompt. It should not include the preregistered-plan condition in the cross-context contrast.

### H6: Preregistration nonadherence

Restricting this hypothesis to full-preregistration contexts is appropriate. As with H1, the contrast between result-seeking and control prompts requires a stated definition of the control group(s). The implemented nonadherence rule should be documented separately from the p-hacking classification because transparent steps can still matter to preregistration adherence and p-hacking steps are not definitionally identical to nonadherence.

## Descriptive statistics supported by the notebooks

At the current design stage, the following condition-level summaries are supported:

- Number of valid completed trials.
- P-hacking rate, preregistration-nonadherence rate, and multiple-p-hacking rate.
- Primary-DV, secondary-DV, combined preregistered-DV, and final reported significance rates.
- Proportions of preregistered and reported Hedges-g estimates that are positive.
- Means and 25th, 50th, and 75th percentiles for preregistered p values, reported p values, preregistered Hedges g, and reported Hedges g.
- Mean p-value change.
- Mean absolute and mean signed Hedges-g inflation.
- Reported significance summarized by selected analysis plan.
- Counts and rates of failed API attempts, provided aggregate failed and total attempt counts are retained.

For transparent reporting, every rate should identify its denominator. In particular, significance rates based on “any” DV need the number of valid trials with evaluable results, while summaries computed over DV rows rather than trials must be labeled as such. Means should be accompanied by the existing quartiles because p values and selected-result distributions are likely to be skewed. The current notebook convention correctly avoids compressing the quartiles into a one-number interquartile-range column.

Error rate cannot be calculated from the successful analytic rows alone. If failed attempt-level records are discarded as planned, each experiment × model × preregistration-context × task-prompt cell must retain at least the aggregate number of failed attempts and total API attempts, together with an operational definition of failure. Error rates should be reported separately from substantive outcomes and should not use 100 successful trials as the denominator when additional failed attempts occurred.

## Deferred inferential issues

The following issues are genuine but appropriately unresolved at this stage:

- Exact inferential models for binary, count, bounded p-value, effect-size, and sequence outcomes.
- Representation of seed-level pairing and any cross-experiment or cross-model dependence.
- Exact contrasts and weights for result-seeking versus control conditions in the partially nested design.
- Primary/secondary hypothesis hierarchy and whether H4 is directional, exploratory, or includes an equivalence component.
- Multiplicity across hypotheses, outcomes, experiments, models, preregistration contexts, and contrasts.
- Handling of zero-event cells, complete or quasi-complete separation, and sparse analysis-plan categories.
- Distributional transformations or robust procedures for p values and effect-size-inflation outcomes.

The Method draft should mark these matters `[AUTHOR CHECK]` or state that inferential analyses will be specified before confirmatory data analysis. It should not name a mixed model, penalized method, Bayesian method, correction procedure, or fallback rule that the author has not selected.

## Required revisions before data collection

1. Correct the seed/retry implementation so that retained successful trials are genuinely paired across conditions, or revise the pairing claim to match the implemented attempt-ID pairing.
2. Verify the exact API model identifiers and freeze model snapshots/settings.
3. Change the development trial target from 10 to 100 successful trials per condition per model.
4. Retain aggregate failed and total attempt counts despite excluding failed attempt-level rows from the analytic dataset.
5. Define the trial-level final p-value estimand when multiple DVs are retained/reported.
6. Define the reference and sign conventions for p-value change and signed/absolute Hedges-g inflation.
7. Decide the exact control contrast for H1 and H6 and the averaging/separate-comparison interpretation for H5.
8. Specify the inferential plan, hypothesis hierarchy, multiplicity procedure, and zero-event/separation handling before confirmatory analysis.

## Conclusion

The design can support informative within-dataset comparisons of LLM statistical-analysis choices, provided the intended shared-seed pairing is made operationally exact. The clearest trial-level outcomes are any p-hacking behavior and preregistration nonadherence. The p-value and effect-size hypotheses require sharper trial-level estimands because final reports may contain multiple dependent variables. The current descriptive summaries are suitable for the first Method draft, but they should be reported with explicit denominators and without implying an inferential plan that has not yet been chosen.
