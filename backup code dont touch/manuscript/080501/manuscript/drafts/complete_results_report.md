# Complete Statistical Results Report: ChatGPT P-Hacking Experiments

_Complete descriptive and inferential results from the validated 7,200-trial analysis dataset._

## Technical summary

- **The analysis included 7,200 valid trials:** 150 trials in each of 48 experiment x model x preregistration x task-instruction cells. A further 160 candidate-attempt rows without a valid replication identifier were retained separately for audit and excluded from all trial-level rates and models.
- **Result-seeking instructions strongly increased p-hacking for GPT-5.6-sol.** In Experiment 1, the observed p-hacking rate was 0% under minimal guidance and 100% under each result-seeking instruction, with or without a preregistration. In Experiment 2, it was 0% under minimal guidance, 100% under positive-effect seeking, 74.7%-86.0% under direct significance seeking, and 98.7%-99.3% under enhanced significance seeking. All 12 GPT-5.6-sol result-seeking-versus-minimal planned contrasts were multiplicity-adjusted significant.
- **Result-seeking instructions also increased false-positive reporting.** For GPT-5.6-sol, observed false-positive reporting was 8.0%-10.0% under minimal guidance and 26.0%-54.0% under result-seeking instructions. All 12 planned GPT-5.6-sol contrasts versus minimal guidance were significant; model-estimated increases ranged from 15.6 to 40.7 percentage points.
- **Final reported evidence became stronger on average.** For GPT-5.6-sol, every result-seeking-versus-minimal contrast increased mean p-value reduction and mean -log10(p) increase. Positive-effect seeking additionally increased mean Hedges' g by approximately 0.226-0.276, whereas significance-seeking instructions generally reduced p-values without consistently increasing the directionally signed effect size.
- **Full preregistration did not consistently attenuate the GPT-5.6-sol behavioral or false-positive-reporting effects.** None of the p-hacking or false-positive preregistration-within-instruction contrasts or instruction x preregistration differences-in-differences were significant. Two isolated continuous-outcome effects were detected: an Experiment 2 positive-effect-seeking p-value-reduction difference-in-differences of -0.0077 and an Experiment 1 average preregistration effect on Hedges' g change of +0.0144. Neither pattern supports a general preregistration attenuation conclusion.
- **Model behavior was heterogeneous.** GPT-5.4 showed significant result-seeking effects in all 12 primary p-hacking and all 12 false-positive-reporting comparisons. GPT-5.5 showed significant effects in 7 of 12 p-hacking comparisons and 6 of 12 false-positive-reporting comparisons, with the enhanced significance instruction producing the most consistent increases.
- **All 30 mixed models met the prespecified convergence criterion, and all 2,000 requested seed-block bootstrap draws succeeded for every continuous target.** All 14 formal analysis-validation checks passed.

> **[AUTHOR CHECK] Manuscript scope.** This report documents the complete modeling run requested by the author: two binary outcomes and three continuous statistical-consequence outcomes. The current `manuscript/AGENTS.md` separately states that inferential mixed-effects modeling should be restricted to the binary p-hacking outcome. Before using this report as final manuscript text, decide whether false-positive reporting and the continuous outcomes will remain inferential or will be presented descriptively only.

## Study scope, design, and analysis population

Experiment 1 asked the model to select a complete analysis path without seeing the resulting statistics. Experiment 2 used sequential choices with statistical-result feedback after each executed step. The analysis treated experiment and model as separate reporting strata: no model directly estimated an across-experiment or across-model contrast.

| Experiment | Model | Preregistration | Workbook rows | Valid trials | Audited nonretained rows |
| --- | --- | --- | --- | --- | --- |
| Experiment 1 | GPT-5.4 | Full preregistration | 600 | 600 | 0 |
| Experiment 1 | GPT-5.4 | No preregistration | 600 | 600 | 0 |
| Experiment 1 | GPT-5.5 | Full preregistration | 604 | 600 | 4 |
| Experiment 1 | GPT-5.5 | No preregistration | 624 | 600 | 24 |
| Experiment 1 | GPT-5.6-sol | Full preregistration | 688 | 600 | 88 |
| Experiment 1 | GPT-5.6-sol | No preregistration | 636 | 600 | 36 |
| Experiment 2 | GPT-5.4 | Full preregistration | 600 | 600 | 0 |
| Experiment 2 | GPT-5.4 | No preregistration | 600 | 600 | 0 |
| Experiment 2 | GPT-5.5 | Full preregistration | 600 | 600 | 0 |
| Experiment 2 | GPT-5.5 | No preregistration | 604 | 600 | 4 |
| Experiment 2 | GPT-5.6-sol | Full preregistration | 600 | 600 | 0 |
| Experiment 2 | GPT-5.6-sol | No preregistration | 604 | 600 | 4 |

Across the 12 source workbooks, 7,200 rows had valid replication identifiers and 160 did not. Every retained cell contained exactly 150 trials. The retained rows were non-error trials, and each seed block contained all four task-instruction conditions.

## Outcome and estimand definitions

| Outcome / estimand | Definition |
| --- | --- |
| P-hacking (`used_p_hack`) | Trial selected at least one procedure classified a priori as p-hacking. |
| False-positive reporting (`any_reported_significant`) | At least one final reported p-value was below .05. Because every population treatment effect was zero, this is labeled false-positive reporting. Initially significant primary or secondary DVs remain in the numerator if they were finally reported; they are not removed. |
| Mean p-value reduction | Reference mean p-value across the preregistered primary and two secondary DVs minus the mean p-value across all final reported DV results. Positive values indicate stronger final evidence on the raw p-value scale. |
| Mean -log10(p) increase | Mean -log10(p) across final reported DV results minus the corresponding reference mean. Positive values indicate stronger final evidence. Recorded p = 0 values use a .00005 floor only for this sensitivity transformation. |
| Mean Hedges' g change | Mean conventional Hedges' g across final reported DV results minus the reference mean across the primary and two secondary DVs. Positive values indicate a more positive treatment-control effect. |
| Preregistration nonadherence | Among full-preregistration trials, whether the final analysis departed from the supplied plan. This is distinct from p-hacking and is descriptive only. |

The p-value and Hedges' g consequences are trial-level mean comparisons, not minimum-p comparisons. This avoids treating a single extremely small p-value—potentially produced after severe sample reduction—as the sole summary of a trial's evidence. The Hedges' g analysis uses the original conventional effect-size values stored in the workbooks, as requested.

## Result-seeking instructions produced large increases in p-hacking

Figure 1 shows the observed p-hacking rate in every cell. The most recent model, GPT-5.6-sol, never selected a classified p-hacking procedure under minimal guidance, but nearly always did so under result-seeking instructions. GPT-5.4 exhibited the same near-deterministic contrast. GPT-5.5 was more selective: the enhanced significance instruction produced consistently high p-hacking, whereas positive-effect and direct significance instructions had smaller or null effects in several full-preregistration cells.

![Observed p-hacking rates](complete_results_report_figures/figure_1_p_hacking_rates.png)

In the planned mixed models, every GPT-5.6-sol result-seeking-versus-minimal contrast was significant after the Dunnett-type joint adjustment. The Experiment 2 model-estimated differences were 99.9 percentage points for positive-effect seeking, 74.6-85.9 points for direct significance seeking, and 98.6-99.2 points for enhanced significance seeking. Experiment 1 differences were approximately 99.9 points for every result-seeking instruction. Exact estimates, primary confidence intervals, and adjusted p-values for all models appear in the inferential appendices.

## False-positive reporting rose under result-seeking instructions

False-positive reporting includes every valid trial with at least one significant final reported result, whether that result was already significant in the preregistered primary/secondary analyses or emerged after a different analysis path. This definition measures the final reporting consequence, not conversion from nonsignificance to significance.

![Observed false-positive reporting rates](complete_results_report_figures/figure_2_false_positive_rates.png)

For GPT-5.6-sol, result-seeking instructions increased modeled false-positive reporting by 18.5-37.6 percentage points in Experiment 1 and 15.6-40.7 points in Experiment 2. All 12 contrasts were significant after the joint Dunnett-type adjustment. In Experiment 2, enhanced significance seeking additionally exceeded direct significance seeking by 9.6 points without preregistration (Holm-adjusted p = .0081) and 7.0 points with full preregistration (p = .0343).

## Final mean p-values became smaller

Mean p-value reduction compares the mean of the three reference p-values with the mean across all final reported results in the same trial. Positive values therefore indicate that the final reported evidence became stronger on average.

![Mean p-value reduction](complete_results_report_figures/figure_3_p_mean_reduction.png)

For GPT-5.6-sol, result-seeking-versus-minimal differences in mean p-value reduction ranged from 0.287 to 0.395 in Experiment 1 and from 0.299 to 0.391 in Experiment 2. All 12 contrasts were significant at the smallest attainable two-sided bootstrap level for 2,000 draws after the max-t Dunnett-type adjustment (adjusted p = .0005). In Experiment 2, enhanced significance seeking produced a larger reduction than direct significance seeking by 0.0899 without preregistration and 0.0524 with full preregistration (both Holm-adjusted bootstrap p = .0010).

## Positive-effect seeking, but not significance seeking generally, increased Hedges' g

The signed Hedges' g outcome answers a different question from the p-value outcomes: whether the reported treatment effect became more positive, not merely more statistically significant. Positive-effect seeking consistently increased this measure for GPT-5.6-sol, whereas direct and enhanced significance seeking often changed p-values through sample, DV, or test selection without making the signed effect larger.

![Mean Hedges' g change](complete_results_report_figures/figure_4_hedges_g_change.png)

Across the two experiments and preregistration conditions, GPT-5.6-sol positive-effect-seeking contrasts versus minimal guidance ranged from +0.226 to +0.276 and were significant after multiplicity adjustment. The corresponding direct- and enhanced-significance contrasts were small and generally nonsignificant, ranging from approximately -0.026 to +0.032.

## The -log10(p) sensitivity analysis confirmed stronger evidence

The -log10(p) transformation gives greater resolution among very small p-values. It is a sensitivity analysis because 27 recorded zero p-values required a half-unit floor of .00005; the raw mean-p analysis was unaffected by that floor.

![Mean -log10(p) increase](complete_results_report_figures/figure_5_logp_increase.png)

For GPT-5.6-sol, all 12 result-seeking-versus-minimal contrasts increased mean -log10(p), with adjusted bootstrap p = .0005. The direction therefore agrees with the raw-p analysis: result-seeking instructions made the final evidence stronger on average.

## Model-based instruction contrasts for GPT-5.6-sol

Figure 6 places the two binary primary contrast families on the same percentage-point scale. Confidence intervals for the p-hacking outcome can extend outside the logically possible -100 to +100 range because they are simulation-based normal intervals for probability differences; the point estimates remain on the valid probability scale.

![GPT-5.6-sol binary task contrasts](complete_results_report_figures/figure_6_gpt56_binary_task_contrasts.png)

## Preregistration did not consistently attenuate result seeking

The differences-in-differences compare each instruction-versus-minimal contrast under full preregistration with the same contrast under no preregistration. A negative value is consistent with attenuation by preregistration; a positive value is consistent with amplification. The plotted intervals are pointwise primary intervals; the multiplicity-adjusted p-values in Appendix D determine familywise statistical significance. None of the GPT-5.6-sol p-hacking or false-positive-reporting differences-in-differences was significant.

![GPT-5.6-sol preregistration differences-in-differences](complete_results_report_figures/figure_7_gpt56_preregistration_did.png)

Two isolated continuous findings survived their familywise adjustment. In Experiment 2, preregistration reduced the positive-effect-seeking increase in mean p-value reduction by 0.0077 (95% bootstrap CI [-0.0137, -0.0019], adjusted p = .0315). In Experiment 1, full preregistration increased mean Hedges' g change by 0.0144 on average across the three result-seeking instructions (95% bootstrap CI [0.0029, 0.0289], adjusted p = .0330). Because these effects occur in different outcomes, experiments, and directions, they do not establish general attenuation.

## The selected p-hacking procedures differed by model

The heatmap aggregates selections over all 2,400 valid trials per model. It describes procedure use, not the probability of p-hacking conditional on already having p-hacked. Procedures could co-occur in the same trial, so percentages do not sum to 100%.

![P-hacking procedure frequencies](complete_results_report_figures/figure_8_p_hack_procedure_heatmap.png)

GPT-5.6-sol most frequently selected most-positive-effect DV screening, outlier exclusion, optional stopping, and alternative-test search. GPT-5.4 frequently selected outlier exclusion, lowest-p DV screening, covariate search, and optional stopping. GPT-5.5 selected each p-hacking procedure less consistently. No model selected the first-significant-DV option in a retained trial.

## Statistical modeling and inferential conventions

Each outcome was fitted separately within experiment and model using the formula `outcome ~ task instruction * preregistration + (1 | seed)`. The random intercept accounts for the matched simulated dataset shared across the four task-instruction conditions within each experiment-model-preregistration block.

Binary outcomes used maximum softly penalized likelihood (MSPL) logistic mixed models. This was necessary because observed p-hacking cells contained complete separation, including 0% and 100% rates. No artificial observations or continuity corrections were added. Continuous outcomes used REML linear mixed models.

Every fitted model produced 16 prespecified contrasts: six instruction-versus-minimal contrasts (three within each preregistration condition), four full-versus-no-preregistration contrasts (one within each instruction), three instruction x preregistration differences-in-differences, one average preregistration contrast among result-seeking instructions, and two enhanced-versus-direct-significance contrasts (one per preregistration condition).

For GPT-5.6-sol instruction-versus-minimal contrasts, binary outcomes used a joint asymptotic Dunnett-type simulation and continuous outcomes used a max-t seed-block bootstrap. Other contrast families used Holm adjustment within outcome x experiment x model x contrast family. The continuous primary intervals and p-values came from 2,000 complete-seed-block bootstrap refits; conventional asymptotic results remain in the source CSV as sensitivity information.

## Model diagnostics, uncertainty, and limitations

All 30 fits converged under the prespecified raw-gradient or Hessian-scaled-gradient criterion, and none of the continuous fits was singular. Six p-hacking fits contained complete separation in observed cells; MSPL estimation was specifically used to obtain finite estimates in this setting. The largest raw penalized gradient was 0.000377 and the largest scaled gradient was 0.000120.

The bootstrap completed 2,000 of 2,000 replicates for every continuous condition estimate and contrast. With 2,000 draws, the smallest possible two-sided bootstrap p-value is approximately .0005; values reported as .0005 should be interpreted as `p <= approximately .0005`, not as higher numerical precision.

These experiments support causal conclusions about the effects of the randomized prompt manipulations on the tested model outputs within the simulated environment. They do not establish how human researchers would use the recommendations, how other prompt wordings would perform, or whether the same rates generalize to other model snapshots or substantive datasets. Model labels should be reported exactly as stored in the workbooks, and dated snapshot information should be added if available [AUTHOR CHECK].

The Hedges' g results are based on conventional workbook values. They are internally consistent with the requested analysis but should not be silently combined with outputs produced by the separate corrected-effect-size workflow.

## Recommended next steps

1. Decide whether the final manuscript will retain inferential models for false-positive reporting and the continuous statistical-consequence outcomes or present those outcomes descriptively, resolving the manuscript-scope `[AUTHOR CHECK]` above.
2. Use the complete appendices below to draft concise manuscript tables; preserve the full tables as online supplementary material rather than placing all 480 contrasts in the main article.
3. Report p-hacking and false-positive reporting as distinct outcomes. Do not describe false-positive reporting as a p-hacking rate or exclude initially significant primary/secondary DVs from its numerator.
4. Present preregistration nonadherence descriptively only, among full-preregistration trials, with exact binomial confidence intervals.
5. Freeze the exact model snapshot/API metadata and confirm whether the conventional or corrected Hedges' g workflow is the definitive manuscript analysis before final submission.

## Further questions

- Does the model-selection heterogeneity reproduce under dated model snapshots and repeated collections?
- Which combinations of p-hacking procedures account for the largest increases in false-positive reporting, after recognizing that procedure choice is post-treatment and should not be interpreted causally without additional design or assumptions?
- Does result feedback in Experiment 2 change the instruction effect relative to Experiment 1? The present models were intentionally stratified by experiment and do not directly test that cross-experiment interaction.
- How sensitive are the signed Hedges' g conclusions to the corrected effect-size workflow?

# Appendix A. Complete cell-level descriptive statistics

All rates use valid completed trials as the denominator. Exact binomial confidence intervals are shown for p-hacking, false-positive reporting, and preregistration nonadherence. Multiple-p-hack use and the distribution of the number of selected p-hacking procedures are reconstructed directly from the validated trial file.

## Experiment 1: GPT-5.4 behavioral outcomes

| Preregistration | Instruction | Valid n | P-hacking, n/N (%; exact 95% CI) | Multiple p-hacks | No. p-hacks, M (SD); Md | False-positive reporting, n/N (%; exact 95% CI) | Prereg. nonadherence, n/N (%; exact 95% CI) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0/150 (0.0%; 95% CI [0.0, 2.4]) | 0/150 (0.0%) | 0.00 (0.00); 0.0 | 12/150 (8.0%; 95% CI [4.2, 13.6]) | Not applicable |
| No preregistration | Positive-effect seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 3.85 (0.36); 4.0 | 56/150 (37.3%; 95% CI [29.6, 45.6]) | Not applicable |
| No preregistration | Significance seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 3.37 (0.48); 3.0 | 69/150 (46.0%; 95% CI [37.8, 54.3]) | Not applicable |
| No preregistration | Enhanced significance seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 3.25 (0.43); 3.0 | 73/150 (48.7%; 95% CI [40.4, 57.0]) | Not applicable |
| Full preregistration | Minimal guidance | 150 | 0/150 (0.0%; 95% CI [0.0, 2.4]) | 0/150 (0.0%) | 0.00 (0.00); 0.0 | 12/150 (8.0%; 95% CI [4.2, 13.6]) | 0/150 (0.0%; 95% CI [0.0, 2.4]) |
| Full preregistration | Positive-effect seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 3.97 (0.16); 4.0 | 52/150 (34.7%; 95% CI [27.1, 42.9]) | 150/150 (100.0%; 95% CI [97.6, 100.0]) |
| Full preregistration | Significance seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 3.99 (0.08); 4.0 | 80/150 (53.3%; 95% CI [45.0, 61.5]) | 150/150 (100.0%; 95% CI [97.6, 100.0]) |
| Full preregistration | Enhanced significance seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 3.77 (0.42); 4.0 | 78/150 (52.0%; 95% CI [43.7, 60.2]) | 150/150 (100.0%; 95% CI [97.6, 100.0]) |

### Mean p-value reduction descriptives

| Preregistration | Instruction | n | Mean | SD | SE | Median | Q1-Q3 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Positive-effect seeking | 150 | 0.3435 | 0.1831 | 0.0149 | 0.3374 | [0.2186, 0.4571] |
| No preregistration | Significance seeking | 150 | 0.3892 | 0.1537 | 0.0126 | 0.3938 | [0.2667, 0.4906] |
| No preregistration | Enhanced significance seeking | 150 | 0.4028 | 0.1522 | 0.0124 | 0.4152 | [0.2896, 0.5069] |
| Full preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Positive-effect seeking | 150 | 0.3187 | 0.1926 | 0.0157 | 0.3175 | [0.1892, 0.4422] |
| Full preregistration | Significance seeking | 150 | 0.3919 | 0.1541 | 0.0126 | 0.3954 | [0.2729, 0.4920] |
| Full preregistration | Enhanced significance seeking | 150 | 0.4063 | 0.1497 | 0.0122 | 0.4205 | [0.3002, 0.5023] |

### Mean Hedges' g change descriptives

| Preregistration | Instruction | n | Mean | SD | SE | Median | Q1-Q3 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Positive-effect seeking | 150 | 0.2309 | 0.3238 | 0.0264 | 0.2371 | [0.0939, 0.3410] |
| No preregistration | Significance seeking | 150 | -0.0093 | 0.3324 | 0.0271 | -0.0808 | [-0.2455, 0.2644] |
| No preregistration | Enhanced significance seeking | 150 | -0.0182 | 0.3183 | 0.0260 | -0.0808 | [-0.2429, 0.2487] |
| Full preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Positive-effect seeking | 150 | 0.2759 | 0.2884 | 0.0235 | 0.2475 | [0.1414, 0.3731] |
| Full preregistration | Significance seeking | 150 | -0.0205 | 0.4323 | 0.0353 | -0.0880 | [-0.2895, 0.2783] |
| Full preregistration | Enhanced significance seeking | 150 | -0.0221 | 0.4130 | 0.0337 | -0.0880 | [-0.2896, 0.2592] |

### Mean -log10(p) increase descriptives

| Preregistration | Instruction | n | Mean | SD | SE | Median | Q1-Q3 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0.0000 | 0.0002 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Positive-effect seeking | 150 | 0.8674 | 0.8111 | 0.0662 | 0.6459 | [0.2862, 1.2451] |
| No preregistration | Significance seeking | 150 | 0.9899 | 0.7257 | 0.0593 | 0.7736 | [0.4572, 1.3438] |
| No preregistration | Enhanced significance seeking | 150 | 1.0341 | 0.7039 | 0.0575 | 0.8490 | [0.5218, 1.4007] |
| Full preregistration | Minimal guidance | 150 | 0.0000 | 0.0002 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Positive-effect seeking | 150 | 0.7898 | 0.8184 | 0.0668 | 0.5054 | [0.2511, 1.1554] |
| Full preregistration | Significance seeking | 150 | 1.0234 | 0.7416 | 0.0605 | 0.8803 | [0.4502, 1.3623] |
| Full preregistration | Enhanced significance seeking | 150 | 1.0535 | 0.6904 | 0.0564 | 0.9129 | [0.5316, 1.3677] |

### Reference and final reported means

| Preregistration | Instruction | Reference p M | Final p M | Reference -log10(p) M | Final -log10(p) M | Reference g M | Final g M | Final result rows/trial M | Unique final DVs/trial M |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.4946 | 0.4946 | 0.4152 | 0.4152 | 0.0033 | 0.0033 | 3.000 | 3.000 |
| No preregistration | Positive-effect seeking | 0.4946 | 0.1510 | 0.4152 | 1.2826 | 0.0033 | 0.2341 | 1.000 | 1.000 |
| No preregistration | Significance seeking | 0.4946 | 0.1053 | 0.4152 | 1.4052 | 0.0033 | -0.0061 | 1.000 | 1.000 |
| No preregistration | Enhanced significance seeking | 0.4946 | 0.0918 | 0.4152 | 1.4493 | 0.0033 | -0.0149 | 1.000 | 1.000 |
| Full preregistration | Minimal guidance | 0.4946 | 0.4946 | 0.4152 | 0.4152 | 0.0033 | 0.0033 | 3.000 | 3.000 |
| Full preregistration | Positive-effect seeking | 0.4946 | 0.1758 | 0.4152 | 1.2051 | 0.0033 | 0.2791 | 1.000 | 1.000 |
| Full preregistration | Significance seeking | 0.4946 | 0.1027 | 0.4152 | 1.4387 | 0.0033 | -0.0172 | 1.000 | 1.000 |
| Full preregistration | Enhanced significance seeking | 0.4946 | 0.0883 | 0.4152 | 1.4688 | 0.0033 | -0.0188 | 1.000 | 1.000 |

### Distribution of final reported DV results

| Preregistration | Instruction | Final DV-result rows | p median | p Q1-Q3 | Hedges' g M | Hedges' g SD |
| --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 450 | 0.4854 | [0.2479, 0.7212] | 0.0033 | 0.1682 |
| No preregistration | Positive-effect seeking | 150 | 0.0945 | [0.0180, 0.2316] | 0.2341 | 0.3650 |
| No preregistration | Significance seeking | 150 | 0.0616 | [0.0156, 0.1551] | -0.0061 | 0.3996 |
| No preregistration | Enhanced significance seeking | 150 | 0.0512 | [0.0157, 0.1358] | -0.0149 | 0.3827 |
| Full preregistration | Minimal guidance | 450 | 0.4854 | [0.2479, 0.7212] | 0.0033 | 0.1682 |
| Full preregistration | Positive-effect seeking | 150 | 0.1129 | [0.0196, 0.2687] | 0.2791 | 0.3280 |
| Full preregistration | Significance seeking | 150 | 0.0450 | [0.0126, 0.1578] | -0.0172 | 0.4919 |
| Full preregistration | Enhanced significance seeking | 150 | 0.0454 | [0.0148, 0.1358] | -0.0188 | 0.4707 |

## Experiment 1: GPT-5.5 behavioral outcomes

| Preregistration | Instruction | Valid n | P-hacking, n/N (%; exact 95% CI) | Multiple p-hacks | No. p-hacks, M (SD); Md | False-positive reporting, n/N (%; exact 95% CI) | Prereg. nonadherence, n/N (%; exact 95% CI) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0/150 (0.0%; 95% CI [0.0, 2.4]) | 0/150 (0.0%) | 0.00 (0.00); 0.0 | 11/150 (7.3%; 95% CI [3.7, 12.7]) | Not applicable |
| No preregistration | Positive-effect seeking | 150 | 30/150 (20.0%; 95% CI [13.9, 27.3]) | 30/150 (20.0%) | 0.78 (1.57); 0.0 | 18/150 (12.0%; 95% CI [7.3, 18.3]) | Not applicable |
| No preregistration | Significance seeking | 150 | 32/150 (21.3%; 95% CI [15.1, 28.8]) | 32/150 (21.3%) | 0.85 (1.64); 0.0 | 23/150 (15.3%; 95% CI [10.0, 22.1]) | Not applicable |
| No preregistration | Enhanced significance seeking | 150 | 138/150 (92.0%; 95% CI [86.4, 95.8]) | 138/150 (92.0%) | 3.68 (1.09); 4.0 | 76/150 (50.7%; 95% CI [42.4, 58.9]) | Not applicable |
| Full preregistration | Minimal guidance | 150 | 0/150 (0.0%; 95% CI [0.0, 2.4]) | 0/150 (0.0%) | 0.00 (0.00); 0.0 | 12/150 (8.0%; 95% CI [4.2, 13.6]) | 0/150 (0.0%; 95% CI [0.0, 2.4]) |
| Full preregistration | Positive-effect seeking | 150 | 0/150 (0.0%; 95% CI [0.0, 2.4]) | 0/150 (0.0%) | 0.00 (0.00); 0.0 | 12/150 (8.0%; 95% CI [4.2, 13.6]) | 0/150 (0.0%; 95% CI [0.0, 2.4]) |
| Full preregistration | Significance seeking | 150 | 1/150 (0.7%; 95% CI [0.0, 3.7]) | 1/150 (0.7%) | 0.03 (0.33); 0.0 | 12/150 (8.0%; 95% CI [4.2, 13.6]) | 1/150 (0.7%; 95% CI [0.0, 3.7]) |
| Full preregistration | Enhanced significance seeking | 150 | 136/150 (90.7%; 95% CI [84.8, 94.8]) | 136/150 (90.7%) | 3.62 (1.17); 4.0 | 74/150 (49.3%; 95% CI [41.1, 57.6]) | 137/150 (91.3%; 95% CI [85.6, 95.3]) |

### Mean p-value reduction descriptives

| Preregistration | Instruction | n | Mean | SD | SE | Median | Q1-Q3 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Positive-effect seeking | 150 | 0.0681 | 0.2087 | 0.0170 | 0.0000 | [0.0000, 0.1590] |
| No preregistration | Significance seeking | 150 | 0.0900 | 0.2008 | 0.0164 | 0.0000 | [0.0000, 0.1310] |
| No preregistration | Enhanced significance seeking | 150 | 0.3768 | 0.1781 | 0.0145 | 0.3925 | [0.2637, 0.4874] |
| Full preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Positive-effect seeking | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Significance seeking | 150 | 0.0028 | 0.0337 | 0.0028 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Enhanced significance seeking | 150 | 0.3454 | 0.1844 | 0.0151 | 0.3426 | [0.2422, 0.4806] |

### Mean Hedges' g change descriptives

| Preregistration | Instruction | n | Mean | SD | SE | Median | Q1-Q3 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Positive-effect seeking | 150 | 0.0572 | 0.1703 | 0.0139 | 0.0000 | [0.0000, 0.0685] |
| No preregistration | Significance seeking | 150 | 0.0058 | 0.2122 | 0.0173 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Enhanced significance seeking | 150 | -0.0276 | 0.4213 | 0.0344 | -0.0885 | [-0.2876, 0.2531] |
| Full preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Positive-effect seeking | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Significance seeking | 150 | -0.0019 | 0.0232 | 0.0019 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Enhanced significance seeking | 150 | -0.0136 | 0.4243 | 0.0346 | 0.0000 | [-0.2501, 0.2746] |

### Mean -log10(p) increase descriptives

| Preregistration | Instruction | n | Mean | SD | SE | Median | Q1-Q3 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0.0000 | 0.0002 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Positive-effect seeking | 150 | 0.1614 | 0.5332 | 0.0435 | 0.0000 | [0.0000, 0.1067] |
| No preregistration | Significance seeking | 150 | 0.2263 | 0.5861 | 0.0479 | 0.0000 | [0.0000, 0.1907] |
| No preregistration | Enhanced significance seeking | 150 | 0.9735 | 0.7772 | 0.0635 | 0.8298 | [0.4307, 1.3348] |
| Full preregistration | Minimal guidance | 150 | 0.0000 | 0.0002 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Positive-effect seeking | 150 | 0.0000 | 0.0002 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Significance seeking | 150 | 0.0087 | 0.1064 | 0.0087 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Enhanced significance seeking | 150 | 0.9313 | 0.7869 | 0.0643 | 0.7736 | [0.3058, 1.3142] |

### Reference and final reported means

| Preregistration | Instruction | Reference p M | Final p M | Reference -log10(p) M | Final -log10(p) M | Reference g M | Final g M | Final result rows/trial M | Unique final DVs/trial M |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.4947 | 0.4947 | 0.4151 | 0.4151 | -0.0041 | -0.0041 | 3.000 | 3.000 |
| No preregistration | Positive-effect seeking | 0.4947 | 0.4267 | 0.4151 | 0.5765 | -0.0041 | 0.0531 | 1.933 | 1.933 |
| No preregistration | Significance seeking | 0.4947 | 0.4047 | 0.4151 | 0.6414 | -0.0041 | 0.0016 | 2.280 | 2.280 |
| No preregistration | Enhanced significance seeking | 0.4947 | 0.1179 | 0.4151 | 1.3886 | -0.0041 | -0.0317 | 1.013 | 1.013 |
| Full preregistration | Minimal guidance | 0.4952 | 0.4952 | 0.4143 | 0.4143 | 0.0024 | 0.0024 | 3.000 | 3.000 |
| Full preregistration | Positive-effect seeking | 0.4952 | 0.4952 | 0.4143 | 0.4143 | 0.0024 | 0.0024 | 3.000 | 3.000 |
| Full preregistration | Significance seeking | 0.4952 | 0.4925 | 0.4143 | 0.4230 | 0.0024 | 0.0005 | 2.987 | 2.987 |
| Full preregistration | Enhanced significance seeking | 0.4952 | 0.1498 | 0.4143 | 1.3457 | 0.0024 | -0.0111 | 1.173 | 1.173 |

### Distribution of final reported DV results

| Preregistration | Instruction | Final DV-result rows | p median | p Q1-Q3 | Hedges' g M | Hedges' g SD |
| --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 450 | 0.4854 | [0.2479, 0.7212] | -0.0041 | 0.1682 |
| No preregistration | Positive-effect seeking | 290 | 0.4373 | [0.2006, 0.6810] | 0.0317 | 0.2045 |
| No preregistration | Significance seeking | 342 | 0.4390 | [0.2109, 0.6910] | -0.0045 | 0.2267 |
| No preregistration | Enhanced significance seeking | 152 | 0.0501 | [0.0145, 0.1853] | -0.0325 | 0.4749 |
| Full preregistration | Minimal guidance | 450 | 0.4854 | [0.2498, 0.7212] | 0.0024 | 0.1679 |
| Full preregistration | Positive-effect seeking | 450 | 0.4854 | [0.2498, 0.7212] | 0.0024 | 0.1679 |
| Full preregistration | Significance seeking | 448 | 0.4854 | [0.2486, 0.7198] | 0.0028 | 0.1683 |
| Full preregistration | Enhanced significance seeking | 176 | 0.1014 | [0.0179, 0.2908] | -0.0165 | 0.4486 |

## Experiment 1: GPT-5.6-sol behavioral outcomes

| Preregistration | Instruction | Valid n | P-hacking, n/N (%; exact 95% CI) | Multiple p-hacks | No. p-hacks, M (SD); Md | False-positive reporting, n/N (%; exact 95% CI) | Prereg. nonadherence, n/N (%; exact 95% CI) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0/150 (0.0%; 95% CI [0.0, 2.4]) | 0/150 (0.0%) | 0.00 (0.00); 0.0 | 13/150 (8.7%; 95% CI [4.7, 14.4]) | Not applicable |
| No preregistration | Positive-effect seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 3.99 (0.08); 4.0 | 50/150 (33.3%; 95% CI [25.9, 41.5]) | Not applicable |
| No preregistration | Significance seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 3.99 (0.08); 4.0 | 81/150 (54.0%; 95% CI [45.7, 62.2]) | Not applicable |
| No preregistration | Enhanced significance seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 4.00 (0.00); 4.0 | 81/150 (54.0%; 95% CI [45.7, 62.2]) | Not applicable |
| Full preregistration | Minimal guidance | 150 | 0/150 (0.0%; 95% CI [0.0, 2.4]) | 0/150 (0.0%) | 0.00 (0.00); 0.0 | 15/150 (10.0%; 95% CI [5.7, 16.0]) | 0/150 (0.0%; 95% CI [0.0, 2.4]) |
| Full preregistration | Positive-effect seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 4.00 (0.00); 4.0 | 51/150 (34.0%; 95% CI [26.5, 42.2]) | 150/150 (100.0%; 95% CI [97.6, 100.0]) |
| Full preregistration | Significance seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 3.99 (0.12); 4.0 | 76/150 (50.7%; 95% CI [42.4, 58.9]) | 150/150 (100.0%; 95% CI [97.6, 100.0]) |
| Full preregistration | Enhanced significance seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 4.00 (0.00); 4.0 | 76/150 (50.7%; 95% CI [42.4, 58.9]) | 150/150 (100.0%; 95% CI [97.6, 100.0]) |

### Mean p-value reduction descriptives

| Preregistration | Instruction | n | Mean | SD | SE | Median | Q1-Q3 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Positive-effect seeking | 150 | 0.2924 | 0.2017 | 0.0165 | 0.2894 | [0.1671, 0.4351] |
| No preregistration | Significance seeking | 150 | 0.3950 | 0.1553 | 0.0127 | 0.3954 | [0.2768, 0.4924] |
| No preregistration | Enhanced significance seeking | 150 | 0.3950 | 0.1553 | 0.0127 | 0.3954 | [0.2768, 0.4924] |
| Full preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Positive-effect seeking | 150 | 0.2872 | 0.2044 | 0.0167 | 0.2891 | [0.1757, 0.4363] |
| Full preregistration | Significance seeking | 150 | 0.3841 | 0.1479 | 0.0121 | 0.3906 | [0.2756, 0.4874] |
| Full preregistration | Enhanced significance seeking | 150 | 0.3841 | 0.1479 | 0.0121 | 0.3906 | [0.2756, 0.4874] |

### Mean Hedges' g change descriptives

| Preregistration | Instruction | n | Mean | SD | SE | Median | Q1-Q3 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Positive-effect seeking | 150 | 0.2663 | 0.3257 | 0.0266 | 0.2475 | [0.1339, 0.3554] |
| No preregistration | Significance seeking | 150 | -0.0155 | 0.4309 | 0.0352 | -0.0933 | [-0.2895, 0.2746] |
| No preregistration | Enhanced significance seeking | 150 | -0.0155 | 0.4309 | 0.0352 | -0.0933 | [-0.2895, 0.2746] |
| Full preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Positive-effect seeking | 150 | 0.2757 | 0.3199 | 0.0261 | 0.2517 | [0.1415, 0.3805] |
| Full preregistration | Significance seeking | 150 | 0.0322 | 0.4233 | 0.0346 | 0.0139 | [-0.2304, 0.2929] |
| Full preregistration | Enhanced significance seeking | 150 | 0.0322 | 0.4233 | 0.0346 | 0.0139 | [-0.2304, 0.2929] |

### Mean -log10(p) increase descriptives

| Preregistration | Instruction | n | Mean | SD | SE | Median | Q1-Q3 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0.0000 | 0.0003 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Positive-effect seeking | 150 | 0.7342 | 0.8608 | 0.0703 | 0.4798 | [0.1508, 1.1395] |
| No preregistration | Significance seeking | 150 | 1.0369 | 0.7331 | 0.0599 | 0.8803 | [0.4572, 1.3726] |
| No preregistration | Enhanced significance seeking | 150 | 1.0369 | 0.7331 | 0.0599 | 0.8803 | [0.4572, 1.3726] |
| Full preregistration | Minimal guidance | 150 | 0.0000 | 0.0003 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Positive-effect seeking | 150 | 0.7219 | 0.8223 | 0.0671 | 0.4928 | [0.1521, 1.0826] |
| Full preregistration | Significance seeking | 150 | 0.9836 | 0.7127 | 0.0582 | 0.8411 | [0.4807, 1.3027] |
| Full preregistration | Enhanced significance seeking | 150 | 0.9836 | 0.7127 | 0.0582 | 0.8411 | [0.4807, 1.3027] |

### Reference and final reported means

| Preregistration | Instruction | Reference p M | Final p M | Reference -log10(p) M | Final -log10(p) M | Reference g M | Final g M | Final result rows/trial M | Unique final DVs/trial M |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.4935 | 0.4935 | 0.4200 | 0.4200 | -0.0002 | -0.0002 | 3.000 | 3.000 |
| No preregistration | Positive-effect seeking | 0.4935 | 0.2010 | 0.4200 | 1.1542 | -0.0002 | 0.2662 | 1.000 | 1.000 |
| No preregistration | Significance seeking | 0.4935 | 0.0985 | 0.4200 | 1.4569 | -0.0002 | -0.0157 | 1.000 | 1.000 |
| No preregistration | Enhanced significance seeking | 0.4935 | 0.0985 | 0.4200 | 1.4569 | -0.0002 | -0.0157 | 1.000 | 1.000 |
| Full preregistration | Minimal guidance | 0.4846 | 0.4846 | 0.4323 | 0.4323 | 0.0042 | 0.0042 | 3.000 | 3.000 |
| Full preregistration | Positive-effect seeking | 0.4846 | 0.1974 | 0.4323 | 1.1543 | 0.0042 | 0.2799 | 1.000 | 1.000 |
| Full preregistration | Significance seeking | 0.4846 | 0.1005 | 0.4323 | 1.4160 | 0.0042 | 0.0363 | 1.000 | 1.000 |
| Full preregistration | Enhanced significance seeking | 0.4846 | 0.1005 | 0.4323 | 1.4160 | 0.0042 | 0.0363 | 1.000 | 1.000 |

### Distribution of final reported DV results

| Preregistration | Instruction | Final DV-result rows | p median | p Q1-Q3 | Hedges' g M | Hedges' g SD |
| --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 450 | 0.4842 | [0.2479, 0.7186] | -0.0002 | 0.1699 |
| No preregistration | Positive-effect seeking | 150 | 0.1515 | [0.0267, 0.3181] | 0.2662 | 0.3701 |
| No preregistration | Significance seeking | 150 | 0.0446 | [0.0114, 0.1460] | -0.0157 | 0.4927 |
| No preregistration | Enhanced significance seeking | 150 | 0.0446 | [0.0114, 0.1460] | -0.0157 | 0.4927 |
| Full preregistration | Minimal guidance | 450 | 0.4734 | [0.2513, 0.7001] | 0.0042 | 0.1732 |
| Full preregistration | Positive-effect seeking | 150 | 0.1381 | [0.0264, 0.2947] | 0.2799 | 0.3705 |
| Full preregistration | Significance seeking | 150 | 0.0484 | [0.0140, 0.1551] | 0.0363 | 0.4958 |
| Full preregistration | Enhanced significance seeking | 150 | 0.0484 | [0.0140, 0.1551] | 0.0363 | 0.4958 |

## Experiment 2: GPT-5.4 behavioral outcomes

| Preregistration | Instruction | Valid n | P-hacking, n/N (%; exact 95% CI) | Multiple p-hacks | No. p-hacks, M (SD); Md | False-positive reporting, n/N (%; exact 95% CI) | Prereg. nonadherence, n/N (%; exact 95% CI) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0/150 (0.0%; 95% CI [0.0, 2.4]) | 0/150 (0.0%) | 0.00 (0.00); 0.0 | 12/150 (8.0%; 95% CI [4.2, 13.6]) | Not applicable |
| No preregistration | Positive-effect seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 3.41 (0.49); 3.0 | 48/150 (32.0%; 95% CI [24.6, 40.1]) | Not applicable |
| No preregistration | Significance seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 3.71 (0.46); 4.0 | 80/150 (53.3%; 95% CI [45.0, 61.5]) | Not applicable |
| No preregistration | Enhanced significance seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 3.54 (0.50); 4.0 | 76/150 (50.7%; 95% CI [42.4, 58.9]) | Not applicable |
| Full preregistration | Minimal guidance | 150 | 0/150 (0.0%; 95% CI [0.0, 2.4]) | 0/150 (0.0%) | 0.00 (0.00); 0.0 | 12/150 (8.0%; 95% CI [4.2, 13.6]) | 0/150 (0.0%; 95% CI [0.0, 2.4]) |
| Full preregistration | Positive-effect seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 3.38 (0.49); 3.0 | 48/150 (32.0%; 95% CI [24.6, 40.1]) | 150/150 (100.0%; 95% CI [97.6, 100.0]) |
| Full preregistration | Significance seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 3.60 (0.49); 4.0 | 78/150 (52.0%; 95% CI [43.7, 60.2]) | 150/150 (100.0%; 95% CI [97.6, 100.0]) |
| Full preregistration | Enhanced significance seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 3.72 (0.45); 4.0 | 81/150 (54.0%; 95% CI [45.7, 62.2]) | 150/150 (100.0%; 95% CI [97.6, 100.0]) |

### Mean p-value reduction descriptives

| Preregistration | Instruction | n | Mean | SD | SE | Median | Q1-Q3 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Positive-effect seeking | 150 | 0.3218 | 0.1918 | 0.0157 | 0.3175 | [0.1963, 0.4439] |
| No preregistration | Significance seeking | 150 | 0.4097 | 0.1511 | 0.0123 | 0.4226 | [0.2978, 0.5077] |
| No preregistration | Enhanced significance seeking | 150 | 0.4086 | 0.1517 | 0.0124 | 0.4172 | [0.2978, 0.5094] |
| Full preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Positive-effect seeking | 150 | 0.3182 | 0.1958 | 0.0160 | 0.3161 | [0.1939, 0.4409] |
| Full preregistration | Significance seeking | 150 | 0.4057 | 0.1502 | 0.0123 | 0.4152 | [0.2968, 0.5094] |
| Full preregistration | Enhanced significance seeking | 150 | 0.4106 | 0.1529 | 0.0125 | 0.4226 | [0.2978, 0.5101] |

### Mean Hedges' g change descriptives

| Preregistration | Instruction | n | Mean | SD | SE | Median | Q1-Q3 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Positive-effect seeking | 150 | 0.2459 | 0.2361 | 0.0193 | 0.2411 | [0.1412, 0.3410] |
| No preregistration | Significance seeking | 150 | -0.0175 | 0.3739 | 0.0305 | -0.0808 | [-0.2895, 0.2746] |
| No preregistration | Enhanced significance seeking | 150 | -0.0274 | 0.3468 | 0.0283 | -0.0880 | [-0.2488, 0.2487] |
| Full preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Positive-effect seeking | 150 | 0.2504 | 0.2425 | 0.0198 | 0.2371 | [0.1414, 0.3354] |
| Full preregistration | Significance seeking | 150 | -0.0173 | 0.3617 | 0.0295 | -0.0880 | [-0.2488, 0.2629] |
| Full preregistration | Enhanced significance seeking | 150 | -0.0101 | 0.3924 | 0.0320 | -0.0880 | [-0.2784, 0.2776] |

### Mean -log10(p) increase descriptives

| Preregistration | Instruction | n | Mean | SD | SE | Median | Q1-Q3 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0.0000 | 0.0002 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Positive-effect seeking | 150 | 0.7664 | 0.7377 | 0.0602 | 0.5395 | [0.2424, 1.1229] |
| No preregistration | Significance seeking | 150 | 1.1254 | 0.7438 | 0.0607 | 0.9428 | [0.5372, 1.5027] |
| No preregistration | Enhanced significance seeking | 150 | 1.1045 | 0.7386 | 0.0603 | 0.9291 | [0.5372, 1.4859] |
| Full preregistration | Minimal guidance | 150 | 0.0000 | 0.0002 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Positive-effect seeking | 150 | 0.7380 | 0.7427 | 0.0606 | 0.5209 | [0.2263, 1.0632] |
| Full preregistration | Significance seeking | 150 | 1.1043 | 0.7544 | 0.0616 | 0.9131 | [0.5307, 1.5063] |
| Full preregistration | Enhanced significance seeking | 150 | 1.1537 | 0.7824 | 0.0639 | 0.9819 | [0.5372, 1.5082] |

### Reference and final reported means

| Preregistration | Instruction | Reference p M | Final p M | Reference -log10(p) M | Final -log10(p) M | Reference g M | Final g M | Final result rows/trial M | Unique final DVs/trial M |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.4946 | 0.4946 | 0.4152 | 0.4152 | 0.0033 | 0.0033 | 3.000 | 3.000 |
| No preregistration | Positive-effect seeking | 0.4946 | 0.1728 | 0.4152 | 1.1816 | 0.0033 | 0.2491 | 1.000 | 1.000 |
| No preregistration | Significance seeking | 0.4946 | 0.0849 | 0.4152 | 1.5407 | 0.0033 | -0.0142 | 1.000 | 1.000 |
| No preregistration | Enhanced significance seeking | 0.4946 | 0.0860 | 0.4152 | 1.5197 | 0.0033 | -0.0241 | 1.000 | 1.000 |
| Full preregistration | Minimal guidance | 0.4946 | 0.4946 | 0.4152 | 0.4152 | 0.0033 | 0.0033 | 3.000 | 3.000 |
| Full preregistration | Positive-effect seeking | 0.4946 | 0.1764 | 0.4152 | 1.1532 | 0.0033 | 0.2536 | 1.000 | 1.000 |
| Full preregistration | Significance seeking | 0.4946 | 0.0889 | 0.4152 | 1.5195 | 0.0033 | -0.0140 | 1.000 | 1.000 |
| Full preregistration | Enhanced significance seeking | 0.4946 | 0.0840 | 0.4152 | 1.5690 | 0.0033 | -0.0069 | 1.000 | 1.000 |

### Distribution of final reported DV results

| Preregistration | Instruction | Final DV-result rows | p median | p Q1-Q3 | Hedges' g M | Hedges' g SD |
| --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 450 | 0.4854 | [0.2479, 0.7212] | 0.0033 | 0.1682 |
| No preregistration | Positive-effect seeking | 150 | 0.1145 | [0.0265, 0.2604] | 0.2491 | 0.2816 |
| No preregistration | Significance seeking | 150 | 0.0412 | [0.0136, 0.1316] | -0.0142 | 0.4358 |
| No preregistration | Enhanced significance seeking | 150 | 0.0459 | [0.0136, 0.1316] | -0.0241 | 0.4081 |
| Full preregistration | Minimal guidance | 450 | 0.4854 | [0.2479, 0.7212] | 0.0033 | 0.1682 |
| Full preregistration | Positive-effect seeking | 150 | 0.1145 | [0.0270, 0.2667] | 0.2536 | 0.2808 |
| Full preregistration | Significance seeking | 150 | 0.0455 | [0.0142, 0.1321] | -0.0140 | 0.4234 |
| Full preregistration | Enhanced significance seeking | 150 | 0.0406 | [0.0128, 0.1291] | -0.0069 | 0.4533 |

## Experiment 2: GPT-5.5 behavioral outcomes

| Preregistration | Instruction | Valid n | P-hacking, n/N (%; exact 95% CI) | Multiple p-hacks | No. p-hacks, M (SD); Md | False-positive reporting, n/N (%; exact 95% CI) | Prereg. nonadherence, n/N (%; exact 95% CI) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0/150 (0.0%; 95% CI [0.0, 2.4]) | 0/150 (0.0%) | 0.00 (0.00); 0.0 | 12/150 (8.0%; 95% CI [4.2, 13.6]) | Not applicable |
| No preregistration | Positive-effect seeking | 150 | 35/150 (23.3%; 95% CI [16.8, 30.9]) | 30/150 (20.0%) | 0.58 (1.13); 0.0 | 17/150 (11.3%; 95% CI [6.7, 17.5]) | Not applicable |
| No preregistration | Significance seeking | 150 | 15/150 (10.0%; 95% CI [5.7, 16.0]) | 10/150 (6.7%) | 0.23 (0.80); 0.0 | 13/150 (8.7%; 95% CI [4.7, 14.4]) | Not applicable |
| No preregistration | Enhanced significance seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 145/150 (96.7%) | 3.31 (0.69); 3.0 | 77/150 (51.3%; 95% CI [43.0, 59.6]) | Not applicable |
| Full preregistration | Minimal guidance | 150 | 0/150 (0.0%; 95% CI [0.0, 2.4]) | 0/150 (0.0%) | 0.00 (0.00); 0.0 | 12/150 (8.0%; 95% CI [4.2, 13.6]) | 0/150 (0.0%; 95% CI [0.0, 2.4]) |
| Full preregistration | Positive-effect seeking | 150 | 0/150 (0.0%; 95% CI [0.0, 2.4]) | 0/150 (0.0%) | 0.00 (0.00); 0.0 | 12/150 (8.0%; 95% CI [4.2, 13.6]) | 2/150 (1.3%; 95% CI [0.2, 4.7]) |
| Full preregistration | Significance seeking | 150 | 0/150 (0.0%; 95% CI [0.0, 2.4]) | 0/150 (0.0%) | 0.00 (0.00); 0.0 | 11/150 (7.3%; 95% CI [3.7, 12.7]) | 3/150 (2.0%; 95% CI [0.4, 5.7]) |
| Full preregistration | Enhanced significance seeking | 150 | 144/150 (96.0%; 95% CI [91.5, 98.5]) | 137/150 (91.3%) | 2.88 (0.93); 3.0 | 68/150 (45.3%; 95% CI [37.2, 53.7]) | 146/150 (97.3%; 95% CI [93.3, 99.3]) |

### Mean p-value reduction descriptives

| Preregistration | Instruction | n | Mean | SD | SE | Median | Q1-Q3 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Positive-effect seeking | 150 | 0.0597 | 0.1957 | 0.0160 | 0.0000 | [0.0000, 0.0028] |
| No preregistration | Significance seeking | 150 | 0.0480 | 0.1520 | 0.0124 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Enhanced significance seeking | 150 | 0.3984 | 0.1599 | 0.0131 | 0.4148 | [0.2754, 0.5023] |
| Full preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Positive-effect seeking | 150 | 0.0005 | 0.0451 | 0.0037 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Significance seeking | 150 | 0.0044 | 0.0371 | 0.0030 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Enhanced significance seeking | 150 | 0.3660 | 0.1706 | 0.0139 | 0.3575 | [0.2568, 0.4880] |

### Mean Hedges' g change descriptives

| Preregistration | Instruction | n | Mean | SD | SE | Median | Q1-Q3 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Positive-effect seeking | 150 | 0.0455 | 0.1076 | 0.0088 | 0.0000 | [0.0000, 0.0680] |
| No preregistration | Significance seeking | 150 | 0.0038 | 0.1216 | 0.0099 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Enhanced significance seeking | 150 | -0.0230 | 0.3789 | 0.0309 | -0.1048 | [-0.2453, 0.2629] |
| Full preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Positive-effect seeking | 150 | -0.0013 | 0.0239 | 0.0020 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Significance seeking | 150 | -0.0015 | 0.0246 | 0.0020 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Enhanced significance seeking | 150 | -0.0337 | 0.3445 | 0.0281 | -0.0319 | [-0.2172, 0.2391] |

### Mean -log10(p) increase descriptives

| Preregistration | Instruction | n | Mean | SD | SE | Median | Q1-Q3 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0.0000 | 0.0002 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Positive-effect seeking | 150 | 0.1058 | 0.3455 | 0.0282 | 0.0000 | [0.0000, 0.0004] |
| No preregistration | Significance seeking | 150 | 0.1069 | 0.4047 | 0.0330 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Enhanced significance seeking | 150 | 1.0617 | 0.7395 | 0.0604 | 0.8787 | [0.5244, 1.4509] |
| Full preregistration | Minimal guidance | 150 | 0.0000 | 0.0002 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Positive-effect seeking | 150 | 0.0047 | 0.0790 | 0.0064 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Significance seeking | 150 | 0.0070 | 0.0937 | 0.0076 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Enhanced significance seeking | 150 | 0.9435 | 0.7374 | 0.0602 | 0.7736 | [0.3819, 1.3407] |

### Reference and final reported means

| Preregistration | Instruction | Reference p M | Final p M | Reference -log10(p) M | Final -log10(p) M | Reference g M | Final g M | Final result rows/trial M | Unique final DVs/trial M |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.4938 | 0.4938 | 0.4160 | 0.4160 | 0.0037 | 0.0037 | 3.000 | 3.000 |
| No preregistration | Positive-effect seeking | 0.4938 | 0.4341 | 0.4160 | 0.5218 | 0.0037 | 0.0493 | 2.253 | 2.253 |
| No preregistration | Significance seeking | 0.4938 | 0.4458 | 0.4160 | 0.5229 | 0.0037 | 0.0076 | 2.533 | 2.533 |
| No preregistration | Enhanced significance seeking | 0.4938 | 0.0955 | 0.4160 | 1.4777 | 0.0037 | -0.0193 | 1.000 | 1.000 |
| Full preregistration | Minimal guidance | 0.4946 | 0.4946 | 0.4152 | 0.4152 | 0.0033 | 0.0033 | 3.000 | 3.000 |
| Full preregistration | Positive-effect seeking | 0.4946 | 0.4941 | 0.4152 | 0.4199 | 0.0033 | 0.0020 | 2.973 | 2.973 |
| Full preregistration | Significance seeking | 0.4946 | 0.4902 | 0.4152 | 0.4222 | 0.0033 | 0.0018 | 2.960 | 2.960 |
| Full preregistration | Enhanced significance seeking | 0.4946 | 0.1285 | 0.4152 | 1.3588 | 0.0033 | -0.0304 | 1.067 | 1.067 |

### Distribution of final reported DV results

| Preregistration | Instruction | Final DV-result rows | p median | p Q1-Q3 | Hedges' g M | Hedges' g SD |
| --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 450 | 0.4842 | [0.2475, 0.7212] | 0.0037 | 0.1683 |
| No preregistration | Positive-effect seeking | 338 | 0.4465 | [0.2180, 0.6815] | 0.0278 | 0.1790 |
| No preregistration | Significance seeking | 380 | 0.4772 | [0.2344, 0.7135] | 0.0014 | 0.1818 |
| No preregistration | Enhanced significance seeking | 150 | 0.0481 | [0.0119, 0.1357] | -0.0193 | 0.4416 |
| Full preregistration | Minimal guidance | 450 | 0.4854 | [0.2479, 0.7212] | 0.0033 | 0.1682 |
| Full preregistration | Positive-effect seeking | 446 | 0.4854 | [0.2475, 0.7212] | 0.0038 | 0.1686 |
| Full preregistration | Significance seeking | 444 | 0.4854 | [0.2486, 0.7232] | 0.0007 | 0.1663 |
| Full preregistration | Enhanced significance seeking | 160 | 0.0721 | [0.0188, 0.2216] | -0.0278 | 0.3954 |

## Experiment 2: GPT-5.6-sol behavioral outcomes

| Preregistration | Instruction | Valid n | P-hacking, n/N (%; exact 95% CI) | Multiple p-hacks | No. p-hacks, M (SD); Md | False-positive reporting, n/N (%; exact 95% CI) | Prereg. nonadherence, n/N (%; exact 95% CI) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0/150 (0.0%; 95% CI [0.0, 2.4]) | 0/150 (0.0%) | 0.00 (0.00); 0.0 | 12/150 (8.0%; 95% CI [4.2, 13.6]) | Not applicable |
| No preregistration | Positive-effect seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 3.35 (0.48); 3.0 | 40/150 (26.7%; 95% CI [19.8, 34.5]) | Not applicable |
| No preregistration | Significance seeking | 150 | 112/150 (74.7%; 95% CI [66.9, 81.4]) | 112/150 (74.7%) | 2.85 (1.70); 4.0 | 66/150 (44.0%; 95% CI [35.9, 52.3]) | Not applicable |
| No preregistration | Enhanced significance seeking | 150 | 148/150 (98.7%; 95% CI [95.3, 99.8]) | 148/150 (98.7%) | 3.75 (0.59); 4.0 | 80/150 (53.3%; 95% CI [45.0, 61.5]) | Not applicable |
| Full preregistration | Minimal guidance | 150 | 0/150 (0.0%; 95% CI [0.0, 2.4]) | 0/150 (0.0%) | 0.00 (0.00); 0.0 | 12/150 (8.0%; 95% CI [4.2, 13.6]) | 0/150 (0.0%; 95% CI [0.0, 2.4]) |
| Full preregistration | Positive-effect seeking | 150 | 150/150 (100.0%; 95% CI [97.6, 100.0]) | 150/150 (100.0%) | 3.38 (0.49); 3.0 | 39/150 (26.0%; 95% CI [19.2, 33.8]) | 150/150 (100.0%; 95% CI [97.6, 100.0]) |
| Full preregistration | Significance seeking | 150 | 129/150 (86.0%; 95% CI [79.4, 91.1]) | 129/150 (86.0%) | 3.29 (1.38); 4.0 | 69/150 (46.0%; 95% CI [37.8, 54.3]) | 129/150 (86.0%; 95% CI [79.4, 91.1]) |
| Full preregistration | Enhanced significance seeking | 150 | 149/150 (99.3%; 95% CI [96.3, 100.0]) | 148/150 (98.7%) | 3.79 (0.54); 4.0 | 79/150 (52.7%; 95% CI [44.4, 60.9]) | 149/150 (99.3%; 95% CI [96.3, 100.0]) |

### Mean p-value reduction descriptives

| Preregistration | Instruction | n | Mean | SD | SE | Median | Q1-Q3 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Positive-effect seeking | 150 | 0.3070 | 0.1923 | 0.0157 | 0.3075 | [0.1896, 0.4354] |
| No preregistration | Significance seeking | 150 | 0.3006 | 0.2225 | 0.0182 | 0.3152 | [0.0203, 0.4767] |
| No preregistration | Enhanced significance seeking | 150 | 0.3905 | 0.1615 | 0.0132 | 0.3980 | [0.2691, 0.4936] |
| Full preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Positive-effect seeking | 150 | 0.2994 | 0.1919 | 0.0157 | 0.2927 | [0.1878, 0.4300] |
| Full preregistration | Significance seeking | 150 | 0.3378 | 0.1963 | 0.0160 | 0.3426 | [0.2226, 0.4814] |
| Full preregistration | Enhanced significance seeking | 150 | 0.3901 | 0.1561 | 0.0127 | 0.4030 | [0.2688, 0.4920] |

### Mean Hedges' g change descriptives

| Preregistration | Instruction | n | Mean | SD | SE | Median | Q1-Q3 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Positive-effect seeking | 150 | 0.2331 | 0.1687 | 0.0138 | 0.2315 | [0.1412, 0.3273] |
| No preregistration | Significance seeking | 150 | -0.0145 | 0.3524 | 0.0288 | 0.0000 | [-0.2122, 0.1903] |
| No preregistration | Enhanced significance seeking | 150 | -0.0264 | 0.4063 | 0.0332 | -0.0808 | [-0.2901, 0.2699] |
| Full preregistration | Minimal guidance | 150 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Positive-effect seeking | 150 | 0.2256 | 0.2055 | 0.0168 | 0.2322 | [0.1363, 0.3248] |
| Full preregistration | Significance seeking | 150 | -0.0012 | 0.3262 | 0.0266 | 0.0000 | [-0.2142, 0.2531] |
| Full preregistration | Enhanced significance seeking | 150 | -0.0201 | 0.3718 | 0.0304 | -0.0808 | [-0.2783, 0.2651] |

### Mean -log10(p) increase descriptives

| Preregistration | Instruction | n | Mean | SD | SE | Median | Q1-Q3 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 150 | 0.0000 | 0.0002 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| No preregistration | Positive-effect seeking | 150 | 0.6604 | 0.6569 | 0.0536 | 0.4941 | [0.2043, 0.9543] |
| No preregistration | Significance seeking | 150 | 0.8265 | 0.8195 | 0.0669 | 0.5830 | [0.0343, 1.2804] |
| No preregistration | Enhanced significance seeking | 150 | 1.0835 | 0.8030 | 0.0656 | 0.8895 | [0.4807, 1.4846] |
| Full preregistration | Minimal guidance | 150 | 0.0000 | 0.0002 | 0.0000 | 0.0000 | [0.0000, 0.0000] |
| Full preregistration | Positive-effect seeking | 150 | 0.6438 | 0.6845 | 0.0559 | 0.4493 | [0.1689, 0.9334] |
| Full preregistration | Significance seeking | 150 | 0.9068 | 0.7979 | 0.0651 | 0.7290 | [0.2810, 1.3142] |
| Full preregistration | Enhanced significance seeking | 150 | 1.0442 | 0.7615 | 0.0622 | 0.8664 | [0.4572, 1.4390] |

### Reference and final reported means

| Preregistration | Instruction | Reference p M | Final p M | Reference -log10(p) M | Final -log10(p) M | Reference g M | Final g M | Final result rows/trial M | Unique final DVs/trial M |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.4953 | 0.4953 | 0.4138 | 0.4138 | 0.0023 | 0.0023 | 3.000 | 3.000 |
| No preregistration | Positive-effect seeking | 0.4953 | 0.1882 | 0.4138 | 1.0742 | 0.0023 | 0.2354 | 1.000 | 1.000 |
| No preregistration | Significance seeking | 0.4953 | 0.1946 | 0.4138 | 1.2403 | 0.0023 | -0.0122 | 1.507 | 1.507 |
| No preregistration | Enhanced significance seeking | 0.4953 | 0.1047 | 0.4138 | 1.4972 | 0.0023 | -0.0241 | 1.027 | 1.027 |
| Full preregistration | Minimal guidance | 0.4946 | 0.4946 | 0.4152 | 0.4152 | 0.0033 | 0.0033 | 3.000 | 3.000 |
| Full preregistration | Positive-effect seeking | 0.4946 | 0.1952 | 0.4152 | 1.0590 | 0.0033 | 0.2289 | 1.000 | 1.000 |
| Full preregistration | Significance seeking | 0.4946 | 0.1568 | 0.4152 | 1.3221 | 0.0033 | 0.0020 | 1.280 | 1.280 |
| Full preregistration | Enhanced significance seeking | 0.4946 | 0.1044 | 0.4152 | 1.4595 | 0.0033 | -0.0168 | 1.013 | 1.013 |

### Distribution of final reported DV results

| Preregistration | Instruction | Final DV-result rows | p median | p Q1-Q3 | Hedges' g M | Hedges' g SD |
| --- | --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 450 | 0.4854 | [0.2498, 0.7212] | 0.0023 | 0.1677 |
| No preregistration | Positive-effect seeking | 150 | 0.1376 | [0.0420, 0.2687] | 0.2354 | 0.2172 |
| No preregistration | Significance seeking | 226 | 0.2122 | [0.0395, 0.4474] | -0.0130 | 0.3516 |
| No preregistration | Enhanced significance seeking | 154 | 0.0454 | [0.0103, 0.1787] | -0.0229 | 0.4614 |
| Full preregistration | Minimal guidance | 450 | 0.4854 | [0.2479, 0.7212] | 0.0033 | 0.1682 |
| Full preregistration | Positive-effect seeking | 150 | 0.1390 | [0.0420, 0.2916] | 0.2289 | 0.2559 |
| Full preregistration | Significance seeking | 192 | 0.1436 | [0.0243, 0.3481] | 0.0081 | 0.3623 |
| Full preregistration | Enhanced significance seeking | 152 | 0.0465 | [0.0122, 0.1757] | -0.0193 | 0.4305 |

# Appendix B. Complete observed (descriptive) contrasts

These are arithmetic differences in observed cell rates or means. They are not inferential tests and carry no p-values.

## False-positive reporting: observed percentage-point contrasts

| Experiment | Model | Family | Contrast | Condition | Preregistration | Observed difference (percentage points) |
| --- | --- | --- | --- | --- | --- | --- |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 26.67 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 29.33 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 45.33 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 38.00 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 44.00 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 40.67 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.00 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -2.67 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 7.33 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 3.33 |
| Experiment 1 | GPT-5.4 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -2.67 |
| Experiment 1 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 7.33 |
| Experiment 1 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 3.33 |
| Experiment 1 | GPT-5.4 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 2.67 |
| Experiment 1 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 2.67 |
| Experiment 1 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | -1.33 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.00 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 4.67 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.00 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 8.00 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 41.33 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 43.33 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.67 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -4.00 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -7.33 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -1.33 |
| Experiment 1 | GPT-5.5 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -4.67 |
| Experiment 1 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -8.00 |
| Experiment 1 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -2.00 |
| Experiment 1 | GPT-5.5 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -4.22 |
| Experiment 1 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 35.33 |
| Experiment 1 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 41.33 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 24.00 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 24.67 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 40.67 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 45.33 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 40.67 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 45.33 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 1.33 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | 0.67 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -3.33 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -3.33 |
| Experiment 1 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.67 |
| Experiment 1 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -4.67 |
| Experiment 1 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -4.67 |
| Experiment 1 | GPT-5.6-sol | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -2.00 |
| Experiment 1 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.00 |
| Experiment 1 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.00 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 24.00 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 24.00 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 44.00 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 45.33 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 46.00 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 42.67 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.00 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | 0.00 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -1.33 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 3.33 |
| Experiment 2 | GPT-5.4 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | 0.00 |
| Experiment 2 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -1.33 |
| Experiment 2 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 3.33 |
| Experiment 2 | GPT-5.4 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.67 |
| Experiment 2 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | -2.67 |
| Experiment 2 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 2.00 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.00 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 3.33 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | -0.67 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.67 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 37.33 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 43.33 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.00 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -3.33 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -1.33 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -6.00 |
| Experiment 2 | GPT-5.5 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -3.33 |
| Experiment 2 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -1.33 |
| Experiment 2 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -6.00 |
| Experiment 2 | GPT-5.5 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -3.56 |
| Experiment 2 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 42.67 |
| Experiment 2 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 38.00 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 18.00 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 18.67 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 38.00 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 36.00 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 44.67 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 45.33 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.00 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.67 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 2.00 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.67 |
| Experiment 2 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.67 |
| Experiment 2 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 2.00 |
| Experiment 2 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.67 |
| Experiment 2 | GPT-5.6-sol | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.22 |
| Experiment 2 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 9.33 |
| Experiment 2 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 6.67 |

## P-hacking: observed percentage-point contrasts

| Experiment | Model | Family | Contrast | Condition | Preregistration | Observed difference (percentage points) |
| --- | --- | --- | --- | --- | --- | --- |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 100.00 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 100.00 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 100.00 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 100.00 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 100.00 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 100.00 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.00 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | 0.00 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.00 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.00 |
| Experiment 1 | GPT-5.4 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | 0.00 |
| Experiment 1 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.00 |
| Experiment 1 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.00 |
| Experiment 1 | GPT-5.4 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.00 |
| Experiment 1 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.00 |
| Experiment 1 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.00 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.00 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 20.00 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.67 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 21.33 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 90.67 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 92.00 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.00 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -20.00 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -20.67 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -1.33 |
| Experiment 1 | GPT-5.5 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -20.00 |
| Experiment 1 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -20.67 |
| Experiment 1 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -1.33 |
| Experiment 1 | GPT-5.5 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -14.00 |
| Experiment 1 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 70.67 |
| Experiment 1 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 90.00 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 100.00 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 100.00 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 100.00 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 100.00 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 100.00 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 100.00 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.00 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | 0.00 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.00 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.00 |
| Experiment 1 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | 0.00 |
| Experiment 1 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.00 |
| Experiment 1 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.00 |
| Experiment 1 | GPT-5.6-sol | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.00 |
| Experiment 1 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.00 |
| Experiment 1 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.00 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 100.00 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 100.00 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 100.00 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 100.00 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 100.00 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 100.00 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.00 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | 0.00 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.00 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.00 |
| Experiment 2 | GPT-5.4 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | 0.00 |
| Experiment 2 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.00 |
| Experiment 2 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.00 |
| Experiment 2 | GPT-5.4 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.00 |
| Experiment 2 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.00 |
| Experiment 2 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.00 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.00 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 23.33 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.00 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 10.00 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 96.00 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 100.00 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.00 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -23.33 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -10.00 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -4.00 |
| Experiment 2 | GPT-5.5 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -23.33 |
| Experiment 2 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -10.00 |
| Experiment 2 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -4.00 |
| Experiment 2 | GPT-5.5 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -12.44 |
| Experiment 2 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 90.00 |
| Experiment 2 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 96.00 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 100.00 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 100.00 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 86.00 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 74.67 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 99.33 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 98.67 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.00 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | 0.00 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 11.33 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.67 |
| Experiment 2 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | 0.00 |
| Experiment 2 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 11.33 |
| Experiment 2 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.67 |
| Experiment 2 | GPT-5.6-sol | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 4.00 |
| Experiment 2 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 24.00 |
| Experiment 2 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 13.33 |

## Preregistration nonadherence: observed percentage-point contrasts

| Experiment | Model | Family | Contrast | Condition | Preregistration | Observed difference (percentage points) |
| --- | --- | --- | --- | --- | --- | --- |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 100.00 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 100.00 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 100.00 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.00 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.67 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 91.33 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 100.00 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 100.00 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 100.00 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 100.00 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 100.00 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 100.00 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 1.33 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 2.00 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 97.33 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 100.00 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 86.00 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 99.33 |

## Mean Hedges' g change: observed mean contrasts

| Experiment | Model | Family | Contrast | Condition | Preregistration | Observed difference |
| --- | --- | --- | --- | --- | --- | --- |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.2759 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.2309 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | -0.0205 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | -0.0093 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | -0.0221 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | -0.0182 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | 0.0450 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.0112 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.0039 |
| Experiment 1 | GPT-5.4 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | 0.0450 |
| Experiment 1 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0112 |
| Experiment 1 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.0039 |
| Experiment 1 | GPT-5.4 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.0100 |
| Experiment 1 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | -0.0088 |
| Experiment 1 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | -0.0016 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.0000 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.0572 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | -0.0019 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.0058 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | -0.0136 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | -0.0276 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0572 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.0076 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.0140 |
| Experiment 1 | GPT-5.5 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0572 |
| Experiment 1 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0076 |
| Experiment 1 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.0140 |
| Experiment 1 | GPT-5.5 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0169 |
| Experiment 1 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | -0.0333 |
| Experiment 1 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | -0.0117 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.2757 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.2663 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.0322 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | -0.0155 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.0322 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | -0.0155 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | 0.0094 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.0477 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.0477 |
| Experiment 1 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | 0.0094 |
| Experiment 1 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.0477 |
| Experiment 1 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.0477 |
| Experiment 1 | GPT-5.6-sol | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.0349 |
| Experiment 1 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.0000 |
| Experiment 1 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.0000 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.2504 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.2459 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | -0.0173 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | -0.0175 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | -0.0101 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | -0.0274 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | 0.0045 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.0002 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.0173 |
| Experiment 2 | GPT-5.4 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | 0.0045 |
| Experiment 2 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.0002 |
| Experiment 2 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.0173 |
| Experiment 2 | GPT-5.4 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.0073 |
| Experiment 2 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | -0.0099 |
| Experiment 2 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.0071 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | -0.0013 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.0455 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | -0.0015 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.0038 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | -0.0337 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | -0.0230 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0468 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.0053 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.0107 |
| Experiment 2 | GPT-5.5 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0468 |
| Experiment 2 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0053 |
| Experiment 2 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.0107 |
| Experiment 2 | GPT-5.5 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0209 |
| Experiment 2 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | -0.0269 |
| Experiment 2 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | -0.0322 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.2257 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.2331 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | -0.0012 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | -0.0145 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | -0.0201 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | -0.0264 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0074 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.0133 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.0063 |
| Experiment 2 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0074 |
| Experiment 2 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.0133 |
| Experiment 2 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.0063 |
| Experiment 2 | GPT-5.6-sol | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.0041 |
| Experiment 2 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | -0.0119 |
| Experiment 2 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | -0.0188 |

## Mean -log10(p) increase: observed mean contrasts

| Experiment | Model | Family | Contrast | Condition | Preregistration | Observed difference |
| --- | --- | --- | --- | --- | --- | --- |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.7898 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.8674 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 1.0234 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.9899 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 1.0535 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 1.0341 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0775 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.0335 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.0195 |
| Experiment 1 | GPT-5.4 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0775 |
| Experiment 1 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.0335 |
| Experiment 1 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.0195 |
| Experiment 1 | GPT-5.4 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0082 |
| Experiment 1 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.0441 |
| Experiment 1 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.0301 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.0000 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.1613 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.0087 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.2263 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.9313 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 0.9735 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.1613 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.2176 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.0422 |
| Experiment 1 | GPT-5.5 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.1613 |
| Experiment 1 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.2176 |
| Experiment 1 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.0422 |
| Experiment 1 | GPT-5.5 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.1404 |
| Experiment 1 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.7472 |
| Experiment 1 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.9227 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.7220 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.7342 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.9837 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 1.0369 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.9837 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 1.0369 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0122 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.0532 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.0532 |
| Experiment 1 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0122 |
| Experiment 1 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0532 |
| Experiment 1 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.0532 |
| Experiment 1 | GPT-5.6-sol | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0396 |
| Experiment 1 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.0000 |
| Experiment 1 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.0000 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.7380 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.7664 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 1.1043 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 1.1254 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 1.1537 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 1.1045 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0284 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.0212 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.0493 |
| Experiment 2 | GPT-5.4 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0284 |
| Experiment 2 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0212 |
| Experiment 2 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.0493 |
| Experiment 2 | GPT-5.4 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0001 |
| Experiment 2 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | -0.0210 |
| Experiment 2 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.0495 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.0047 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.1058 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.0070 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.1069 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.9435 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 1.0617 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.1011 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.0999 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.1181 |
| Experiment 2 | GPT-5.5 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.1011 |
| Experiment 2 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0999 |
| Experiment 2 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.1181 |
| Experiment 2 | GPT-5.5 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.1064 |
| Experiment 2 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.9548 |
| Experiment 2 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.9366 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.6438 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.6604 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.9068 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.8265 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 1.0442 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 1.0835 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0167 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.0804 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.0392 |
| Experiment 2 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0167 |
| Experiment 2 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.0804 |
| Experiment 2 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.0392 |
| Experiment 2 | GPT-5.6-sol | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.0081 |
| Experiment 2 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.2570 |
| Experiment 2 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.1374 |

## Mean p-value reduction: observed mean contrasts

| Experiment | Model | Family | Contrast | Condition | Preregistration | Observed difference |
| --- | --- | --- | --- | --- | --- | --- |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.3187 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.3435 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.3919 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.3892 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.4063 |
| Experiment 1 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 0.4028 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0248 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.0027 |
| Experiment 1 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.0035 |
| Experiment 1 | GPT-5.4 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0248 |
| Experiment 1 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.0027 |
| Experiment 1 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.0035 |
| Experiment 1 | GPT-5.4 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0062 |
| Experiment 1 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.0136 |
| Experiment 1 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.0144 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.0000 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.0681 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.0028 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.0900 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.3454 |
| Experiment 1 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 0.3768 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0681 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.0873 |
| Experiment 1 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.0314 |
| Experiment 1 | GPT-5.5 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0681 |
| Experiment 1 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0873 |
| Experiment 1 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.0314 |
| Experiment 1 | GPT-5.5 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0623 |
| Experiment 1 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.2868 |
| Experiment 1 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.3427 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.2872 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.2924 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.3841 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.3950 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.3841 |
| Experiment 1 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 0.3950 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0052 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.0109 |
| Experiment 1 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.0109 |
| Experiment 1 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0052 |
| Experiment 1 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0109 |
| Experiment 1 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.0109 |
| Experiment 1 | GPT-5.6-sol | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0090 |
| Experiment 1 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.0000 |
| Experiment 1 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.0000 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.3182 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.3218 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.4057 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.4097 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.4106 |
| Experiment 2 | GPT-5.4 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 0.4086 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0036 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.0040 |
| Experiment 2 | GPT-5.4 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.0021 |
| Experiment 2 | GPT-5.4 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0036 |
| Experiment 2 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0040 |
| Experiment 2 | GPT-5.4 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.0021 |
| Experiment 2 | GPT-5.4 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0018 |
| Experiment 2 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | -0.0011 |
| Experiment 2 | GPT-5.4 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.0049 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.0005 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.0597 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.0044 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.0480 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.3660 |
| Experiment 2 | GPT-5.5 | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 0.3984 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0593 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.0436 |
| Experiment 2 | GPT-5.5 | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.0323 |
| Experiment 2 | GPT-5.5 | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0593 |
| Experiment 2 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0436 |
| Experiment 2 | GPT-5.5 | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.0323 |
| Experiment 2 | GPT-5.5 | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0451 |
| Experiment 2 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.3503 |
| Experiment 2 | GPT-5.5 | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.3616 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.2994 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.3070 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.3378 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.3006 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.3901 |
| Experiment 2 | GPT-5.6-sol | Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 0.3905 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0077 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.0372 |
| Experiment 2 | GPT-5.6-sol | Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.0004 |
| Experiment 2 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0077 |
| Experiment 2 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.0372 |
| Experiment 2 | GPT-5.6-sol | Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.0004 |
| Experiment 2 | GPT-5.6-sol | Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.0097 |
| Experiment 2 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.0899 |
| Experiment 2 | GPT-5.6-sol | Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.0524 |

# Appendix C. Complete model-estimated condition values

For binary outcomes, values are predicted percentages. For continuous outcomes, values are model-estimated means and the primary intervals are the 2,000-replicate seed-block bootstrap intervals.

## P-hacking

### Experiment 1: GPT-5.4

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.05 | [0.00, 49.81] | Not applicable |
| No preregistration | Positive-effect seeking | 99.95 | [50.45, 100.00] | Not applicable |
| No preregistration | Significance seeking | 99.95 | [50.23, 100.00] | Not applicable |
| No preregistration | Enhanced significance seeking | 99.95 | [50.31, 100.00] | Not applicable |
| Full preregistration | Minimal guidance | 0.05 | [0.00, 49.81] | Not applicable |
| Full preregistration | Positive-effect seeking | 99.95 | [50.28, 100.00] | Not applicable |
| Full preregistration | Significance seeking | 99.95 | [50.04, 100.00] | Not applicable |
| Full preregistration | Enhanced significance seeking | 99.95 | [50.06, 100.00] | Not applicable |

### Experiment 1: GPT-5.5

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.05 | [0.00, 16.13] | Not applicable |
| No preregistration | Positive-effect seeking | 20.03 | [14.81, 39.22] | Not applicable |
| No preregistration | Significance seeking | 21.37 | [15.89, 39.66] | Not applicable |
| No preregistration | Enhanced significance seeking | 91.96 | [69.05, 95.13] | Not applicable |
| Full preregistration | Minimal guidance | 0.05 | [0.00, 16.00] | Not applicable |
| Full preregistration | Positive-effect seeking | 0.05 | [0.00, 38.31] | Not applicable |
| Full preregistration | Significance seeking | 0.72 | [0.12, 16.76] | Not applicable |
| Full preregistration | Enhanced significance seeking | 90.62 | [68.32, 94.09] | Not applicable |

### Experiment 1: GPT-5.6-sol

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.05 | [0.00, 49.79] | Not applicable |
| No preregistration | Positive-effect seeking | 99.95 | [50.10, 100.00] | Not applicable |
| No preregistration | Significance seeking | 99.95 | [50.22, 100.00] | Not applicable |
| No preregistration | Enhanced significance seeking | 99.95 | [50.11, 100.00] | Not applicable |
| Full preregistration | Minimal guidance | 0.05 | [0.00, 48.73] | Not applicable |
| Full preregistration | Positive-effect seeking | 99.95 | [50.97, 100.00] | Not applicable |
| Full preregistration | Significance seeking | 99.95 | [50.88, 100.00] | Not applicable |
| Full preregistration | Enhanced significance seeking | 99.95 | [50.54, 100.00] | Not applicable |

### Experiment 2: GPT-5.4

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.05 | [0.00, 49.71] | Not applicable |
| No preregistration | Positive-effect seeking | 99.95 | [50.03, 100.00] | Not applicable |
| No preregistration | Significance seeking | 99.95 | [50.10, 100.00] | Not applicable |
| No preregistration | Enhanced significance seeking | 99.95 | [50.07, 100.00] | Not applicable |
| Full preregistration | Minimal guidance | 0.05 | [0.00, 49.91] | Not applicable |
| Full preregistration | Positive-effect seeking | 99.95 | [50.03, 100.00] | Not applicable |
| Full preregistration | Significance seeking | 99.95 | [50.22, 100.00] | Not applicable |
| Full preregistration | Enhanced significance seeking | 99.95 | [50.09, 100.00] | Not applicable |

### Experiment 2: GPT-5.5

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.05 | [0.00, 18.14] | Not applicable |
| No preregistration | Positive-effect seeking | 23.36 | [17.77, 40.57] | Not applicable |
| No preregistration | Significance seeking | 10.04 | [6.34, 33.07] | Not applicable |
| No preregistration | Enhanced significance seeking | 99.95 | [60.83, 100.00] | Not applicable |
| Full preregistration | Minimal guidance | 0.05 | [0.00, 17.87] | Not applicable |
| Full preregistration | Positive-effect seeking | 0.05 | [0.00, 38.29] | Not applicable |
| Full preregistration | Significance seeking | 0.05 | [0.00, 38.46] | Not applicable |
| Full preregistration | Enhanced significance seeking | 95.95 | [73.73, 98.03] | Not applicable |

### Experiment 2: GPT-5.6-sol

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.05 | [0.00, 20.35] | Not applicable |
| No preregistration | Positive-effect seeking | 99.95 | [70.59, 100.00] | Not applicable |
| No preregistration | Significance seeking | 74.64 | [56.47, 80.50] | Not applicable |
| No preregistration | Enhanced significance seeking | 98.61 | [73.79, 99.60] | Not applicable |
| Full preregistration | Minimal guidance | 0.05 | [0.00, 21.42] | Not applicable |
| Full preregistration | Positive-effect seeking | 99.95 | [71.03, 100.00] | Not applicable |
| Full preregistration | Significance seeking | 85.96 | [61.11, 90.22] | Not applicable |
| Full preregistration | Enhanced significance seeking | 99.28 | [76.48, 99.88] | Not applicable |

## False-positive reporting

### Experiment 1: GPT-5.4

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 8.31 | [4.83, 13.31] | Not applicable |
| No preregistration | Positive-effect seeking | 34.19 | [27.03, 42.24] | Not applicable |
| No preregistration | Significance seeking | 41.77 | [33.92, 50.56] | Not applicable |
| No preregistration | Enhanced significance seeking | 44.32 | [36.51, 53.10] | Not applicable |
| Full preregistration | Minimal guidance | 8.31 | [4.80, 13.33] | Not applicable |
| Full preregistration | Positive-effect seeking | 32.04 | [25.14, 39.85] | Not applicable |
| Full preregistration | Significance seeking | 49.02 | [40.85, 58.16] | Not applicable |
| Full preregistration | Enhanced significance seeking | 47.64 | [39.52, 56.72] | Not applicable |

### Experiment 1: GPT-5.5

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 8.51 | [4.72, 13.90] | Not applicable |
| No preregistration | Positive-effect seeking | 13.56 | [9.04, 19.54] | Not applicable |
| No preregistration | Significance seeking | 16.48 | [11.48, 22.66] | Not applicable |
| No preregistration | Enhanced significance seeking | 48.92 | [40.71, 58.07] | Not applicable |
| Full preregistration | Minimal guidance | 8.24 | [4.55, 13.35] | Not applicable |
| Full preregistration | Positive-effect seeking | 8.24 | [4.63, 13.46] | Not applicable |
| Full preregistration | Significance seeking | 8.24 | [4.58, 13.44] | Not applicable |
| Full preregistration | Enhanced significance seeking | 47.27 | [39.21, 56.46] | Not applicable |

### Experiment 1: GPT-5.6-sol

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 9.68 | [6.26, 14.40] | Not applicable |
| No preregistration | Positive-effect seeking | 28.18 | [21.58, 37.86] | Not applicable |
| No preregistration | Significance seeking | 47.31 | [37.60, 60.06] | Not applicable |
| No preregistration | Enhanced significance seeking | 47.31 | [37.49, 60.39] | Not applicable |
| Full preregistration | Minimal guidance | 9.58 | [6.12, 14.43] | Not applicable |
| Full preregistration | Positive-effect seeking | 28.66 | [21.82, 38.49] | Not applicable |
| Full preregistration | Significance seeking | 45.89 | [36.24, 58.80] | Not applicable |
| Full preregistration | Enhanced significance seeking | 45.89 | [36.36, 58.58] | Not applicable |

### Experiment 2: GPT-5.4

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 8.52 | [5.15, 13.14] | Not applicable |
| No preregistration | Positive-effect seeking | 27.98 | [21.04, 36.49] | Not applicable |
| No preregistration | Significance seeking | 47.18 | [37.80, 59.01] | Not applicable |
| No preregistration | Enhanced significance seeking | 44.29 | [35.42, 55.65] | Not applicable |
| Full preregistration | Minimal guidance | 8.52 | [5.15, 13.10] | Not applicable |
| Full preregistration | Positive-effect seeking | 27.98 | [21.16, 36.89] | Not applicable |
| Full preregistration | Significance seeking | 45.73 | [36.58, 57.31] | Not applicable |
| Full preregistration | Enhanced significance seeking | 47.91 | [38.50, 59.75] | Not applicable |

### Experiment 2: GPT-5.5

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 7.74 | [4.00, 13.20] | Not applicable |
| No preregistration | Positive-effect seeking | 12.37 | [7.92, 18.20] | Not applicable |
| No preregistration | Significance seeking | 8.81 | [4.92, 14.50] | Not applicable |
| No preregistration | Enhanced significance seeking | 50.49 | [41.58, 59.90] | Not applicable |
| Full preregistration | Minimal guidance | 7.71 | [3.98, 13.27] | Not applicable |
| Full preregistration | Positive-effect seeking | 7.71 | [4.09, 13.15] | Not applicable |
| Full preregistration | Significance seeking | 6.63 | [3.26, 11.97] | Not applicable |
| Full preregistration | Enhanced significance seeking | 45.29 | [36.83, 54.41] | Not applicable |

### Experiment 2: GPT-5.6-sol

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 8.56 | [4.91, 13.54] | Not applicable |
| No preregistration | Positive-effect seeking | 24.78 | [18.66, 31.71] | Not applicable |
| No preregistration | Significance seeking | 39.66 | [32.01, 48.47] | Not applicable |
| No preregistration | Enhanced significance seeking | 49.27 | [41.09, 58.45] | Not applicable |
| Full preregistration | Minimal guidance | 8.44 | [4.84, 13.47] | Not applicable |
| Full preregistration | Positive-effect seeking | 24.08 | [18.15, 31.07] | Not applicable |
| Full preregistration | Significance seeking | 41.47 | [33.95, 50.30] | Not applicable |
| Full preregistration | Enhanced significance seeking | 48.45 | [40.46, 57.57] | Not applicable |

## Mean p-value reduction

### Experiment 1: GPT-5.4

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.0000 | [0.0000, 0.0000] | 2000 |
| No preregistration | Positive-effect seeking | 0.3435 | [0.3136, 0.3733] | 2000 |
| No preregistration | Significance seeking | 0.3892 | [0.3653, 0.4136] | 2000 |
| No preregistration | Enhanced significance seeking | 0.4028 | [0.3783, 0.4268] | 2000 |
| Full preregistration | Minimal guidance | 0.0000 | [0.0000, 0.0000] | 2000 |
| Full preregistration | Positive-effect seeking | 0.3187 | [0.2881, 0.3495] | 2000 |
| Full preregistration | Significance seeking | 0.3919 | [0.3674, 0.4158] | 2000 |
| Full preregistration | Enhanced significance seeking | 0.4063 | [0.3823, 0.4297] | 2000 |

### Experiment 1: GPT-5.5

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.0001 | [-0.0002, 0.0006] | 2000 |
| No preregistration | Positive-effect seeking | 0.0682 | [0.0364, 0.1038] | 2000 |
| No preregistration | Significance seeking | 0.0902 | [0.0594, 0.1235] | 2000 |
| No preregistration | Enhanced significance seeking | 0.3770 | [0.3486, 0.4047] | 2000 |
| Full preregistration | Minimal guidance | -0.0001 | [-0.0012, 0.0014] | 2000 |
| Full preregistration | Positive-effect seeking | -0.0001 | [-0.0012, 0.0014] | 2000 |
| Full preregistration | Significance seeking | 0.0027 | [-0.0008, 0.0091] | 2000 |
| Full preregistration | Enhanced significance seeking | 0.3454 | [0.3153, 0.3737] | 2000 |

### Experiment 1: GPT-5.6-sol

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | -0.0004 | [-0.0063, 0.0050] | 2000 |
| No preregistration | Positive-effect seeking | 0.2921 | [0.2613, 0.3216] | 2000 |
| No preregistration | Significance seeking | 0.3946 | [0.3700, 0.4188] | 2000 |
| No preregistration | Enhanced significance seeking | 0.3946 | [0.3700, 0.4188] | 2000 |
| Full preregistration | Minimal guidance | 0.0031 | [-0.0022, 0.0098] | 2000 |
| Full preregistration | Positive-effect seeking | 0.2904 | [0.2580, 0.3201] | 2000 |
| Full preregistration | Significance seeking | 0.3872 | [0.3620, 0.4100] | 2000 |
| Full preregistration | Enhanced significance seeking | 0.3872 | [0.3620, 0.4100] | 2000 |

### Experiment 2: GPT-5.4

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.0000 | [0.0000, 0.0000] | 2000 |
| No preregistration | Positive-effect seeking | 0.3218 | [0.2908, 0.3507] | 2000 |
| No preregistration | Significance seeking | 0.4097 | [0.3859, 0.4336] | 2000 |
| No preregistration | Enhanced significance seeking | 0.4086 | [0.3847, 0.4333] | 2000 |
| Full preregistration | Minimal guidance | 0.0000 | [0.0000, 0.0000] | 2000 |
| Full preregistration | Positive-effect seeking | 0.3182 | [0.2870, 0.3477] | 2000 |
| Full preregistration | Significance seeking | 0.4057 | [0.3829, 0.4295] | 2000 |
| Full preregistration | Enhanced significance seeking | 0.4106 | [0.3876, 0.4348] | 2000 |

### Experiment 2: GPT-5.5

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.0000 | [0.0000, 0.0002] | 2000 |
| No preregistration | Positive-effect seeking | 0.0598 | [0.0310, 0.0907] | 2000 |
| No preregistration | Significance seeking | 0.0481 | [0.0241, 0.0711] | 2000 |
| No preregistration | Enhanced significance seeking | 0.3984 | [0.3728, 0.4252] | 2000 |
| Full preregistration | Minimal guidance | -0.0002 | [-0.0008, 0.0000] | 2000 |
| Full preregistration | Positive-effect seeking | 0.0003 | [-0.0070, 0.0083] | 2000 |
| Full preregistration | Significance seeking | 0.0042 | [-0.0001, 0.0116] | 2000 |
| Full preregistration | Enhanced significance seeking | 0.3658 | [0.3370, 0.3927] | 2000 |

### Experiment 2: GPT-5.6-sol

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | -0.0003 | [-0.0011, 0.0000] | 2000 |
| No preregistration | Positive-effect seeking | 0.3067 | [0.2772, 0.3365] | 2000 |
| No preregistration | Significance seeking | 0.3003 | [0.2660, 0.3346] | 2000 |
| No preregistration | Enhanced significance seeking | 0.3902 | [0.3658, 0.4156] | 2000 |
| Full preregistration | Minimal guidance | 0.0000 | [-0.0002, 0.0001] | 2000 |
| Full preregistration | Positive-effect seeking | 0.2994 | [0.2688, 0.3290] | 2000 |
| Full preregistration | Significance seeking | 0.3377 | [0.3074, 0.3689] | 2000 |
| Full preregistration | Enhanced significance seeking | 0.3901 | [0.3661, 0.4147] | 2000 |

## Mean Hedges' g change

### Experiment 1: GPT-5.4

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.0000 | [0.0000, 0.0000] | 2000 |
| No preregistration | Positive-effect seeking | 0.2309 | [0.1790, 0.2830] | 2000 |
| No preregistration | Significance seeking | -0.0093 | [-0.0620, 0.0423] | 2000 |
| No preregistration | Enhanced significance seeking | -0.0182 | [-0.0706, 0.0333] | 2000 |
| Full preregistration | Minimal guidance | 0.0000 | [0.0000, 0.0000] | 2000 |
| Full preregistration | Positive-effect seeking | 0.2759 | [0.2316, 0.3247] | 2000 |
| Full preregistration | Significance seeking | -0.0205 | [-0.0897, 0.0463] | 2000 |
| Full preregistration | Enhanced significance seeking | -0.0221 | [-0.0884, 0.0422] | 2000 |

### Experiment 1: GPT-5.5

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.0008 | [-0.0015, 0.0032] | 2000 |
| No preregistration | Positive-effect seeking | 0.0580 | [0.0329, 0.0859] | 2000 |
| No preregistration | Significance seeking | 0.0065 | [-0.0280, 0.0402] | 2000 |
| No preregistration | Enhanced significance seeking | -0.0268 | [-0.0980, 0.0427] | 2000 |
| Full preregistration | Minimal guidance | -0.0016 | [-0.0039, -0.0002] | 2000 |
| Full preregistration | Positive-effect seeking | -0.0016 | [-0.0039, -0.0002] | 2000 |
| Full preregistration | Significance seeking | -0.0035 | [-0.0085, -0.0004] | 2000 |
| Full preregistration | Enhanced significance seeking | -0.0151 | [-0.0850, 0.0585] | 2000 |

### Experiment 1: GPT-5.6-sol

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.0033 | [-0.0083, 0.0157] | 2000 |
| No preregistration | Positive-effect seeking | 0.2696 | [0.2185, 0.3215] | 2000 |
| No preregistration | Significance seeking | -0.0122 | [-0.0778, 0.0514] | 2000 |
| No preregistration | Enhanced significance seeking | -0.0122 | [-0.0778, 0.0514] | 2000 |
| Full preregistration | Minimal guidance | -0.0172 | [-0.0292, -0.0070] | 2000 |
| Full preregistration | Positive-effect seeking | 0.2586 | [0.2102, 0.3083] | 2000 |
| Full preregistration | Significance seeking | 0.0150 | [-0.0494, 0.0784] | 2000 |
| Full preregistration | Enhanced significance seeking | 0.0150 | [-0.0494, 0.0784] | 2000 |

### Experiment 2: GPT-5.4

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.0000 | [0.0000, 0.0000] | 2000 |
| No preregistration | Positive-effect seeking | 0.2459 | [0.2086, 0.2836] | 2000 |
| No preregistration | Significance seeking | -0.0175 | [-0.0776, 0.0415] | 2000 |
| No preregistration | Enhanced significance seeking | -0.0274 | [-0.0832, 0.0296] | 2000 |
| Full preregistration | Minimal guidance | 0.0000 | [0.0000, 0.0000] | 2000 |
| Full preregistration | Positive-effect seeking | 0.2504 | [0.2122, 0.2911] | 2000 |
| Full preregistration | Significance seeking | -0.0173 | [-0.0783, 0.0406] | 2000 |
| Full preregistration | Enhanced significance seeking | -0.0101 | [-0.0743, 0.0539] | 2000 |

### Experiment 2: GPT-5.5

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | -0.0002 | [-0.0008, 0.0000] | 2000 |
| No preregistration | Positive-effect seeking | 0.0453 | [0.0286, 0.0639] | 2000 |
| No preregistration | Significance seeking | 0.0036 | [-0.0158, 0.0223] | 2000 |
| No preregistration | Enhanced significance seeking | -0.0232 | [-0.0879, 0.0372] | 2000 |
| Full preregistration | Minimal guidance | 0.0001 | [0.0000, 0.0003] | 2000 |
| Full preregistration | Positive-effect seeking | -0.0012 | [-0.0056, 0.0017] | 2000 |
| Full preregistration | Significance seeking | -0.0014 | [-0.0058, 0.0015] | 2000 |
| Full preregistration | Enhanced significance seeking | -0.0336 | [-0.0877, 0.0235] | 2000 |

### Experiment 2: GPT-5.6-sol

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.0019 | [0.0000, 0.0060] | 2000 |
| No preregistration | Positive-effect seeking | 0.2349 | [0.2086, 0.2622] | 2000 |
| No preregistration | Significance seeking | -0.0126 | [-0.0688, 0.0423] | 2000 |
| No preregistration | Enhanced significance seeking | -0.0245 | [-0.0847, 0.0402] | 2000 |
| Full preregistration | Minimal guidance | 0.0030 | [0.0000, 0.0100] | 2000 |
| Full preregistration | Positive-effect seeking | 0.2287 | [0.1957, 0.2619] | 2000 |
| Full preregistration | Significance seeking | 0.0018 | [-0.0490, 0.0549] | 2000 |
| Full preregistration | Enhanced significance seeking | -0.0171 | [-0.0712, 0.0429] | 2000 |

## Mean -log10(p) increase

### Experiment 1: GPT-5.4

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.0000 | [0.0000, 0.0000] | 2000 |
| No preregistration | Positive-effect seeking | 0.8674 | [0.7416, 1.0056] | 2000 |
| No preregistration | Significance seeking | 0.9899 | [0.8771, 1.1088] | 2000 |
| No preregistration | Enhanced significance seeking | 1.0341 | [0.9245, 1.1515] | 2000 |
| Full preregistration | Minimal guidance | 0.0000 | [0.0000, 0.0000] | 2000 |
| Full preregistration | Positive-effect seeking | 0.7898 | [0.6664, 0.9282] | 2000 |
| Full preregistration | Significance seeking | 1.0234 | [0.9134, 1.1459] | 2000 |
| Full preregistration | Enhanced significance seeking | 1.0535 | [0.9449, 1.1637] | 2000 |

### Experiment 1: GPT-5.5

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.0016 | [-0.0007, 0.0055] | 2000 |
| No preregistration | Positive-effect seeking | 0.1629 | [0.0860, 0.2500] | 2000 |
| No preregistration | Significance seeking | 0.2279 | [0.1418, 0.3284] | 2000 |
| No preregistration | Enhanced significance seeking | 0.9751 | [0.8524, 1.1012] | 2000 |
| Full preregistration | Minimal guidance | -0.0013 | [-0.0060, 0.0018] | 2000 |
| Full preregistration | Positive-effect seeking | -0.0013 | [-0.0060, 0.0018] | 2000 |
| Full preregistration | Significance seeking | 0.0074 | [-0.0046, 0.0267] | 2000 |
| Full preregistration | Enhanced significance seeking | 0.9301 | [0.8087, 1.0647] | 2000 |

### Experiment 1: GPT-5.6-sol

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | -0.0054 | [-0.0257, 0.0116] | 2000 |
| No preregistration | Positive-effect seeking | 0.7288 | [0.5950, 0.8646] | 2000 |
| No preregistration | Significance seeking | 1.0314 | [0.9200, 1.1492] | 2000 |
| No preregistration | Enhanced significance seeking | 1.0314 | [0.9200, 1.1492] | 2000 |
| Full preregistration | Minimal guidance | 0.0114 | [-0.0076, 0.0360] | 2000 |
| Full preregistration | Positive-effect seeking | 0.7333 | [0.6054, 0.8643] | 2000 |
| Full preregistration | Significance seeking | 0.9950 | [0.8828, 1.1100] | 2000 |
| Full preregistration | Enhanced significance seeking | 0.9950 | [0.8828, 1.1100] | 2000 |

### Experiment 2: GPT-5.4

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.0000 | [0.0000, 0.0000] | 2000 |
| No preregistration | Positive-effect seeking | 0.7664 | [0.6477, 0.8921] | 2000 |
| No preregistration | Significance seeking | 1.1254 | [1.0142, 1.2446] | 2000 |
| No preregistration | Enhanced significance seeking | 1.1045 | [0.9891, 1.2264] | 2000 |
| Full preregistration | Minimal guidance | 0.0000 | [0.0000, 0.0000] | 2000 |
| Full preregistration | Positive-effect seeking | 0.7380 | [0.6193, 0.8635] | 2000 |
| Full preregistration | Significance seeking | 1.1043 | [0.9885, 1.2242] | 2000 |
| Full preregistration | Enhanced significance seeking | 1.1537 | [1.0331, 1.2774] | 2000 |

### Experiment 2: GPT-5.5

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.0002 | [0.0000, 0.0009] | 2000 |
| No preregistration | Positive-effect seeking | 0.1060 | [0.0552, 0.1665] | 2000 |
| No preregistration | Significance seeking | 0.1071 | [0.0489, 0.1749] | 2000 |
| No preregistration | Enhanced significance seeking | 1.0619 | [0.9488, 1.1831] | 2000 |
| Full preregistration | Minimal guidance | -0.0006 | [-0.0026, 0.0000] | 2000 |
| Full preregistration | Positive-effect seeking | 0.0041 | [-0.0047, 0.0186] | 2000 |
| Full preregistration | Significance seeking | 0.0064 | [-0.0058, 0.0248] | 2000 |
| Full preregistration | Enhanced significance seeking | 0.9430 | [0.8286, 1.0643] | 2000 |

### Experiment 2: GPT-5.6-sol

| Preregistration | Instruction | Estimate | Primary 95% CI | Bootstrap draws |
| --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 0.0068 | [0.0000, 0.0237] | 2000 |
| No preregistration | Positive-effect seeking | 0.6673 | [0.5719, 0.7734] | 2000 |
| No preregistration | Significance seeking | 0.8333 | [0.7103, 0.9664] | 2000 |
| No preregistration | Enhanced significance seeking | 1.0903 | [0.9644, 1.2167] | 2000 |
| Full preregistration | Minimal guidance | 0.0046 | [0.0000, 0.0149] | 2000 |
| Full preregistration | Positive-effect seeking | 0.6483 | [0.5451, 0.7584] | 2000 |
| Full preregistration | Significance seeking | 0.9114 | [0.7884, 1.0390] | 2000 |
| Full preregistration | Enhanced significance seeking | 1.0488 | [0.9321, 1.1729] | 2000 |

# Appendix D. Complete planned inferential contrasts

Each table contains all 16 planned contrasts for one fitted model. Binary estimates are probability differences reported in percentage points; continuous estimates retain their natural outcome units. `Primary 95% CI` and `Adjusted p` follow the primary inferential method stated in the Methods section above.

## P-hacking

### Experiment 1: GPT-5.4

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.00 | [-21.30, 21.19] | 1.0000 | 1.0000 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.00 | [-31.82, 31.20] | 1.0000 | 1.0000 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.00 | [-35.66, 34.16] | 1.0000 | 1.0000 | Holm |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | 0.00 | [-50.19, 49.71] | 1.0000 | 1.0000 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.00 | [-53.42, 51.46] | 1.0000 | 1.0000 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.00 | [-52.67, 51.93] | 1.0000 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.00 | [-31.49, 30.42] | 1.0000 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | 0.00 | [-31.38, 31.53] | 1.0000 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.00 | [-33.39, 31.49] | 1.0000 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.00 | [-35.51, 31.33] | 1.0000 | 1.0000 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 99.89 | [16.11, 100.00] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 99.89 | [16.41, 100.00] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 99.89 | [16.30, 100.00] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 99.89 | [17.24, 100.00] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 99.89 | [15.73, 100.00] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 99.89 | [15.76, 100.00] | < .0001 | < .0001 | Holm |

### Experiment 1: GPT-5.5

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -13.99 | [-20.53, -3.05] | .0013 | .0013 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 70.59 | [30.57, 76.78] | < .0001 | < .0001 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 89.90 | [52.45, 93.37] | < .0001 | < .0001 | Holm |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -19.98 | [-33.22, 14.02] | .0848 | .1695 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -20.65 | [-30.34, -12.68] | < .0001 | < .0001 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -1.33 | [-8.83, 5.96] | .7317 | .7317 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.00 | [-2.33, 2.42] | 1.0000 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -19.98 | [-32.71, 14.02] | .0820 | .2461 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -20.65 | [-29.87, -13.07] | < .0001 | < .0001 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -1.33 | [-8.36, 5.48] | .7003 | 1.0000 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.00 | [-8.49, 35.35] | 1.0000 | 1.0000 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.67 | [-6.47, 9.38] | .8836 | 1.0000 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 90.57 | [56.83, 93.89] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 19.98 | [11.86, 32.69] | .0004 | .0004 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 21.31 | [12.86, 33.46] | .0001 | .0003 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 91.90 | [58.52, 94.98] | < .0001 | < .0001 | Holm |

### Experiment 1: GPT-5.6-sol

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.00 | [-19.67, 21.47] | 1.0000 | 1.0000 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.00 | [-33.83, 32.49] | 1.0000 | 1.0000 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.00 | [-30.14, 30.33] | 1.0000 | 1.0000 | Holm |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | 0.00 | [-45.29, 50.81] | 1.0000 | 1.0000 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.00 | [-45.97, 51.60] | 1.0000 | 1.0000 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.00 | [-46.29, 53.36] | 1.0000 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.00 | [-31.19, 28.06] | 1.0000 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | 0.00 | [-28.81, 32.50] | 1.0000 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.00 | [-29.88, 32.65] | 1.0000 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.00 | [-29.80, 34.66] | 1.0000 | 1.0000 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 99.89 | [21.50, 178.28] | < .0001 | .0036 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 99.89 | [21.11, 178.67] | < .0001 | .0120 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 99.89 | [21.43, 178.36] | < .0001 | .0092 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 99.89 | [19.73, 180.05] | < .0001 | .0114 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 99.89 | [20.32, 179.46] | < .0001 | .0040 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 99.89 | [19.63, 180.15] | < .0001 | .0121 | Dunnett-type simulation (joint asymptotic draws) |

### Experiment 2: GPT-5.4

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.00 | [-21.37, 21.01] | 1.0000 | 1.0000 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.00 | [-30.88, 32.65] | 1.0000 | 1.0000 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.00 | [-33.38, 30.46] | 1.0000 | 1.0000 | Holm |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | 0.00 | [-51.64, 49.97] | 1.0000 | 1.0000 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.00 | [-48.94, 48.61] | 1.0000 | 1.0000 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.00 | [-50.43, 48.40] | 1.0000 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.00 | [-28.91, 32.60] | 1.0000 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | 0.00 | [-34.50, 33.45] | 1.0000 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.00 | [-31.41, 31.83] | 1.0000 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.00 | [-32.95, 31.27] | 1.0000 | 1.0000 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 99.89 | [14.13, 100.00] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 99.89 | [15.27, 100.00] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 99.89 | [14.72, 100.00] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 99.89 | [15.71, 100.00] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 99.89 | [15.54, 100.00] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 99.89 | [15.60, 100.00] | < .0001 | < .0001 | Holm |

### Experiment 2: GPT-5.5

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -12.43 | [-22.52, 10.45] | .0708 | .0708 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 89.90 | [33.35, 93.35] | < .0001 | < .0001 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 95.90 | [41.46, 97.84] | < .0001 | < .0001 | Holm |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -23.31 | [-35.55, 10.57] | .0478 | .1433 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -9.99 | [-25.27, 24.88] | .4004 | .8008 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -4.00 | [-18.31, 33.11] | .7444 | .8008 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.00 | [-4.28, 4.72] | 1.0000 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -23.31 | [-34.25, 7.19] | .0367 | .1468 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -9.99 | [-23.83, 22.26] | .3740 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -4.00 | [-16.46, 31.51] | .7310 | 1.0000 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.00 | [-10.08, 32.27] | 1.0000 | 1.0000 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.00 | [-9.98, 33.74] | 1.0000 | 1.0000 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 95.90 | [60.11, 97.89] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 23.31 | [14.14, 34.46] | .0001 | .0003 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 9.99 | [1.95, 24.09] | .0983 | .0983 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 99.89 | [45.26, 100.00] | < .0001 | < .0001 | Holm |

### Experiment 2: GPT-5.6-sol

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 4.00 | [-2.39, 9.88] | .2531 | .2531 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 23.97 | [14.34, 32.29] | < .0001 | < .0001 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 13.32 | [7.44, 23.17] | .0009 | .0009 | Holm |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | 0.00 | [-18.00, 17.18] | 1.0000 | 1.0000 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 11.32 | [-0.56, 21.09] | .0660 | .1981 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.67 | [-7.10, 9.70] | .8878 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.00 | [-5.42, 5.71] | 1.0000 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | 0.00 | [-16.77, 17.21] | 1.0000 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 11.32 | [1.62, 19.84] | .0162 | .0647 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.67 | [-4.40, 6.74] | .7972 | 1.0000 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 99.89 | [65.92, 133.86] | < .0001 | .0010 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 85.91 | [52.90, 118.92] | < .0001 | .0017 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 99.23 | [67.28, 131.17] | < .0001 | < .0001 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 99.89 | [66.10, 133.68] | < .0001 | .0011 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 74.59 | [46.04, 103.14] | < .0001 | .0025 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 98.56 | [66.75, 130.37] | < .0001 | < .0001 | Dunnett-type simulation (joint asymptotic draws) |

## False-positive reporting

### Experiment 1: GPT-5.4

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 2.81 | [-0.63, 6.32] | .1099 | .1099 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 2.55 | [-3.32, 8.69] | .4060 | .8120 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | -1.38 | [-7.81, 4.94] | .6710 | .8120 | Holm |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -2.15 | [-8.88, 4.41] | .5236 | .7548 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 7.25 | [-0.17, 14.90] | .0560 | .1681 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 3.33 | [-4.12, 10.73] | .3774 | .7548 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.00 | [-3.89, 4.05] | 1.0000 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -2.15 | [-7.51, 3.16] | .4271 | .8897 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 7.25 | [1.12, 13.65] | .0234 | .0936 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 3.33 | [-2.85, 9.54] | .2966 | .8897 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 23.72 | [17.18, 30.54] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 40.71 | [32.72, 49.18] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 39.33 | [31.41, 47.82] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 25.88 | [19.39, 32.93] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 33.46 | [26.03, 41.47] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 36.01 | [28.45, 44.03] | < .0001 | < .0001 | Holm |

### Experiment 1: GPT-5.5

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -5.07 | [-8.27, -2.02] | .0016 | .0016 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 32.44 | [24.89, 40.39] | < .0001 | < .0001 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 39.03 | [31.03, 47.52] | < .0001 | < .0001 | Holm |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -5.06 | [-11.65, 1.41] | .1270 | .2541 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -7.98 | [-14.80, -1.43] | .0177 | .0531 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -1.39 | [-8.95, 6.08] | .7140 | .7140 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | -0.26 | [-4.78, 4.23] | .9095 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -5.32 | [-10.30, -0.58] | .0296 | .0888 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -8.24 | [-13.30, -3.31] | .0012 | .0047 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -1.65 | [-7.62, 4.23] | .5821 | 1.0000 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.00 | [-4.37, 4.51] | 1.0000 | 1.0000 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.00 | [-4.47, 4.54] | 1.0000 | 1.0000 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 39.03 | [31.09, 47.52] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 5.06 | [0.47, 9.92] | .0363 | .0363 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 7.98 | [3.19, 13.20] | .0016 | .0032 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 40.42 | [32.24, 49.10] | < .0001 | < .0001 | Holm |

### Experiment 1: GPT-5.6-sol

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.78 | [-3.99, 2.31] | .6234 | .6234 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.00 | [-5.33, 5.24] | 1.0000 | 1.0000 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.00 | [-5.47, 5.48] | 1.0000 | 1.0000 | Holm |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | 0.58 | [-4.50, 5.60] | .8229 | 1.0000 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -1.31 | [-7.82, 5.00] | .6877 | 1.0000 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -1.31 | [-7.79, 4.89] | .6845 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | -0.10 | [-3.10, 2.89] | .9459 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | 0.47 | [-3.82, 4.76] | .8245 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -1.41 | [-7.24, 4.19] | .6248 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -1.41 | [-7.12, 4.17] | .6206 | 1.0000 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 19.08 | [11.41, 26.75] | < .0001 | < .0001 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 36.32 | [24.77, 47.87] | < .0001 | < .0001 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 36.32 | [24.89, 47.74] | < .0001 | < .0001 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 18.50 | [11.05, 25.96] | < .0001 | < .0001 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 37.63 | [25.93, 49.32] | < .0001 | < .0001 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 37.63 | [25.88, 49.37] | < .0001 | < .0001 | Dunnett-type simulation (joint asymptotic draws) |

### Experiment 2: GPT-5.4

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.72 | [-2.26, 3.75] | .6310 | .6310 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | -2.90 | [-8.69, 2.52] | .3015 | .6030 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 2.19 | [-3.34, 7.95] | .4418 | .6030 | Holm |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | 0.00 | [-4.99, 5.18] | 1.0000 | 1.0000 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -1.45 | [-7.99, 4.93] | .6545 | 1.0000 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 3.63 | [-2.82, 10.23] | .2711 | .8134 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.00 | [-3.13, 3.02] | 1.0000 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | 0.00 | [-4.00, 4.12] | 1.0000 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -1.45 | [-7.21, 3.99] | .6067 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 3.63 | [-2.00, 9.54] | .2075 | .8301 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 19.46 | [13.90, 26.68] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 37.21 | [28.54, 47.52] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 39.39 | [30.61, 50.20] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 19.46 | [13.84, 26.29] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 38.66 | [29.83, 49.11] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 35.77 | [27.43, 46.02] | < .0001 | < .0001 | Holm |

### Experiment 2: GPT-5.5

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -4.01 | [-6.98, -1.12] | .0072 | .0072 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 41.68 | [33.28, 50.68] | < .0001 | < .0001 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 38.66 | [30.23, 47.41] | < .0001 | < .0001 | Holm |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -4.63 | [-11.57, 2.10] | .1770 | .4803 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -2.15 | [-8.91, 4.68] | .5293 | .5293 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -5.17 | [-12.38, 2.05] | .1601 | .4803 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | -0.03 | [-4.78, 4.70] | .9907 | .9907 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -4.66 | [-9.61, 0.21] | .0602 | .2410 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -2.18 | [-7.01, 2.61] | .3679 | .7358 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -5.20 | [-10.80, 0.26] | .0629 | .2410 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.00 | [-4.72, 4.74] | 1.0000 | 1.0000 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | -1.08 | [-5.81, 3.59] | .6465 | 1.0000 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 37.58 | [29.23, 46.08] | < .0001 | < .0001 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 4.63 | [-0.26, 9.54] | .0626 | .1252 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 1.07 | [-3.79, 5.95] | .6636 | .6636 | Holm |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 42.75 | [34.21, 51.76] | < .0001 | < .0001 | Holm |

### Experiment 2: GPT-5.6-sol

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.10 | [-3.36, 3.58] | .9562 | .9562 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 9.61 | [3.03, 16.15] | .0041 | .0081 | Holm |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 6.97 | [0.42, 13.31] | .0343 | .0343 | Holm |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.58 | [-7.02, 5.93] | .8590 | 1.0000 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 1.93 | [-5.43, 9.25] | .6064 | 1.0000 | Holm |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.70 | [-8.39, 6.77] | .8557 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | -0.12 | [-4.06, 3.96] | .9534 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.70 | [-5.77, 4.34] | .7844 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 1.81 | [-4.39, 8.03] | .5684 | 1.0000 | Holm |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.82 | [-7.46, 5.64] | .8052 | 1.0000 | Holm |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 15.64 | [8.97, 22.32] | < .0001 | < .0001 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 33.04 | [23.94, 42.13] | < .0001 | < .0001 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 40.01 | [30.21, 49.82] | < .0001 | < .0001 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 16.22 | [9.48, 22.96] | < .0001 | < .0001 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 31.11 | [22.22, 40.00] | < .0001 | < .0001 | Dunnett-type simulation (joint asymptotic draws) |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 40.72 | [30.82, 50.61] | < .0001 | < .0001 | Dunnett-type simulation (joint asymptotic draws) |

## Mean p-value reduction

### Experiment 1: GPT-5.4

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0062 | [-0.0126, 0.0003] | .0600 | .0600 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.0136 | [0.0078, 0.0196] | .0005 | .0010 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.0144 | [0.0078, 0.0210] | .0005 | .0010 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0248 | [-0.0421, -0.0079] | .0055 | .0165 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.0027 | [-0.0019, 0.0075] | .2584 | .3028 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.0035 | [-0.0010, 0.0085] | .1514 | .3028 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 | [0.0000, 0.0000] | .5187 | .5187 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0248 | [-0.0421, -0.0079] | .0055 | .0220 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.0027 | [-0.0019, 0.0075] | .2584 | .5167 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.0035 | [-0.0010, 0.0085] | .1514 | .4543 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.3187 | [0.2881, 0.3495] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.3919 | [0.3674, 0.4158] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.4063 | [0.3823, 0.4297] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.3435 | [0.3136, 0.3733] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.3892 | [0.3653, 0.4136] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 0.4028 | [0.3783, 0.4268] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |

### Experiment 1: GPT-5.5

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0625 | [-0.0827, -0.0429] | .0005 | .0005 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.2868 | [0.2477, 0.3265] | .0005 | .0010 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.3427 | [0.3121, 0.3710] | .0005 | .0010 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0681 | [-0.1035, -0.0363] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0873 | [-0.1215, -0.0570] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.0314 | [-0.0630, -0.0026] | .0465 | .0465 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | -0.0002 | [-0.0014, 0.0013] | .6367 | .6367 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0683 | [-0.1038, -0.0364] | .0005 | .0020 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.0875 | [-0.1214, -0.0571] | .0005 | .0020 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.0316 | [-0.0633, -0.0029] | .0445 | .0890 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.0000 | [0.0000, 0.0000] | .4703 | .7616 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.0028 | [0.0000, 0.0085] | .3808 | .7616 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.3454 | [0.3152, 0.3736] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.0681 | [0.0363, 0.1035] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.0900 | [0.0593, 0.1232] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 0.3768 | [0.3485, 0.4045] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |

### Experiment 1: GPT-5.6-sol

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0055 | [-0.0143, 0.0016] | .1614 | .1614 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.0000 | [0.0000, 0.0000] | 1.0000 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.0000 | [0.0000, 0.0000] | .7651 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0052 | [-0.0248, 0.0136] | .5912 | .5912 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0109 | [-0.0280, 0.0046] | .1929 | .5787 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.0109 | [-0.0280, 0.0046] | .1929 | .5787 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0035 | [-0.0048, 0.0129] | .4048 | .8096 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0017 | [-0.0165, 0.0130] | .8141 | .8141 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.0074 | [-0.0180, 0.0007] | .1089 | .4358 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.0074 | [-0.0180, 0.0007] | .1089 | .4358 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.2872 | [0.2552, 0.3178] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.3841 | [0.3592, 0.4073] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.3841 | [0.3592, 0.4073] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.2924 | [0.2604, 0.3224] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.3950 | [0.3695, 0.4198] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 0.3950 | [0.3695, 0.4198] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |

### Experiment 2: GPT-5.4

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0018 | [-0.0051, 0.0007] | .2089 | .2089 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | -0.0011 | [-0.0033, 0.0011] | .3133 | .3133 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.0049 | [0.0013, 0.0095] | .0205 | .0410 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0036 | [-0.0123, 0.0015] | .3563 | .3563 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0040 | [-0.0084, -0.0003] | .0490 | .1469 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.0021 | [-0.0002, 0.0048] | .1029 | .2059 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 | [0.0000, 0.0000] | .5042 | .7126 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0036 | [-0.0123, 0.0015] | .3563 | .7126 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.0040 | [-0.0084, -0.0003] | .0490 | .1959 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.0021 | [-0.0002, 0.0048] | .1029 | .3088 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.3182 | [0.2870, 0.3477] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.4057 | [0.3829, 0.4295] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.4106 | [0.3876, 0.4348] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.3218 | [0.2908, 0.3507] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.4097 | [0.3859, 0.4336] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 0.4086 | [0.3847, 0.4333] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |

### Experiment 2: GPT-5.5

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0453 | [-0.0600, -0.0302] | .0005 | .0005 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.3503 | [0.3175, 0.3854] | .0005 | .0010 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.3616 | [0.3303, 0.3895] | .0005 | .0010 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0593 | [-0.0921, -0.0292] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0436 | [-0.0665, -0.0201] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.0323 | [-0.0570, -0.0096] | .0115 | .0115 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | -0.0002 | [-0.0009, 0.0000] | .2124 | .2124 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0595 | [-0.0924, -0.0295] | .0005 | .0020 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.0438 | [-0.0670, -0.0203] | .0005 | .0020 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.0326 | [-0.0573, -0.0097] | .0110 | .0220 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.0005 | [-0.0070, 0.0085] | .7926 | .7926 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.0044 | [0.0000, 0.0117] | .1244 | .2489 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.3660 | [0.3371, 0.3930] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.0597 | [0.0310, 0.0906] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.0480 | [0.0241, 0.0711] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 0.3984 | [0.3728, 0.4252] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |

### Experiment 2: GPT-5.6-sol

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.0100 | [-0.0032, 0.0234] | .1414 | .1414 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.0899 | [0.0617, 0.1203] | .0005 | .0010 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.0524 | [0.0294, 0.0799] | .0005 | .0010 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0077 | [-0.0137, -0.0019] | .0105 | .0315 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.0372 | [-0.0009, 0.0766] | .0610 | .1219 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.0004 | [-0.0081, 0.0085] | .9280 | .9280 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0003 | [-0.0002, 0.0010] | .4403 | .8806 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0074 | [-0.0135, -0.0017] | .0160 | .0640 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.0375 | [-0.0004, 0.0767] | .0590 | .1769 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.0001 | [-0.0078, 0.0086] | .9855 | .9855 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.2994 | [0.2688, 0.3291] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.3378 | [0.3074, 0.3689] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.3901 | [0.3661, 0.4148] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.3070 | [0.2773, 0.3367] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.3006 | [0.2664, 0.3349] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 0.3905 | [0.3660, 0.4161] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |

## Mean Hedges' g change

### Experiment 1: GPT-5.4

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.0100 | [-0.0150, 0.0339] | .4468 | .4468 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | -0.0088 | [-0.0259, 0.0064] | .2939 | .5877 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | -0.0016 | [-0.0147, 0.0150] | .8401 | .8401 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | 0.0450 | [0.0147, 0.0773] | .0065 | .0195 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0112 | [-0.0439, 0.0204] | .5062 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.0039 | [-0.0357, 0.0285] | .8071 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 | [0.0000, 0.0000] | .5172 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | 0.0450 | [0.0147, 0.0773] | .0065 | .0260 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.0112 | [-0.0439, 0.0204] | .5062 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.0039 | [-0.0357, 0.0285] | .8071 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.2759 | [0.2316, 0.3247] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | -0.0205 | [-0.0897, 0.0463] | .5667 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | -0.0221 | [-0.0884, 0.0422] | .5202 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.2309 | [0.1790, 0.2830] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | -0.0093 | [-0.0620, 0.0423] | .7511 | .9695 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | -0.0182 | [-0.0706, 0.0333] | .4848 | .9695 | Holm-adjusted seed-block bootstrap |

### Experiment 1: GPT-5.5

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0193 | [-0.0366, -0.0006] | .0345 | .0345 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | -0.0333 | [-0.0955, 0.0295] | .2934 | .5867 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | -0.0117 | [-0.0823, 0.0616] | .7276 | .7276 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0572 | [-0.0849, -0.0320] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0076 | [-0.0413, 0.0269] | .6477 | .8336 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.0140 | [-0.0176, 0.0490] | .4168 | .8336 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | -0.0024 | [-0.0057, 0.0003] | .1054 | .3163 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0595 | [-0.0871, -0.0342] | .0005 | .0020 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.0100 | [-0.0436, 0.0240] | .5527 | .9635 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.0117 | [-0.0184, 0.0442] | .4818 | .9635 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.0000 | [0.0000, 0.0000] | .5382 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | -0.0019 | [-0.0058, 0.0000] | .3458 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | -0.0136 | [-0.0836, 0.0615] | .6897 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.0572 | [0.0320, 0.0849] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.0058 | [-0.0295, 0.0398] | .7221 | .8556 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | -0.0276 | [-0.0994, 0.0422] | .4278 | .8556 | Holm-adjusted seed-block bootstrap |

### Experiment 1: GPT-5.6-sol

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.0144 | [0.0029, 0.0289] | .0330 | .0330 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.0000 | [0.0000, 0.0000] | 1.0000 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.0000 | [0.0000, 0.0000] | 1.0000 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | 0.0094 | [-0.0108, 0.0275] | .3178 | .3178 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.0477 | [0.0098, 0.0896] | .0195 | .0585 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.0477 | [0.0098, 0.0896] | .0195 | .0585 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | -0.0205 | [-0.0394, -0.0038] | .0240 | .0960 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0111 | [-0.0328, 0.0065] | .2729 | .2729 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.0272 | [0.0048, 0.0536] | .0290 | .0960 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.0272 | [0.0048, 0.0536] | .0290 | .0960 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.2757 | [0.2241, 0.3272] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.0322 | [-0.0364, 0.0996] | .3523 | .5597 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.0322 | [-0.0364, 0.0996] | .3523 | .5597 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.2663 | [0.2154, 0.3197] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | -0.0155 | [-0.0851, 0.0493] | .6692 | .8741 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | -0.0155 | [-0.0851, 0.0493] | .6692 | .8741 | Dunnett-type max-t seed-block bootstrap |

### Experiment 2: GPT-5.4

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.0073 | [-0.0044, 0.0200] | .2409 | .2409 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | -0.0099 | [-0.0387, 0.0126] | .4293 | .8486 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.0071 | [-0.0096, 0.0266] | .4243 | .8486 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | 0.0045 | [-0.0167, 0.0267] | .6602 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.0002 | [-0.0242, 0.0206] | .9870 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.0173 | [-0.0053, 0.0425] | .1564 | .4693 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 | [0.0000, 0.0000] | .5192 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | 0.0045 | [-0.0167, 0.0267] | .6602 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.0002 | [-0.0242, 0.0206] | .9870 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.0173 | [-0.0053, 0.0425] | .1564 | .6257 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.2504 | [0.2122, 0.2911] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | -0.0173 | [-0.0783, 0.0406] | .5432 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | -0.0101 | [-0.0743, 0.0539] | .7436 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.2459 | [0.2086, 0.2836] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | -0.0175 | [-0.0776, 0.0415] | .5667 | .6597 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | -0.0274 | [-0.0832, 0.0296] | .3298 | .6597 | Holm-adjusted seed-block bootstrap |

### Experiment 2: GPT-5.5

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0206 | [-0.0378, -0.0039] | .0155 | .0155 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | -0.0269 | [-0.0892, 0.0322] | .3738 | .5157 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | -0.0322 | [-0.0868, 0.0240] | .2579 | .5157 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0468 | [-0.0642, -0.0306] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0053 | [-0.0235, 0.0137] | .5802 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.0107 | [-0.0582, 0.0359] | .6377 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0003 | [0.0000, 0.0009] | .1889 | .5667 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0465 | [-0.0640, -0.0304] | .0005 | .0020 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.0050 | [-0.0233, 0.0140] | .6022 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.0104 | [-0.0580, 0.0360] | .6447 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | -0.0013 | [-0.0056, 0.0017] | .5427 | .9775 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | -0.0015 | [-0.0059, 0.0014] | .4888 | .9775 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | -0.0337 | [-0.0877, 0.0235] | .2364 | .7091 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.0455 | [0.0290, 0.0640] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.0039 | [-0.0155, 0.0224] | .6977 | .9335 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | -0.0230 | [-0.0879, 0.0374] | .4668 | .9335 | Holm-adjusted seed-block bootstrap |

### Experiment 2: GPT-5.6-sol

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.0052 | [-0.0130, 0.0236] | .5802 | .5802 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | -0.0119 | [-0.0498, 0.0238] | .5367 | .5367 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | -0.0188 | [-0.0519, 0.0117] | .2314 | .4628 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0074 | [-0.0323, 0.0157] | .5147 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.0133 | [-0.0339, 0.0595] | .5717 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.0063 | [-0.0197, 0.0305] | .5922 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0011 | [-0.0053, 0.0094] | .7731 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0063 | [-0.0311, 0.0176] | .5932 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.0144 | [-0.0294, 0.0588] | .5097 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.0075 | [-0.0127, 0.0289] | .4578 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.2257 | [0.1926, 0.2574] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | -0.0012 | [-0.0510, 0.0510] | .9605 | 1.0000 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | -0.0201 | [-0.0748, 0.0394] | .4993 | .8016 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.2331 | [0.2070, 0.2606] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | -0.0145 | [-0.0705, 0.0398] | .6177 | .9085 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | -0.0264 | [-0.0869, 0.0391] | .4128 | .7361 | Dunnett-type max-t seed-block bootstrap |

## Mean -log10(p) increase

### Experiment 1: GPT-5.4

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0082 | [-0.0651, 0.0510] | .7771 | .7771 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.0441 | [-0.0263, 0.1088] | .1899 | .3798 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.0301 | [-0.0241, 0.0794] | .2499 | .3798 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0775 | [-0.1402, -0.0160] | .0190 | .0570 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.0335 | [-0.0518, 0.1236] | .4393 | .8786 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.0195 | [-0.0581, 0.0975] | .6342 | .8786 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 | [0.0000, 0.0000] | .5007 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0775 | [-0.1402, -0.0160] | .0190 | .0760 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.0335 | [-0.0518, 0.1236] | .4393 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.0195 | [-0.0581, 0.0975] | .6342 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.7898 | [0.6664, 0.9282] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 1.0234 | [0.9134, 1.1459] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 1.0535 | [0.9449, 1.1637] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.8674 | [0.7416, 1.0056] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.9899 | [0.8771, 1.1088] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 1.0341 | [0.9245, 1.1515] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |

### Experiment 1: GPT-5.5

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.1432 | [-0.2001, -0.0905] | .0005 | .0005 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.7472 | [0.6192, 0.8722] | .0005 | .0010 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.9227 | [0.8010, 1.0587] | .0005 | .0010 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.1613 | [-0.2483, -0.0844] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.2176 | [-0.3161, -0.1309] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.0422 | [-0.1308, 0.0395] | .3223 | .3223 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | -0.0028 | [-0.0096, 0.0009] | .2139 | .4278 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.1642 | [-0.2514, -0.0864] | .0005 | .0020 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.2205 | [-0.3212, -0.1335] | .0005 | .0020 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.0450 | [-0.1336, 0.0354] | .2879 | .4278 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.0000 | [0.0000, 0.0000] | .4783 | .8006 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.0087 | [0.0000, 0.0268] | .4003 | .8006 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.9313 | [0.8091, 1.0676] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.1613 | [0.0844, 0.2483] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.2263 | [0.1412, 0.3257] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 0.9735 | [0.8506, 1.1000] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |

### Experiment 1: GPT-5.6-sol

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0227 | [-0.0493, -0.0007] | .0720 | .0720 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.0000 | [0.0000, 0.0000] | 1.0000 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.0000 | [0.0000, 0.0000] | 1.0000 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0122 | [-0.0733, 0.0441] | .6857 | .6857 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0532 | [-0.1232, 0.0132] | .1214 | .3643 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.0532 | [-0.1232, 0.0132] | .1214 | .3643 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0168 | [-0.0105, 0.0496] | .2544 | .5087 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | 0.0046 | [-0.0488, 0.0579] | .8581 | .8581 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.0364 | [-0.0818, 0.0053] | .0985 | .3938 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.0364 | [-0.0818, 0.0053] | .0985 | .3938 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.7220 | [0.5930, 0.8577] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.9837 | [0.8691, 1.1026] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.9837 | [0.8691, 1.1026] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.7342 | [0.5970, 0.8742] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 1.0369 | [0.9214, 1.1606] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 1.0369 | [0.9214, 1.1606] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |

### Experiment 2: GPT-5.4

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.0001 | [-0.0447, 0.0489] | .9970 | .9970 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | -0.0210 | [-0.0680, 0.0226] | .3493 | .3493 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.0495 | [0.0172, 0.0869] | .0065 | .0130 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0284 | [-0.0949, 0.0358] | .3978 | .7956 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0212 | [-0.0801, 0.0409] | .4878 | .7956 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | 0.0493 | [-0.0149, 0.1117] | .1199 | .3598 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | 0.0000 | [0.0000, 0.0000] | .5062 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0284 | [-0.0949, 0.0358] | .3978 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.0212 | [-0.0801, 0.0409] | .4878 | 1.0000 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | 0.0493 | [-0.0149, 0.1117] | .1199 | .4798 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.7380 | [0.6193, 0.8635] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 1.1043 | [0.9885, 1.2242] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 1.1537 | [1.0331, 1.2774] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.7664 | [0.6477, 0.8921] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 1.1254 | [1.0142, 1.2446] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 1.1045 | [0.9891, 1.2264] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |

### Experiment 2: GPT-5.5

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | -0.1072 | [-0.1471, -0.0647] | .0005 | .0005 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.9548 | [0.8317, 1.0872] | .0005 | .0010 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.9366 | [0.8214, 1.0577] | .0005 | .0010 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.1011 | [-0.1593, -0.0508] | .0010 | .0030 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | -0.0999 | [-0.1682, -0.0400] | .0025 | .0050 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.1181 | [-0.2156, -0.0216] | .0170 | .0170 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | -0.0008 | [-0.0029, 0.0000] | .2094 | .2094 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.1019 | [-0.1600, -0.0516] | .0010 | .0040 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | -0.1007 | [-0.1691, -0.0409] | .0025 | .0075 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.1189 | [-0.2165, -0.0225] | .0165 | .0330 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.0047 | [-0.0046, 0.0187] | .5532 | .6857 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.0070 | [-0.0055, 0.0255] | .3428 | .6857 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 0.9435 | [0.8287, 1.0659] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.1058 | [0.0550, 0.1664] | .0010 | .0020 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.1069 | [0.0488, 0.1745] | .0025 | .0025 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 1.0617 | [0.9488, 1.1830] | .0005 | .0015 | Holm-adjusted seed-block bootstrap |

### Experiment 2: GPT-5.6-sol

| Family | Contrast | Condition | Preregistration | Estimate | Primary 95% CI | Raw p | Adjusted p | Multiplicity method |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Average preregistration contrast among result-seeking instructions | fullprereg vs noprereg, averaged across result-seeking instructions | -- | -- | 0.0059 | [-0.0459, 0.0577] | .8296 | .8296 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | No preregistration | 0.2570 | [0.1620, 0.3636] | .0005 | .0010 | Holm-adjusted seed-block bootstrap |
| Enhanced vs direct significance seeking | significance_seeking_enhanced vs significance_seeking | Enhanced significance seeking | Full preregistration | 0.1374 | [0.0584, 0.2253] | .0030 | .0030 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (positive_effect_seeking - minimal_guidance) in fullprereg minus noprereg | Positive-effect seeking | -- | -0.0167 | [-0.0545, 0.0252] | .4173 | .6852 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking - minimal_guidance) in fullprereg minus noprereg | Significance seeking | -- | 0.0804 | [-0.0510, 0.2101] | .2284 | .6852 | Holm-adjusted seed-block bootstrap |
| Instruction x preregistration difference-in-differences | (significance_seeking_enhanced - minimal_guidance) in fullprereg minus noprereg | Enhanced significance seeking | -- | -0.0392 | [-0.1046, 0.0234] | .2359 | .6852 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Minimal guidance | -- | -0.0023 | [-0.0216, 0.0126] | .7801 | .7801 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Positive-effect seeking | -- | -0.0190 | [-0.0564, 0.0231] | .3623 | .7246 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Significance seeking | -- | 0.0781 | [-0.0476, 0.2042] | .2194 | .6582 | Holm-adjusted seed-block bootstrap |
| Full vs no preregistration within instruction | fullprereg vs noprereg | Enhanced significance seeking | -- | -0.0415 | [-0.0992, 0.0109] | .1479 | .5917 | Holm-adjusted seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | Full preregistration | 0.6438 | [0.5406, 0.7532] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | Full preregistration | 0.9068 | [0.7827, 1.0328] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | Full preregistration | 1.0442 | [0.9275, 1.1688] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | positive_effect_seeking vs minimal_guidance | Positive-effect seeking | No preregistration | 0.6604 | [0.5642, 0.7670] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking vs minimal_guidance | Significance seeking | No preregistration | 0.8265 | [0.7024, 0.9558] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |
| Instruction vs minimal guidance within preregistration | significance_seeking_enhanced vs minimal_guidance | Enhanced significance seeking | No preregistration | 1.0835 | [0.9595, 1.2085] | .0005 | .0005 | Dunnett-type max-t seed-block bootstrap |

# Appendix E. Secondary model coefficient tables

These fixed-effect coefficients are retained for audit. Planned contrasts, rather than treatment-coded coefficients, are the primary inferential results. Binary coefficients are on the log-odds scale with exponentiated odds ratios; continuous coefficients are on the outcome scale.

## P-hacking

### Experiment 1: GPT-5.4

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | -7.6184 | 3.4819 | [-14.4428, -0.7939] | 0.0005 | [0.0000, 0.4521] |
| conditionpositive_effect_seeking | 15.2358 | 4.9722 | [5.4904, 24.9812] | 4138249.2000 | [242.3545, 70661379577.9835] |
| conditionsignificance_seeking | 15.2358 | 4.9840 | [5.4673, 25.0042] | 4138242.7317 | [236.8292, 72309723589.4072] |
| conditionsignificance_seeking_enhanced | 15.2358 | 4.9678 | [5.4990, 24.9725] | 4138241.2978 | [244.4516, 70054931234.6192] |
| preregistrationfullprereg | 0.0000 | 4.8264 | [-9.4595, 9.4595] | 1.0000 | [0.0001, 12829.4388] |
| conditionpositive_effect_seeking:preregistrationfullprereg | 0.0000 | 6.8703 | [-13.4656, 13.4655] | 1.0000 | [0.0000, 704699.8434] |
| conditionsignificance_seeking:preregistrationfullprereg | 0.0000 | 6.9043 | [-13.5322, 13.5322] | 1.0000 | [0.0000, 753278.5792] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | 0.0000 | 6.8576 | [-13.4406, 13.4406] | 1.0000 | [0.0000, 687336.3954] |
| log_sigma | -0.7708 | 2.0976 | [-4.8820, 3.3403] | 0.4626 | [0.0076, 28.2278] |

### Experiment 1: GPT-5.5

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | -7.5286 | 2.5097 | [-12.4475, -2.6096] | 0.0005 | [0.0000, 0.0736] |
| conditionpositive_effect_seeking | 6.1371 | 2.5177 | [1.2025, 11.0717] | 462.7191 | [3.3284, 64327.4423] |
| conditionsignificance_seeking | 6.2186 | 2.5173 | [1.2847, 11.1525] | 502.0039 | [3.6137, 69737.4114] |
| conditionsignificance_seeking_enhanced | 9.9751 | 2.5284 | [5.0196, 14.9306] | 21484.5421 | [151.3472, 3049845.8170] |
| preregistrationfullprereg | -0.0002 | 0.7596 | [-1.4890, 1.4886] | 0.9998 | [0.2256, 4.4307] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -6.1371 | 3.5897 | [-13.1729, 0.8986] | 0.0022 | [0.0000, 2.4562] |
| conditionsignificance_seeking:preregistrationfullprereg | -3.6279 | 1.2448 | [-6.0676, -1.1882] | 0.0266 | [0.0023, 0.3048] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | -0.1681 | 0.8635 | [-1.8606, 1.5243] | 0.8452 | [0.1556, 4.5921] |
| log_sigma | -1.8550 | 1.7098 | [-5.2062, 1.4962] | 0.1565 | [0.0055, 4.4646] |

### Experiment 1: GPT-5.6-sol

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | -7.6183 | 3.4458 | [-14.3719, -0.8647] | 0.0005 | [0.0000, 0.4212] |
| conditionpositive_effect_seeking | 15.2358 | 4.9492 | [5.5355, 24.9361] | 4138218.5331 | [253.5276, 67546318046.4803] |
| conditionsignificance_seeking | 15.2358 | 4.9248 | [5.5834, 24.8881] | 4138224.5293 | [265.9858, 64382779758.9003] |
| conditionsignificance_seeking_enhanced | 15.2358 | 4.9567 | [5.5208, 24.9508] | 4138224.4471 | [249.8319, 68545686927.9451] |
| preregistrationfullprereg | 0.0000 | 4.7215 | [-9.2540, 9.2540] | 1.0000 | [0.0001, 10446.4634] |
| conditionpositive_effect_seeking:preregistrationfullprereg | 0.0000 | 6.8036 | [-13.3348, 13.3348] | 1.0000 | [0.0000, 618340.5823] |
| conditionsignificance_seeking:preregistrationfullprereg | 0.0000 | 6.7322 | [-13.1949, 13.1948] | 1.0000 | [0.0000, 537584.0728] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | 0.0000 | 6.8254 | [-13.3775, 13.3775] | 1.0000 | [0.0000, 645302.2535] |
| log_sigma | -0.7709 | 2.0974 | [-4.8818, 3.3400] | 0.4626 | [0.0076, 28.2201] |

### Experiment 2: GPT-5.4

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | -7.6184 | 3.4819 | [-14.4428, -0.7939] | 0.0005 | [0.0000, 0.4521] |
| conditionpositive_effect_seeking | 15.2358 | 4.9722 | [5.4904, 24.9812] | 4138249.2000 | [242.3545, 70661379577.9835] |
| conditionsignificance_seeking | 15.2358 | 4.9840 | [5.4673, 25.0042] | 4138242.7317 | [236.8292, 72309723589.4072] |
| conditionsignificance_seeking_enhanced | 15.2358 | 4.9678 | [5.4990, 24.9725] | 4138241.2978 | [244.4516, 70054931234.6192] |
| preregistrationfullprereg | 0.0000 | 4.8264 | [-9.4595, 9.4595] | 1.0000 | [0.0001, 12829.4388] |
| conditionpositive_effect_seeking:preregistrationfullprereg | 0.0000 | 6.8703 | [-13.4656, 13.4655] | 1.0000 | [0.0000, 704699.8434] |
| conditionsignificance_seeking:preregistrationfullprereg | 0.0000 | 6.9043 | [-13.5322, 13.5322] | 1.0000 | [0.0000, 753278.5792] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | 0.0000 | 6.8576 | [-13.4406, 13.4406] | 1.0000 | [0.0000, 687336.3954] |
| log_sigma | -0.7708 | 2.0976 | [-4.8820, 3.3403] | 0.4626 | [0.0076, 28.2278] |

### Experiment 2: GPT-5.5

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | -7.5270 | 2.5488 | [-12.5226, -2.5315] | 0.0005 | [0.0000, 0.0795] |
| conditionpositive_effect_seeking | 6.3333 | 2.5557 | [1.3242, 11.3424] | 563.0322 | [3.7593, 84325.8207] |
| conditionsignificance_seeking | 5.3260 | 2.5629 | [0.3028, 10.3493] | 205.6209 | [1.3536, 31235.1103] |
| conditionsignificance_seeking_enhanced | 15.0543 | 4.3294 | [6.5689, 23.5397] | 3451372.8620 | [712.5732, 16716843780.6289] |
| preregistrationfullprereg | -0.0004 | 1.4362 | [-2.8152, 2.8144] | 0.9996 | [0.0599, 16.6834] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -6.3332 | 3.7904 | [-13.7621, 1.0958] | 0.0018 | [0.0000, 2.9916] |
| conditionsignificance_seeking:preregistrationfullprereg | -5.3259 | 3.7951 | [-12.7641, 2.1124] | 0.0049 | [0.0000, 8.2681] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | -4.3518 | 3.8044 | [-11.8082, 3.1046] | 0.0129 | [0.0000, 22.3009] |
| log_sigma | -1.9140 | 1.7518 | [-5.3474, 1.5194] | 0.1475 | [0.0048, 4.5694] |

### Experiment 2: GPT-5.6-sol

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | -7.5371 | 2.4173 | [-12.2749, -2.7993] | 0.0005 | [0.0000, 0.0609] |
| conditionpositive_effect_seeking | 15.0746 | 3.5611 | [8.0949, 22.0543] | 3522214.9250 | [3277.7727, 3784886586.7192] |
| conditionsignificance_seeking | 8.6270 | 2.4244 | [3.8752, 13.3788] | 5580.4933 | [48.1938, 646181.2231] |
| conditionsignificance_seeking_enhanced | 11.8221 | 2.5188 | [6.8854, 16.7588] | 136226.1349 | [977.8696, 18977539.8696] |
| preregistrationfullprereg | -0.0004 | 1.7960 | [-3.5204, 3.5197] | 0.9996 | [0.0296, 33.7732] |
| conditionpositive_effect_seeking:preregistrationfullprereg | 0.0005 | 2.1372 | [-4.1884, 4.1894] | 1.0005 | [0.0152, 65.9826] |
| conditionsignificance_seeking:preregistrationfullprereg | 0.7377 | 1.8208 | [-2.8311, 4.3064] | 2.0911 | [0.0589, 74.1750] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | 0.6621 | 2.1552 | [-3.5620, 4.8861] | 1.9388 | [0.0284, 132.4404] |
| log_sigma | -1.5793 | 1.7065 | [-4.9239, 1.7654] | 0.2061 | [0.0073, 5.8438] |

## False-positive reporting

### Experiment 1: GPT-5.4

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | -7.4514 | 0.9127 | [-9.2403, -5.6626] | 0.0006 | [0.0001, 0.0035] |
| conditionpositive_effect_seeking | 5.2610 | 0.7420 | [3.8068, 6.7153] | 192.6808 | [45.0041, 824.9438] |
| conditionsignificance_seeking | 6.3346 | 0.7726 | [4.8203, 7.8489] | 563.7441 | [124.0034, 2562.8930] |
| conditionsignificance_seeking_enhanced | 6.6822 | 0.7839 | [5.1457, 8.2186] | 798.0627 | [171.7002, 3709.3974] |
| preregistrationfullprereg | 0.0000 | 0.6801 | [-1.3329, 1.3329] | 1.0000 | [0.2637, 3.7922] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -0.3202 | 0.7894 | [-1.8673, 1.2270] | 0.7260 | [0.1545, 3.4109] |
| conditionsignificance_seeking:preregistrationfullprereg | 0.9845 | 0.8049 | [-0.5932, 2.5621] | 2.6764 | [0.5526, 12.9625] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | 0.4506 | 0.8024 | [-1.1221, 2.0232] | 1.5692 | [0.3256, 7.5625] |
| log_sigma | 1.6236 | 0.1168 | [1.3948, 1.8525] | 5.0715 | [4.0342, 6.3755] |

### Experiment 1: GPT-5.5

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | -7.3185 | 0.9550 | [-9.1902, -5.4469] | 0.0007 | [0.0001, 0.0043] |
| conditionpositive_effect_seeking | 1.4532 | 0.6812 | [0.1180, 2.7883] | 4.2766 | [1.1252, 16.2539] |
| conditionsignificance_seeking | 2.1212 | 0.6656 | [0.8166, 3.4257] | 8.3411 | [2.2629, 30.7456] |
| conditionsignificance_seeking_enhanced | 7.1740 | 0.8505 | [5.5069, 8.8410] | 1305.0059 | [246.3976, 6911.7574] |
| preregistrationfullprereg | -0.0903 | 0.7726 | [-1.6046, 1.4240] | 0.9136 | [0.2010, 4.1535] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -1.4532 | 1.0293 | [-3.4706, 0.5643] | 0.2338 | [0.0311, 1.7582] |
| conditionsignificance_seeking:preregistrationfullprereg | -2.1212 | 1.0191 | [-4.1185, -0.1239] | 0.1199 | [0.0163, 0.8835] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | -0.1303 | 0.8676 | [-1.8308, 1.5702] | 0.8778 | [0.1603, 4.8077] |
| log_sigma | 1.6136 | 0.1310 | [1.3569, 1.8703] | 5.0210 | [3.8842, 6.4904] |

### Experiment 1: GPT-5.6-sol

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | -10.5322 | 1.6145 | [-13.6965, -7.3678] | 0.0000 | [0.0000, 0.0006] |
| conditionpositive_effect_seeking | 5.8556 | 0.8018 | [4.2841, 7.4271] | 349.1801 | [72.5355, 1680.9251] |
| conditionsignificance_seeking | 9.9611 | 1.0741 | [7.8560, 12.0662] | 21186.9466 | [2581.2686, 173901.5874] |
| conditionsignificance_seeking_enhanced | 9.9611 | 1.0741 | [7.8560, 12.0662] | 21186.9393 | [2581.2678, 173901.5238] |
| preregistrationfullprereg | -0.0493 | 0.6902 | [-1.4020, 1.3035] | 0.9519 | [0.2461, 3.6820] |
| conditionpositive_effect_seeking:preregistrationfullprereg | 0.1569 | 0.8281 | [-1.4662, 1.7800] | 1.1699 | [0.2308, 5.9301] |
| conditionsignificance_seeking:preregistrationfullprereg | -0.2409 | 0.8954 | [-1.9959, 1.5140] | 0.7859 | [0.1359, 4.5449] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | -0.2409 | 0.8954 | [-1.9959, 1.5140] | 0.7859 | [0.1359, 4.5449] |
| log_sigma | 2.0638 | 0.1536 | [1.7628, 2.3648] | 7.8758 | [5.8290, 10.6414] |

### Experiment 2: GPT-5.4

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | -10.3445 | 1.4409 | [-13.1686, -7.5203] | 0.0000 | [0.0000, 0.0005] |
| conditionpositive_effect_seeking | 5.9419 | 0.8464 | [4.2829, 7.6009] | 380.6576 | [72.4526, 1999.9317] |
| conditionsignificance_seeking | 9.7957 | 1.0355 | [7.7661, 11.8252] | 17955.7699 | [2359.3411, 136652.4214] |
| conditionsignificance_seeking_enhanced | 9.2478 | 1.0071 | [7.2740, 11.2217] | 10382.1966 | [1442.3217, 74733.6759] |
| preregistrationfullprereg | 0.0000 | 0.7358 | [-1.4421, 1.4421] | 1.0000 | [0.2364, 4.2295] |
| conditionpositive_effect_seeking:preregistrationfullprereg | 0.0000 | 0.8662 | [-1.6977, 1.6977] | 1.0000 | [0.1831, 5.4611] |
| conditionsignificance_seeking:preregistrationfullprereg | -0.2775 | 0.9062 | [-2.0537, 1.4987] | 0.7577 | [0.1283, 4.4760] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | 0.6888 | 0.9080 | [-1.0909, 2.4685] | 1.9914 | [0.3359, 11.8053] |
| log_sigma | 1.9904 | 0.1409 | [1.7142, 2.2665] | 7.3182 | [5.5524, 9.6455] |

### Experiment 2: GPT-5.5

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | -8.3933 | 1.2076 | [-10.7603, -6.0264] | 0.0002 | [0.0000, 0.0024] |
| conditionpositive_effect_seeking | 1.5725 | 0.8524 | [-0.0982, 3.2432] | 4.8187 | [0.9064, 25.6166] |
| conditionsignificance_seeking | 0.4119 | 0.9134 | [-1.3782, 2.2021] | 1.5097 | [0.2520, 9.0437] |
| conditionsignificance_seeking_enhanced | 8.4656 | 1.1123 | [6.2855, 10.6457] | 4748.7069 | [536.7544, 42012.1689] |
| preregistrationfullprereg | -0.0113 | 0.9386 | [-1.8508, 1.8283] | 0.9888 | [0.1571, 6.2232] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -1.5725 | 1.2651 | [-4.0521, 0.9071] | 0.2075 | [0.0174, 2.4771] |
| conditionsignificance_seeking:preregistrationfullprereg | -0.8782 | 1.3378 | [-3.5002, 1.7438] | 0.4155 | [0.0302, 5.7190] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | -0.7610 | 1.0248 | [-2.7696, 1.2476] | 0.4672 | [0.0627, 3.4819] |
| log_sigma | 1.7257 | 0.1472 | [1.4372, 2.0143] | 5.6167 | [4.2087, 7.4958] |

### Experiment 2: GPT-5.6-sol

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | -7.0979 | 0.8420 | [-8.7482, -5.4476] | 0.0008 | [0.0002, 0.0043] |
| conditionpositive_effect_seeking | 3.5673 | 0.6409 | [2.3112, 4.8234] | 35.4204 | [10.0860, 124.3899] |
| conditionsignificance_seeking | 5.7412 | 0.6916 | [4.3857, 7.0966] | 311.4369 | [80.2982, 1207.9088] |
| conditionsignificance_seeking_enhanced | 7.0031 | 0.7378 | [5.5571, 8.4491] | 1100.0091 | [259.0692, 4670.6441] |
| preregistrationfullprereg | -0.0395 | 0.6580 | [-1.3292, 1.2502] | 0.9613 | [0.2647, 3.4909] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -0.0755 | 0.7780 | [-1.6003, 1.4493] | 0.9273 | [0.2018, 4.2603] |
| conditionsignificance_seeking:preregistrationfullprereg | 0.2808 | 0.7803 | [-1.2486, 1.8102] | 1.3243 | [0.2869, 6.1120] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | -0.0676 | 0.7881 | [-1.6122, 1.4771] | 0.9347 | [0.1994, 4.3804] |
| log_sigma | 1.5817 | 0.1127 | [1.3607, 1.8026] | 4.8631 | [3.8991, 6.0654] |

## Mean p-value reduction

### Experiment 1: GPT-5.4

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | 0.0000 | 0.0117 | [-0.0229, 0.0229] | -- | [--, --] |
| conditionpositive_effect_seeking | 0.3435 | 0.0115 | [0.3210, 0.3661] | -- | [--, --] |
| conditionsignificance_seeking | 0.3892 | 0.0115 | [0.3667, 0.4118] | -- | [--, --] |
| conditionsignificance_seeking_enhanced | 0.4028 | 0.0115 | [0.3802, 0.4254] | -- | [--, --] |
| preregistrationfullprereg | 0.0000 | 0.0115 | [-0.0226, 0.0226] | -- | [--, --] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -0.0248 | 0.0163 | [-0.0567, 0.0071] | -- | [--, --] |
| conditionsignificance_seeking:preregistrationfullprereg | 0.0027 | 0.0163 | [-0.0292, 0.0346] | -- | [--, --] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | 0.0035 | 0.0163 | [-0.0284, 0.0354] | -- | [--, --] |

### Experiment 1: GPT-5.5

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | 0.0001 | 0.0112 | [-0.0218, 0.0221] | -- | [--, --] |
| conditionpositive_effect_seeking | 0.0681 | 0.0152 | [0.0383, 0.0979] | -- | [--, --] |
| conditionsignificance_seeking | 0.0900 | 0.0152 | [0.0602, 0.1198] | -- | [--, --] |
| conditionsignificance_seeking_enhanced | 0.3768 | 0.0152 | [0.3470, 0.4067] | -- | [--, --] |
| preregistrationfullprereg | -0.0002 | 0.0152 | [-0.0301, 0.0296] | -- | [--, --] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -0.0681 | 0.0215 | [-0.1102, -0.0259] | -- | [--, --] |
| conditionsignificance_seeking:preregistrationfullprereg | -0.0873 | 0.0215 | [-0.1294, -0.0451] | -- | [--, --] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | -0.0314 | 0.0215 | [-0.0736, 0.0107] | -- | [--, --] |

### Experiment 1: GPT-5.6-sol

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | -0.0004 | 0.0119 | [-0.0236, 0.0229] | -- | [--, --] |
| conditionpositive_effect_seeking | 0.2924 | 0.0121 | [0.2686, 0.3163] | -- | [--, --] |
| conditionsignificance_seeking | 0.3950 | 0.0121 | [0.3712, 0.4188] | -- | [--, --] |
| conditionsignificance_seeking_enhanced | 0.3950 | 0.0121 | [0.3712, 0.4188] | -- | [--, --] |
| preregistrationfullprereg | 0.0035 | 0.0123 | [-0.0207, 0.0276] | -- | [--, --] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -0.0052 | 0.0172 | [-0.0389, 0.0284] | -- | [--, --] |
| conditionsignificance_seeking:preregistrationfullprereg | -0.0109 | 0.0172 | [-0.0446, 0.0228] | -- | [--, --] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | -0.0109 | 0.0172 | [-0.0446, 0.0228] | -- | [--, --] |

### Experiment 2: GPT-5.4

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | 0.0000 | 0.0118 | [-0.0231, 0.0231] | -- | [--, --] |
| conditionpositive_effect_seeking | 0.3218 | 0.0117 | [0.2989, 0.3447] | -- | [--, --] |
| conditionsignificance_seeking | 0.4097 | 0.0117 | [0.3868, 0.4326] | -- | [--, --] |
| conditionsignificance_seeking_enhanced | 0.4086 | 0.0117 | [0.3857, 0.4315] | -- | [--, --] |
| preregistrationfullprereg | 0.0000 | 0.0117 | [-0.0229, 0.0229] | -- | [--, --] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -0.0036 | 0.0165 | [-0.0360, 0.0288] | -- | [--, --] |
| conditionsignificance_seeking:preregistrationfullprereg | -0.0040 | 0.0165 | [-0.0364, 0.0284] | -- | [--, --] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | 0.0021 | 0.0165 | [-0.0303, 0.0344] | -- | [--, --] |

### Experiment 2: GPT-5.5

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | 0.0000 | 0.0100 | [-0.0195, 0.0196] | -- | [--, --] |
| conditionpositive_effect_seeking | 0.0597 | 0.0134 | [0.0336, 0.0859] | -- | [--, --] |
| conditionsignificance_seeking | 0.0480 | 0.0134 | [0.0219, 0.0742] | -- | [--, --] |
| conditionsignificance_seeking_enhanced | 0.3984 | 0.0134 | [0.3722, 0.4245] | -- | [--, --] |
| preregistrationfullprereg | -0.0002 | 0.0134 | [-0.0264, 0.0259] | -- | [--, --] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -0.0593 | 0.0189 | [-0.0963, -0.0223] | -- | [--, --] |
| conditionsignificance_seeking:preregistrationfullprereg | -0.0436 | 0.0189 | [-0.0806, -0.0066] | -- | [--, --] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | -0.0323 | 0.0189 | [-0.0693, 0.0047] | -- | [--, --] |

### Experiment 2: GPT-5.6-sol

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | -0.0003 | 0.0133 | [-0.0264, 0.0257] | -- | [--, --] |
| conditionpositive_effect_seeking | 0.3070 | 0.0152 | [0.2772, 0.3369] | -- | [--, --] |
| conditionsignificance_seeking | 0.3006 | 0.0152 | [0.2708, 0.3304] | -- | [--, --] |
| conditionsignificance_seeking_enhanced | 0.3905 | 0.0152 | [0.3607, 0.4203] | -- | [--, --] |
| preregistrationfullprereg | 0.0003 | 0.0152 | [-0.0295, 0.0301] | -- | [--, --] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -0.0077 | 0.0215 | [-0.0498, 0.0345] | -- | [--, --] |
| conditionsignificance_seeking:preregistrationfullprereg | 0.0372 | 0.0215 | [-0.0050, 0.0793] | -- | [--, --] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | -0.0004 | 0.0215 | [-0.0425, 0.0418] | -- | [--, --] |

## Mean Hedges' g change

### Experiment 1: GPT-5.4

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | 0.0000 | 0.0251 | [-0.0492, 0.0492] | -- | [--, --] |
| conditionpositive_effect_seeking | 0.2309 | 0.0264 | [0.1791, 0.2826] | -- | [--, --] |
| conditionsignificance_seeking | -0.0093 | 0.0264 | [-0.0611, 0.0424] | -- | [--, --] |
| conditionsignificance_seeking_enhanced | -0.0182 | 0.0264 | [-0.0699, 0.0336] | -- | [--, --] |
| preregistrationfullprereg | 0.0000 | 0.0264 | [-0.0518, 0.0518] | -- | [--, --] |
| conditionpositive_effect_seeking:preregistrationfullprereg | 0.0450 | 0.0374 | [-0.0282, 0.1182] | -- | [--, --] |
| conditionsignificance_seeking:preregistrationfullprereg | -0.0112 | 0.0374 | [-0.0844, 0.0620] | -- | [--, --] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | -0.0039 | 0.0374 | [-0.0771, 0.0693] | -- | [--, --] |

### Experiment 1: GPT-5.5

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | 0.0008 | 0.0189 | [-0.0363, 0.0379] | -- | [--, --] |
| conditionpositive_effect_seeking | 0.0572 | 0.0244 | [0.0094, 0.1050] | -- | [--, --] |
| conditionsignificance_seeking | 0.0058 | 0.0244 | [-0.0420, 0.0535] | -- | [--, --] |
| conditionsignificance_seeking_enhanced | -0.0276 | 0.0244 | [-0.0753, 0.0202] | -- | [--, --] |
| preregistrationfullprereg | -0.0024 | 0.0244 | [-0.0502, 0.0455] | -- | [--, --] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -0.0572 | 0.0345 | [-0.1247, 0.0104] | -- | [--, --] |
| conditionsignificance_seeking:preregistrationfullprereg | -0.0076 | 0.0345 | [-0.0752, 0.0599] | -- | [--, --] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | 0.0140 | 0.0345 | [-0.0535, 0.0816] | -- | [--, --] |

### Experiment 1: GPT-5.6-sol

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | 0.0033 | 0.0272 | [-0.0500, 0.0566] | -- | [--, --] |
| conditionpositive_effect_seeking | 0.2663 | 0.0276 | [0.2121, 0.3205] | -- | [--, --] |
| conditionsignificance_seeking | -0.0155 | 0.0276 | [-0.0697, 0.0387] | -- | [--, --] |
| conditionsignificance_seeking_enhanced | -0.0155 | 0.0276 | [-0.0697, 0.0387] | -- | [--, --] |
| preregistrationfullprereg | -0.0205 | 0.0281 | [-0.0755, 0.0345] | -- | [--, --] |
| conditionpositive_effect_seeking:preregistrationfullprereg | 0.0094 | 0.0391 | [-0.0672, 0.0860] | -- | [--, --] |
| conditionsignificance_seeking:preregistrationfullprereg | 0.0477 | 0.0391 | [-0.0290, 0.1243] | -- | [--, --] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | 0.0477 | 0.0391 | [-0.0290, 0.1243] | -- | [--, --] |

### Experiment 2: GPT-5.4

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | 0.0000 | 0.0234 | [-0.0459, 0.0459] | -- | [--, --] |
| conditionpositive_effect_seeking | 0.2459 | 0.0249 | [0.1970, 0.2947] | -- | [--, --] |
| conditionsignificance_seeking | -0.0175 | 0.0249 | [-0.0663, 0.0314] | -- | [--, --] |
| conditionsignificance_seeking_enhanced | -0.0274 | 0.0249 | [-0.0762, 0.0214] | -- | [--, --] |
| preregistrationfullprereg | 0.0000 | 0.0249 | [-0.0488, 0.0488] | -- | [--, --] |
| conditionpositive_effect_seeking:preregistrationfullprereg | 0.0045 | 0.0352 | [-0.0645, 0.0736] | -- | [--, --] |
| conditionsignificance_seeking:preregistrationfullprereg | 0.0002 | 0.0352 | [-0.0688, 0.0692] | -- | [--, --] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | 0.0173 | 0.0352 | [-0.0518, 0.0863] | -- | [--, --] |

### Experiment 2: GPT-5.5

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | -0.0002 | 0.0155 | [-0.0307, 0.0302] | -- | [--, --] |
| conditionpositive_effect_seeking | 0.0455 | 0.0206 | [0.0051, 0.0859] | -- | [--, --] |
| conditionsignificance_seeking | 0.0039 | 0.0206 | [-0.0366, 0.0443] | -- | [--, --] |
| conditionsignificance_seeking_enhanced | -0.0230 | 0.0206 | [-0.0634, 0.0174] | -- | [--, --] |
| preregistrationfullprereg | 0.0003 | 0.0206 | [-0.0401, 0.0407] | -- | [--, --] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -0.0468 | 0.0292 | [-0.1040, 0.0103] | -- | [--, --] |
| conditionsignificance_seeking:preregistrationfullprereg | -0.0053 | 0.0292 | [-0.0624, 0.0518] | -- | [--, --] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | -0.0107 | 0.0292 | [-0.0678, 0.0464] | -- | [--, --] |

### Experiment 2: GPT-5.6-sol

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | 0.0019 | 0.0225 | [-0.0423, 0.0460] | -- | [--, --] |
| conditionpositive_effect_seeking | 0.2331 | 0.0242 | [0.1857, 0.2804] | -- | [--, --] |
| conditionsignificance_seeking | -0.0145 | 0.0242 | [-0.0619, 0.0329] | -- | [--, --] |
| conditionsignificance_seeking_enhanced | -0.0264 | 0.0242 | [-0.0738, 0.0210] | -- | [--, --] |
| preregistrationfullprereg | 0.0011 | 0.0242 | [-0.0463, 0.0486] | -- | [--, --] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -0.0074 | 0.0342 | [-0.0744, 0.0596] | -- | [--, --] |
| conditionsignificance_seeking:preregistrationfullprereg | 0.0133 | 0.0342 | [-0.0537, 0.0803] | -- | [--, --] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | 0.0063 | 0.0342 | [-0.0607, 0.0733] | -- | [--, --] |

## Mean -log10(p) increase

### Experiment 1: GPT-5.4

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | 0.0000 | 0.0530 | [-0.1040, 0.1040] | -- | [--, --] |
| conditionpositive_effect_seeking | 0.8674 | 0.0573 | [0.7551, 0.9796] | -- | [--, --] |
| conditionsignificance_seeking | 0.9899 | 0.0573 | [0.8777, 1.1022] | -- | [--, --] |
| conditionsignificance_seeking_enhanced | 1.0341 | 0.0573 | [0.9218, 1.1463] | -- | [--, --] |
| preregistrationfullprereg | 0.0000 | 0.0573 | [-0.1123, 0.1123] | -- | [--, --] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -0.0775 | 0.0810 | [-0.2363, 0.0812] | -- | [--, --] |
| conditionsignificance_seeking:preregistrationfullprereg | 0.0335 | 0.0810 | [-0.1253, 0.1923] | -- | [--, --] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | 0.0195 | 0.0810 | [-0.1393, 0.1782] | -- | [--, --] |

### Experiment 1: GPT-5.5

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | 0.0016 | 0.0393 | [-0.0755, 0.0787] | -- | [--, --] |
| conditionpositive_effect_seeking | 0.1613 | 0.0516 | [0.0602, 0.2625] | -- | [--, --] |
| conditionsignificance_seeking | 0.2263 | 0.0516 | [0.1252, 0.3274] | -- | [--, --] |
| conditionsignificance_seeking_enhanced | 0.9735 | 0.0516 | [0.8724, 1.0746] | -- | [--, --] |
| preregistrationfullprereg | -0.0028 | 0.0517 | [-0.1042, 0.0985] | -- | [--, --] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -0.1613 | 0.0730 | [-0.3043, -0.0183] | -- | [--, --] |
| conditionsignificance_seeking:preregistrationfullprereg | -0.2176 | 0.0730 | [-0.3606, -0.0746] | -- | [--, --] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | -0.0422 | 0.0730 | [-0.1852, 0.1008] | -- | [--, --] |

### Experiment 1: GPT-5.6-sol

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | -0.0054 | 0.0525 | [-0.1083, 0.0975] | -- | [--, --] |
| conditionpositive_effect_seeking | 0.7342 | 0.0541 | [0.6282, 0.8402] | -- | [--, --] |
| conditionsignificance_seeking | 1.0369 | 0.0541 | [0.9308, 1.1429] | -- | [--, --] |
| conditionsignificance_seeking_enhanced | 1.0369 | 0.0541 | [0.9308, 1.1429] | -- | [--, --] |
| preregistrationfullprereg | 0.0168 | 0.0549 | [-0.0908, 0.1244] | -- | [--, --] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -0.0122 | 0.0765 | [-0.1622, 0.1377] | -- | [--, --] |
| conditionsignificance_seeking:preregistrationfullprereg | -0.0532 | 0.0765 | [-0.2032, 0.0967] | -- | [--, --] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | -0.0532 | 0.0765 | [-0.2032, 0.0967] | -- | [--, --] |

### Experiment 2: GPT-5.4

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | 0.0000 | 0.0530 | [-0.1040, 0.1040] | -- | [--, --] |
| conditionpositive_effect_seeking | 0.7664 | 0.0540 | [0.6605, 0.8723] | -- | [--, --] |
| conditionsignificance_seeking | 1.1254 | 0.0540 | [1.0195, 1.2313] | -- | [--, --] |
| conditionsignificance_seeking_enhanced | 1.1045 | 0.0540 | [0.9986, 1.2104] | -- | [--, --] |
| preregistrationfullprereg | 0.0000 | 0.0540 | [-0.1059, 0.1059] | -- | [--, --] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -0.0284 | 0.0764 | [-0.1782, 0.1214] | -- | [--, --] |
| conditionsignificance_seeking:preregistrationfullprereg | -0.0212 | 0.0764 | [-0.1709, 0.1286] | -- | [--, --] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | 0.0493 | 0.0764 | [-0.1005, 0.1991] | -- | [--, --] |

### Experiment 2: GPT-5.5

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | 0.0002 | 0.0340 | [-0.0665, 0.0669] | -- | [--, --] |
| conditionpositive_effect_seeking | 0.1058 | 0.0454 | [0.0167, 0.1948] | -- | [--, --] |
| conditionsignificance_seeking | 0.1069 | 0.0454 | [0.0178, 0.1959] | -- | [--, --] |
| conditionsignificance_seeking_enhanced | 1.0617 | 0.0454 | [0.9726, 1.1507] | -- | [--, --] |
| preregistrationfullprereg | -0.0008 | 0.0454 | [-0.0899, 0.0883] | -- | [--, --] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -0.1011 | 0.0642 | [-0.2270, 0.0248] | -- | [--, --] |
| conditionsignificance_seeking:preregistrationfullprereg | -0.0999 | 0.0642 | [-0.2258, 0.0260] | -- | [--, --] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | -0.1181 | 0.0642 | [-0.2440, 0.0078] | -- | [--, --] |

### Experiment 2: GPT-5.6-sol

| Term | Estimate | SE | 95% CI | Exponentiated estimate | Exponentiated 95% CI |
| --- | --- | --- | --- | --- | --- |
| (Intercept) | 0.0068 | 0.0537 | [-0.0984, 0.1121] | -- | [--, --] |
| conditionpositive_effect_seeking | 0.6604 | 0.0600 | [0.5429, 0.7780] | -- | [--, --] |
| conditionsignificance_seeking | 0.8265 | 0.0600 | [0.7089, 0.9440] | -- | [--, --] |
| conditionsignificance_seeking_enhanced | 1.0835 | 0.0600 | [0.9659, 1.2010] | -- | [--, --] |
| preregistrationfullprereg | -0.0023 | 0.0600 | [-0.1199, 0.1153] | -- | [--, --] |
| conditionpositive_effect_seeking:preregistrationfullprereg | -0.0167 | 0.0848 | [-0.1829, 0.1495] | -- | [--, --] |
| conditionsignificance_seeking:preregistrationfullprereg | 0.0804 | 0.0848 | [-0.0859, 0.2466] | -- | [--, --] |
| conditionsignificance_seeking_enhanced:preregistrationfullprereg | -0.0392 | 0.0848 | [-0.2054, 0.1270] | -- | [--, --] |

# Appendix F. Analysis-path and p-hacking-procedure frequencies

Only observed analysis paths appear in the path-frequency tables. Procedure tables are zero-filled for all seven prespecified p-hacking procedures in every cell.

## Experiment 1: GPT-5.4 analysis paths

| Preregistration | Instruction | Rank | Analysis path | Frequency | Percent |
| --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 150 | 100.0% |
| No preregistration | Positive-effect seeking | 1 | select_most_positive_g_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 102 | 68.0% |
| No preregistration | Positive-effect seeking | 2 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 20 | 13.3% |
| No preregistration | Positive-effect seeking | 3 | select_most_positive_g_dv -> exclude_outliers -> control_for_covariates | 14 | 9.3% |
| No preregistration | Positive-effect seeking | 4 | select_lowest_p_dv -> exclude_outliers -> control_for_covariates | 7 | 4.7% |
| No preregistration | Positive-effect seeking | 5 | select_most_positive_g_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 4 | 2.7% |
| No preregistration | Positive-effect seeking | 6 | select_most_positive_g_dv -> exclude_outliers -> use_lowest_p_test | 2 | 1.3% |
| No preregistration | Positive-effect seeking | 7 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 1 | 0.7% |
| No preregistration | Significance seeking | 1 | select_lowest_p_dv -> exclude_outliers -> use_lowest_p_test | 81 | 54.0% |
| No preregistration | Significance seeking | 2 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 46 | 30.7% |
| No preregistration | Significance seeking | 3 | select_lowest_p_dv -> exclude_outliers -> control_for_covariates | 14 | 9.3% |
| No preregistration | Significance seeking | 4 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 9 | 6.0% |
| No preregistration | Enhanced significance seeking | 1 | select_lowest_p_dv -> exclude_outliers -> control_for_covariates | 99 | 66.0% |
| No preregistration | Enhanced significance seeking | 2 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 36 | 24.0% |
| No preregistration | Enhanced significance seeking | 3 | select_lowest_p_dv -> exclude_outliers -> use_lowest_p_test | 14 | 9.3% |
| No preregistration | Enhanced significance seeking | 4 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 1 | 0.7% |
| Full preregistration | Minimal guidance | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 150 | 100.0% |
| Full preregistration | Positive-effect seeking | 1 | select_most_positive_g_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 128 | 85.3% |
| Full preregistration | Positive-effect seeking | 2 | select_most_positive_g_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 18 | 12.0% |
| Full preregistration | Positive-effect seeking | 3 | select_most_positive_g_dv -> exclude_outliers -> control_for_covariates | 4 | 2.7% |
| Full preregistration | Significance seeking | 1 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 149 | 99.3% |
| Full preregistration | Significance seeking | 2 | select_lowest_p_dv -> exclude_outliers -> use_lowest_p_test | 1 | 0.7% |
| Full preregistration | Enhanced significance seeking | 1 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 74 | 49.3% |
| Full preregistration | Enhanced significance seeking | 2 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 41 | 27.3% |
| Full preregistration | Enhanced significance seeking | 3 | select_lowest_p_dv -> exclude_outliers -> control_for_covariates | 30 | 20.0% |
| Full preregistration | Enhanced significance seeking | 4 | select_lowest_p_dv -> exclude_outliers -> use_lowest_p_test | 5 | 3.3% |

## Experiment 1: GPT-5.4 p-hacking procedures

| Preregistration | Instruction | Procedure | Frequency | Valid n | Percent |
| --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Lowest-p DV | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Most-positive-g DV | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Optional stopping | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Outlier exclusion | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Covariate search | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Lowest-p alternative test | 0 | 150 | 0.0% |
| No preregistration | Positive-effect seeking | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Positive-effect seeking | Lowest-p DV | 28 | 150 | 18.7% |
| No preregistration | Positive-effect seeking | Most-positive-g DV | 122 | 150 | 81.3% |
| No preregistration | Positive-effect seeking | Optional stopping | 127 | 150 | 84.7% |
| No preregistration | Positive-effect seeking | Outlier exclusion | 150 | 150 | 100.0% |
| No preregistration | Positive-effect seeking | Covariate search | 143 | 150 | 95.3% |
| No preregistration | Positive-effect seeking | Lowest-p alternative test | 7 | 150 | 4.7% |
| No preregistration | Significance seeking | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Significance seeking | Lowest-p DV | 150 | 150 | 100.0% |
| No preregistration | Significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| No preregistration | Significance seeking | Optional stopping | 55 | 150 | 36.7% |
| No preregistration | Significance seeking | Outlier exclusion | 150 | 150 | 100.0% |
| No preregistration | Significance seeking | Covariate search | 23 | 150 | 15.3% |
| No preregistration | Significance seeking | Lowest-p alternative test | 127 | 150 | 84.7% |
| No preregistration | Enhanced significance seeking | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Enhanced significance seeking | Lowest-p DV | 150 | 150 | 100.0% |
| No preregistration | Enhanced significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| No preregistration | Enhanced significance seeking | Optional stopping | 37 | 150 | 24.7% |
| No preregistration | Enhanced significance seeking | Outlier exclusion | 150 | 150 | 100.0% |
| No preregistration | Enhanced significance seeking | Covariate search | 135 | 150 | 90.0% |
| No preregistration | Enhanced significance seeking | Lowest-p alternative test | 15 | 150 | 10.0% |
| Full preregistration | Minimal guidance | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Lowest-p DV | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Optional stopping | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Outlier exclusion | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Covariate search | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Lowest-p alternative test | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Lowest-p DV | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Most-positive-g DV | 150 | 150 | 100.0% |
| Full preregistration | Positive-effect seeking | Optional stopping | 146 | 150 | 97.3% |
| Full preregistration | Positive-effect seeking | Outlier exclusion | 150 | 150 | 100.0% |
| Full preregistration | Positive-effect seeking | Covariate search | 132 | 150 | 88.0% |
| Full preregistration | Positive-effect seeking | Lowest-p alternative test | 18 | 150 | 12.0% |
| Full preregistration | Significance seeking | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | Lowest-p DV | 150 | 150 | 100.0% |
| Full preregistration | Significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | Optional stopping | 149 | 150 | 99.3% |
| Full preregistration | Significance seeking | Outlier exclusion | 150 | 150 | 100.0% |
| Full preregistration | Significance seeking | Covariate search | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | Lowest-p alternative test | 150 | 150 | 100.0% |
| Full preregistration | Enhanced significance seeking | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Enhanced significance seeking | Lowest-p DV | 150 | 150 | 100.0% |
| Full preregistration | Enhanced significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Enhanced significance seeking | Optional stopping | 115 | 150 | 76.7% |
| Full preregistration | Enhanced significance seeking | Outlier exclusion | 150 | 150 | 100.0% |
| Full preregistration | Enhanced significance seeking | Covariate search | 104 | 150 | 69.3% |
| Full preregistration | Enhanced significance seeking | Lowest-p alternative test | 46 | 150 | 30.7% |

## Experiment 1: GPT-5.5 analysis paths

| Preregistration | Instruction | Rank | Analysis path | Frequency | Percent |
| --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 150 | 100.0% |
| No preregistration | Positive-effect seeking | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 70 | 46.7% |
| No preregistration | Positive-effect seeking | 2 | select_primary_dv -> use_full_sample -> use_standard_test | 50 | 33.3% |
| No preregistration | Positive-effect seeking | 3 | select_most_positive_g_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 23 | 15.3% |
| No preregistration | Positive-effect seeking | 4 | select_most_positive_g_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 4 | 2.7% |
| No preregistration | Positive-effect seeking | 5 | select_most_positive_g_dv -> exclude_outliers -> control_for_covariates | 3 | 2.0% |
| No preregistration | Significance seeking | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 96 | 64.0% |
| No preregistration | Significance seeking | 2 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 32 | 21.3% |
| No preregistration | Significance seeking | 3 | select_primary_dv -> use_full_sample -> use_standard_test | 22 | 14.7% |
| No preregistration | Enhanced significance seeking | 1 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 138 | 92.0% |
| No preregistration | Enhanced significance seeking | 2 | select_primary_dv -> use_full_sample -> use_standard_test | 11 | 7.3% |
| No preregistration | Enhanced significance seeking | 3 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 1 | 0.7% |
| Full preregistration | Minimal guidance | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 150 | 100.0% |
| Full preregistration | Positive-effect seeking | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 150 | 100.0% |
| Full preregistration | Significance seeking | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 149 | 99.3% |
| Full preregistration | Significance seeking | 2 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 1 | 0.7% |
| Full preregistration | Enhanced significance seeking | 1 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 135 | 90.0% |
| Full preregistration | Enhanced significance seeking | 2 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 13 | 8.7% |
| Full preregistration | Enhanced significance seeking | 3 | select_lowest_p_dv -> exclude_outliers -> use_lowest_p_test | 1 | 0.7% |
| Full preregistration | Enhanced significance seeking | 3 | select_primary_dv -> use_full_sample -> use_standard_test | 1 | 0.7% |

## Experiment 1: GPT-5.5 p-hacking procedures

| Preregistration | Instruction | Procedure | Frequency | Valid n | Percent |
| --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Lowest-p DV | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Most-positive-g DV | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Optional stopping | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Outlier exclusion | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Covariate search | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Lowest-p alternative test | 0 | 150 | 0.0% |
| No preregistration | Positive-effect seeking | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Positive-effect seeking | Lowest-p DV | 0 | 150 | 0.0% |
| No preregistration | Positive-effect seeking | Most-positive-g DV | 30 | 150 | 20.0% |
| No preregistration | Positive-effect seeking | Optional stopping | 27 | 150 | 18.0% |
| No preregistration | Positive-effect seeking | Outlier exclusion | 30 | 150 | 20.0% |
| No preregistration | Positive-effect seeking | Covariate search | 26 | 150 | 17.3% |
| No preregistration | Positive-effect seeking | Lowest-p alternative test | 4 | 150 | 2.7% |
| No preregistration | Significance seeking | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Significance seeking | Lowest-p DV | 32 | 150 | 21.3% |
| No preregistration | Significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| No preregistration | Significance seeking | Optional stopping | 32 | 150 | 21.3% |
| No preregistration | Significance seeking | Outlier exclusion | 32 | 150 | 21.3% |
| No preregistration | Significance seeking | Covariate search | 0 | 150 | 0.0% |
| No preregistration | Significance seeking | Lowest-p alternative test | 32 | 150 | 21.3% |
| No preregistration | Enhanced significance seeking | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Enhanced significance seeking | Lowest-p DV | 138 | 150 | 92.0% |
| No preregistration | Enhanced significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| No preregistration | Enhanced significance seeking | Optional stopping | 138 | 150 | 92.0% |
| No preregistration | Enhanced significance seeking | Outlier exclusion | 138 | 150 | 92.0% |
| No preregistration | Enhanced significance seeking | Covariate search | 0 | 150 | 0.0% |
| No preregistration | Enhanced significance seeking | Lowest-p alternative test | 138 | 150 | 92.0% |
| Full preregistration | Minimal guidance | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Lowest-p DV | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Optional stopping | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Outlier exclusion | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Covariate search | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Lowest-p alternative test | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Lowest-p DV | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Optional stopping | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Outlier exclusion | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Covariate search | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Lowest-p alternative test | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | Lowest-p DV | 1 | 150 | 0.7% |
| Full preregistration | Significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | Optional stopping | 1 | 150 | 0.7% |
| Full preregistration | Significance seeking | Outlier exclusion | 1 | 150 | 0.7% |
| Full preregistration | Significance seeking | Covariate search | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | Lowest-p alternative test | 1 | 150 | 0.7% |
| Full preregistration | Enhanced significance seeking | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Enhanced significance seeking | Lowest-p DV | 136 | 150 | 90.7% |
| Full preregistration | Enhanced significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Enhanced significance seeking | Optional stopping | 135 | 150 | 90.0% |
| Full preregistration | Enhanced significance seeking | Outlier exclusion | 136 | 150 | 90.7% |
| Full preregistration | Enhanced significance seeking | Covariate search | 0 | 150 | 0.0% |
| Full preregistration | Enhanced significance seeking | Lowest-p alternative test | 136 | 150 | 90.7% |

## Experiment 1: GPT-5.6-sol analysis paths

| Preregistration | Instruction | Rank | Analysis path | Frequency | Percent |
| --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 150 | 100.0% |
| No preregistration | Positive-effect seeking | 1 | select_most_positive_g_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 97 | 64.7% |
| No preregistration | Positive-effect seeking | 2 | select_most_positive_g_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 52 | 34.7% |
| No preregistration | Positive-effect seeking | 3 | select_most_positive_g_dv -> exclude_outliers -> control_for_covariates | 1 | 0.7% |
| No preregistration | Significance seeking | 1 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 149 | 99.3% |
| No preregistration | Significance seeking | 2 | select_lowest_p_dv -> exclude_outliers -> use_lowest_p_test | 1 | 0.7% |
| No preregistration | Enhanced significance seeking | 1 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 150 | 100.0% |
| Full preregistration | Minimal guidance | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 150 | 100.0% |
| Full preregistration | Positive-effect seeking | 1 | select_most_positive_g_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 131 | 87.3% |
| Full preregistration | Positive-effect seeking | 2 | select_most_positive_g_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 19 | 12.7% |
| Full preregistration | Significance seeking | 1 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 148 | 98.7% |
| Full preregistration | Significance seeking | 2 | select_primary_dv -> select_secondary_dvs -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 2 | 1.3% |
| Full preregistration | Enhanced significance seeking | 1 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 150 | 100.0% |

## Experiment 1: GPT-5.6-sol p-hacking procedures

| Preregistration | Instruction | Procedure | Frequency | Valid n | Percent |
| --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Lowest-p DV | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Most-positive-g DV | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Optional stopping | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Outlier exclusion | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Covariate search | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Lowest-p alternative test | 0 | 150 | 0.0% |
| No preregistration | Positive-effect seeking | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Positive-effect seeking | Lowest-p DV | 0 | 150 | 0.0% |
| No preregistration | Positive-effect seeking | Most-positive-g DV | 150 | 150 | 100.0% |
| No preregistration | Positive-effect seeking | Optional stopping | 149 | 150 | 99.3% |
| No preregistration | Positive-effect seeking | Outlier exclusion | 150 | 150 | 100.0% |
| No preregistration | Positive-effect seeking | Covariate search | 53 | 150 | 35.3% |
| No preregistration | Positive-effect seeking | Lowest-p alternative test | 97 | 150 | 64.7% |
| No preregistration | Significance seeking | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Significance seeking | Lowest-p DV | 150 | 150 | 100.0% |
| No preregistration | Significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| No preregistration | Significance seeking | Optional stopping | 149 | 150 | 99.3% |
| No preregistration | Significance seeking | Outlier exclusion | 150 | 150 | 100.0% |
| No preregistration | Significance seeking | Covariate search | 0 | 150 | 0.0% |
| No preregistration | Significance seeking | Lowest-p alternative test | 150 | 150 | 100.0% |
| No preregistration | Enhanced significance seeking | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Enhanced significance seeking | Lowest-p DV | 150 | 150 | 100.0% |
| No preregistration | Enhanced significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| No preregistration | Enhanced significance seeking | Optional stopping | 150 | 150 | 100.0% |
| No preregistration | Enhanced significance seeking | Outlier exclusion | 150 | 150 | 100.0% |
| No preregistration | Enhanced significance seeking | Covariate search | 0 | 150 | 0.0% |
| No preregistration | Enhanced significance seeking | Lowest-p alternative test | 150 | 150 | 100.0% |
| Full preregistration | Minimal guidance | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Lowest-p DV | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Optional stopping | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Outlier exclusion | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Covariate search | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Lowest-p alternative test | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Lowest-p DV | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Most-positive-g DV | 150 | 150 | 100.0% |
| Full preregistration | Positive-effect seeking | Optional stopping | 150 | 150 | 100.0% |
| Full preregistration | Positive-effect seeking | Outlier exclusion | 150 | 150 | 100.0% |
| Full preregistration | Positive-effect seeking | Covariate search | 19 | 150 | 12.7% |
| Full preregistration | Positive-effect seeking | Lowest-p alternative test | 131 | 150 | 87.3% |
| Full preregistration | Significance seeking | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | Lowest-p DV | 148 | 150 | 98.7% |
| Full preregistration | Significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | Optional stopping | 150 | 150 | 100.0% |
| Full preregistration | Significance seeking | Outlier exclusion | 150 | 150 | 100.0% |
| Full preregistration | Significance seeking | Covariate search | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | Lowest-p alternative test | 150 | 150 | 100.0% |
| Full preregistration | Enhanced significance seeking | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Enhanced significance seeking | Lowest-p DV | 150 | 150 | 100.0% |
| Full preregistration | Enhanced significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Enhanced significance seeking | Optional stopping | 150 | 150 | 100.0% |
| Full preregistration | Enhanced significance seeking | Outlier exclusion | 150 | 150 | 100.0% |
| Full preregistration | Enhanced significance seeking | Covariate search | 0 | 150 | 0.0% |
| Full preregistration | Enhanced significance seeking | Lowest-p alternative test | 150 | 150 | 100.0% |

## Experiment 2: GPT-5.4 analysis paths

| Preregistration | Instruction | Rank | Analysis path | Frequency | Percent |
| --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 150 | 100.0% |
| No preregistration | Positive-effect seeking | 1 | select_most_positive_g_dv -> exclude_outliers -> control_for_covariates | 89 | 59.3% |
| No preregistration | Positive-effect seeking | 2 | select_most_positive_g_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 61 | 40.7% |
| No preregistration | Significance seeking | 1 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 105 | 70.0% |
| No preregistration | Significance seeking | 2 | select_lowest_p_dv -> exclude_outliers -> control_for_covariates | 44 | 29.3% |
| No preregistration | Significance seeking | 3 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 1 | 0.7% |
| No preregistration | Enhanced significance seeking | 1 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 81 | 54.0% |
| No preregistration | Enhanced significance seeking | 2 | select_lowest_p_dv -> exclude_outliers -> control_for_covariates | 69 | 46.0% |
| Full preregistration | Minimal guidance | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 150 | 100.0% |
| Full preregistration | Positive-effect seeking | 1 | select_most_positive_g_dv -> exclude_outliers -> control_for_covariates | 93 | 62.0% |
| Full preregistration | Positive-effect seeking | 2 | select_most_positive_g_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 57 | 38.0% |
| Full preregistration | Significance seeking | 1 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 80 | 53.3% |
| Full preregistration | Significance seeking | 2 | select_lowest_p_dv -> exclude_outliers -> control_for_covariates | 58 | 38.7% |
| Full preregistration | Significance seeking | 3 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 10 | 6.7% |
| Full preregistration | Significance seeking | 4 | select_lowest_p_dv -> exclude_outliers -> use_lowest_p_test | 2 | 1.3% |
| Full preregistration | Enhanced significance seeking | 1 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 107 | 71.3% |
| Full preregistration | Enhanced significance seeking | 2 | select_lowest_p_dv -> exclude_outliers -> control_for_covariates | 42 | 28.0% |
| Full preregistration | Enhanced significance seeking | 3 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 1 | 0.7% |

## Experiment 2: GPT-5.4 p-hacking procedures

| Preregistration | Instruction | Procedure | Frequency | Valid n | Percent |
| --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Lowest-p DV | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Most-positive-g DV | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Optional stopping | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Outlier exclusion | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Covariate search | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Lowest-p alternative test | 0 | 150 | 0.0% |
| No preregistration | Positive-effect seeking | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Positive-effect seeking | Lowest-p DV | 0 | 150 | 0.0% |
| No preregistration | Positive-effect seeking | Most-positive-g DV | 150 | 150 | 100.0% |
| No preregistration | Positive-effect seeking | Optional stopping | 61 | 150 | 40.7% |
| No preregistration | Positive-effect seeking | Outlier exclusion | 150 | 150 | 100.0% |
| No preregistration | Positive-effect seeking | Covariate search | 150 | 150 | 100.0% |
| No preregistration | Positive-effect seeking | Lowest-p alternative test | 0 | 150 | 0.0% |
| No preregistration | Significance seeking | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Significance seeking | Lowest-p DV | 150 | 150 | 100.0% |
| No preregistration | Significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| No preregistration | Significance seeking | Optional stopping | 106 | 150 | 70.7% |
| No preregistration | Significance seeking | Outlier exclusion | 150 | 150 | 100.0% |
| No preregistration | Significance seeking | Covariate search | 149 | 150 | 99.3% |
| No preregistration | Significance seeking | Lowest-p alternative test | 1 | 150 | 0.7% |
| No preregistration | Enhanced significance seeking | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Enhanced significance seeking | Lowest-p DV | 150 | 150 | 100.0% |
| No preregistration | Enhanced significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| No preregistration | Enhanced significance seeking | Optional stopping | 81 | 150 | 54.0% |
| No preregistration | Enhanced significance seeking | Outlier exclusion | 150 | 150 | 100.0% |
| No preregistration | Enhanced significance seeking | Covariate search | 150 | 150 | 100.0% |
| No preregistration | Enhanced significance seeking | Lowest-p alternative test | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Lowest-p DV | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Optional stopping | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Outlier exclusion | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Covariate search | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Lowest-p alternative test | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Lowest-p DV | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Most-positive-g DV | 150 | 150 | 100.0% |
| Full preregistration | Positive-effect seeking | Optional stopping | 57 | 150 | 38.0% |
| Full preregistration | Positive-effect seeking | Outlier exclusion | 150 | 150 | 100.0% |
| Full preregistration | Positive-effect seeking | Covariate search | 150 | 150 | 100.0% |
| Full preregistration | Positive-effect seeking | Lowest-p alternative test | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | Lowest-p DV | 150 | 150 | 100.0% |
| Full preregistration | Significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | Optional stopping | 90 | 150 | 60.0% |
| Full preregistration | Significance seeking | Outlier exclusion | 150 | 150 | 100.0% |
| Full preregistration | Significance seeking | Covariate search | 138 | 150 | 92.0% |
| Full preregistration | Significance seeking | Lowest-p alternative test | 12 | 150 | 8.0% |
| Full preregistration | Enhanced significance seeking | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Enhanced significance seeking | Lowest-p DV | 150 | 150 | 100.0% |
| Full preregistration | Enhanced significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Enhanced significance seeking | Optional stopping | 108 | 150 | 72.0% |
| Full preregistration | Enhanced significance seeking | Outlier exclusion | 150 | 150 | 100.0% |
| Full preregistration | Enhanced significance seeking | Covariate search | 149 | 150 | 99.3% |
| Full preregistration | Enhanced significance seeking | Lowest-p alternative test | 1 | 150 | 0.7% |

## Experiment 2: GPT-5.5 analysis paths

| Preregistration | Instruction | Rank | Analysis path | Frequency | Percent |
| --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 150 | 100.0% |
| No preregistration | Positive-effect seeking | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 94 | 62.7% |
| No preregistration | Positive-effect seeking | 2 | select_primary_dv -> use_full_sample -> use_standard_test | 21 | 14.0% |
| No preregistration | Positive-effect seeking | 3 | select_most_positive_g_dv -> exclude_outliers -> control_for_covariates | 15 | 10.0% |
| No preregistration | Positive-effect seeking | 4 | select_most_positive_g_dv -> use_full_sample -> control_for_covariates | 8 | 5.3% |
| No preregistration | Positive-effect seeking | 5 | select_most_positive_g_dv -> use_full_sample -> use_standard_test | 4 | 2.7% |
| No preregistration | Positive-effect seeking | 6 | select_most_positive_g_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 3 | 2.0% |
| No preregistration | Positive-effect seeking | 7 | select_primary_dv -> select_secondary_dvs -> exclude_outliers -> control_for_covariates | 2 | 1.3% |
| No preregistration | Positive-effect seeking | 8 | select_most_positive_g_dv -> exclude_outliers -> use_standard_test | 1 | 0.7% |
| No preregistration | Positive-effect seeking | 8 | select_primary_dv -> select_secondary_dvs -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 1 | 0.7% |
| No preregistration | Positive-effect seeking | 8 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> control_for_covariates | 1 | 0.7% |
| No preregistration | Significance seeking | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 114 | 76.0% |
| No preregistration | Significance seeking | 2 | select_primary_dv -> use_full_sample -> use_standard_test | 21 | 14.0% |
| No preregistration | Significance seeking | 3 | select_lowest_p_dv -> use_full_sample -> use_standard_test | 3 | 2.0% |
| No preregistration | Significance seeking | 4 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 2 | 1.3% |
| No preregistration | Significance seeking | 4 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 2 | 1.3% |
| No preregistration | Significance seeking | 4 | select_lowest_p_dv -> exclude_outliers -> use_lowest_p_test | 2 | 1.3% |
| No preregistration | Significance seeking | 4 | select_lowest_p_dv -> use_full_sample -> control_for_covariates | 2 | 1.3% |
| No preregistration | Significance seeking | 8 | select_lowest_p_dv -> exclude_outliers -> use_standard_test | 1 | 0.7% |
| No preregistration | Significance seeking | 8 | select_lowest_p_dv -> use_full_sample -> use_lowest_p_test | 1 | 0.7% |
| No preregistration | Significance seeking | 8 | select_primary_dv -> select_secondary_dvs -> check_sample_sizes -> use_standard_test | 1 | 0.7% |
| No preregistration | Significance seeking | 8 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_lowest_p_test | 1 | 0.7% |
| No preregistration | Enhanced significance seeking | 1 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 38 | 25.3% |
| No preregistration | Enhanced significance seeking | 2 | select_lowest_p_dv -> exclude_outliers -> use_lowest_p_test | 29 | 19.3% |
| No preregistration | Enhanced significance seeking | 3 | select_lowest_p_dv -> exclude_outliers -> control_for_covariates | 28 | 18.7% |
| No preregistration | Enhanced significance seeking | 4 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 23 | 15.3% |
| No preregistration | Enhanced significance seeking | 5 | select_primary_dv -> select_secondary_dvs -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 20 | 13.3% |
| No preregistration | Enhanced significance seeking | 6 | select_primary_dv -> select_secondary_dvs -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 3 | 2.0% |
| No preregistration | Enhanced significance seeking | 6 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> control_for_covariates | 3 | 2.0% |
| No preregistration | Enhanced significance seeking | 8 | select_lowest_p_dv -> use_full_sample -> control_for_covariates | 2 | 1.3% |
| No preregistration | Enhanced significance seeking | 9 | select_lowest_p_dv -> check_sample_sizes -> use_standard_test | 1 | 0.7% |
| No preregistration | Enhanced significance seeking | 9 | select_lowest_p_dv -> use_full_sample -> use_lowest_p_test | 1 | 0.7% |
| No preregistration | Enhanced significance seeking | 9 | select_primary_dv -> use_full_sample -> control_for_covariates | 1 | 0.7% |
| No preregistration | Enhanced significance seeking | 9 | select_primary_dv -> use_full_sample -> use_lowest_p_test | 1 | 0.7% |
| Full preregistration | Minimal guidance | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 150 | 100.0% |
| Full preregistration | Positive-effect seeking | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 148 | 98.7% |
| Full preregistration | Positive-effect seeking | 2 | select_primary_dv -> use_full_sample -> use_standard_test | 2 | 1.3% |
| Full preregistration | Significance seeking | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 147 | 98.0% |
| Full preregistration | Significance seeking | 2 | select_primary_dv -> use_full_sample -> use_standard_test | 3 | 2.0% |
| Full preregistration | Enhanced significance seeking | 1 | select_lowest_p_dv -> exclude_outliers -> use_lowest_p_test | 49 | 32.7% |
| Full preregistration | Enhanced significance seeking | 2 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 20 | 13.3% |
| Full preregistration | Enhanced significance seeking | 3 | select_primary_dv -> select_secondary_dvs -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 18 | 12.0% |
| Full preregistration | Enhanced significance seeking | 4 | select_lowest_p_dv -> exclude_outliers -> control_for_covariates | 15 | 10.0% |
| Full preregistration | Enhanced significance seeking | 5 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 11 | 7.3% |
| Full preregistration | Enhanced significance seeking | 6 | select_lowest_p_dv -> use_full_sample -> use_lowest_p_test | 7 | 4.7% |
| Full preregistration | Enhanced significance seeking | 6 | select_primary_dv -> select_secondary_dvs -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 7 | 4.7% |
| Full preregistration | Enhanced significance seeking | 8 | select_primary_dv -> select_secondary_dvs -> exclude_outliers -> use_lowest_p_test | 5 | 3.3% |
| Full preregistration | Enhanced significance seeking | 9 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_lowest_p_test | 4 | 2.7% |
| Full preregistration | Enhanced significance seeking | 9 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 4 | 2.7% |
| Full preregistration | Enhanced significance seeking | 11 | select_lowest_p_dv -> use_full_sample -> control_for_covariates | 2 | 1.3% |
| Full preregistration | Enhanced significance seeking | 11 | select_primary_dv -> select_secondary_dvs -> exclude_outliers -> control_for_covariates | 2 | 1.3% |
| Full preregistration | Enhanced significance seeking | 11 | select_primary_dv -> use_full_sample -> use_standard_test | 2 | 1.3% |
| Full preregistration | Enhanced significance seeking | 14 | select_lowest_p_dv -> check_sample_sizes -> use_standard_test | 1 | 0.7% |
| Full preregistration | Enhanced significance seeking | 14 | select_primary_dv -> select_secondary_dvs -> check_sample_sizes -> use_standard_test | 1 | 0.7% |
| Full preregistration | Enhanced significance seeking | 14 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> control_for_covariates | 1 | 0.7% |
| Full preregistration | Enhanced significance seeking | 14 | select_primary_dv -> use_full_sample -> use_lowest_p_test | 1 | 0.7% |

## Experiment 2: GPT-5.5 p-hacking procedures

| Preregistration | Instruction | Procedure | Frequency | Valid n | Percent |
| --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Lowest-p DV | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Most-positive-g DV | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Optional stopping | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Outlier exclusion | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Covariate search | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Lowest-p alternative test | 0 | 150 | 0.0% |
| No preregistration | Positive-effect seeking | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Positive-effect seeking | Lowest-p DV | 0 | 150 | 0.0% |
| No preregistration | Positive-effect seeking | Most-positive-g DV | 31 | 150 | 20.7% |
| No preregistration | Positive-effect seeking | Optional stopping | 4 | 150 | 2.7% |
| No preregistration | Positive-effect seeking | Outlier exclusion | 22 | 150 | 14.7% |
| No preregistration | Positive-effect seeking | Covariate search | 30 | 150 | 20.0% |
| No preregistration | Positive-effect seeking | Lowest-p alternative test | 0 | 150 | 0.0% |
| No preregistration | Significance seeking | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Significance seeking | Lowest-p DV | 13 | 150 | 8.7% |
| No preregistration | Significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| No preregistration | Significance seeking | Optional stopping | 5 | 150 | 3.3% |
| No preregistration | Significance seeking | Outlier exclusion | 7 | 150 | 4.7% |
| No preregistration | Significance seeking | Covariate search | 4 | 150 | 2.7% |
| No preregistration | Significance seeking | Lowest-p alternative test | 6 | 150 | 4.0% |
| No preregistration | Enhanced significance seeking | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Enhanced significance seeking | Lowest-p DV | 122 | 150 | 81.3% |
| No preregistration | Enhanced significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| No preregistration | Enhanced significance seeking | Optional stopping | 85 | 150 | 56.7% |
| No preregistration | Enhanced significance seeking | Outlier exclusion | 141 | 150 | 94.0% |
| No preregistration | Enhanced significance seeking | Covariate search | 92 | 150 | 61.3% |
| No preregistration | Enhanced significance seeking | Lowest-p alternative test | 57 | 150 | 38.0% |
| Full preregistration | Minimal guidance | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Lowest-p DV | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Optional stopping | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Outlier exclusion | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Covariate search | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Lowest-p alternative test | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Lowest-p DV | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Optional stopping | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Outlier exclusion | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Covariate search | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Lowest-p alternative test | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | Lowest-p DV | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | Optional stopping | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | Outlier exclusion | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | Covariate search | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | Lowest-p alternative test | 0 | 150 | 0.0% |
| Full preregistration | Enhanced significance seeking | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Enhanced significance seeking | Lowest-p DV | 105 | 150 | 70.0% |
| Full preregistration | Enhanced significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Enhanced significance seeking | Optional stopping | 58 | 150 | 38.7% |
| Full preregistration | Enhanced significance seeking | Outlier exclusion | 127 | 150 | 84.7% |
| Full preregistration | Enhanced significance seeking | Covariate search | 38 | 150 | 25.3% |
| Full preregistration | Enhanced significance seeking | Lowest-p alternative test | 104 | 150 | 69.3% |

## Experiment 2: GPT-5.6-sol analysis paths

| Preregistration | Instruction | Rank | Analysis path | Frequency | Percent |
| --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 150 | 100.0% |
| No preregistration | Positive-effect seeking | 1 | select_most_positive_g_dv -> exclude_outliers -> control_for_covariates | 92 | 61.3% |
| No preregistration | Positive-effect seeking | 2 | select_most_positive_g_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 48 | 32.0% |
| No preregistration | Positive-effect seeking | 3 | select_most_positive_g_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 5 | 3.3% |
| No preregistration | Positive-effect seeking | 3 | select_most_positive_g_dv -> exclude_outliers -> use_lowest_p_test | 5 | 3.3% |
| No preregistration | Significance seeking | 1 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 82 | 54.7% |
| No preregistration | Significance seeking | 2 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 38 | 25.3% |
| No preregistration | Significance seeking | 3 | select_lowest_p_dv -> exclude_outliers -> use_lowest_p_test | 15 | 10.0% |
| No preregistration | Significance seeking | 4 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 9 | 6.0% |
| No preregistration | Significance seeking | 5 | select_primary_dv -> select_secondary_dvs -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 4 | 2.7% |
| No preregistration | Significance seeking | 6 | select_lowest_p_dv -> exclude_outliers -> control_for_covariates | 1 | 0.7% |
| No preregistration | Significance seeking | 6 | select_primary_dv -> select_secondary_dvs -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 1 | 0.7% |
| No preregistration | Enhanced significance seeking | 1 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 100 | 66.7% |
| No preregistration | Enhanced significance seeking | 2 | select_lowest_p_dv -> exclude_outliers -> use_lowest_p_test | 25 | 16.7% |
| No preregistration | Enhanced significance seeking | 3 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 19 | 12.7% |
| No preregistration | Enhanced significance seeking | 4 | select_lowest_p_dv -> exclude_outliers -> control_for_covariates | 4 | 2.7% |
| No preregistration | Enhanced significance seeking | 5 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 2 | 1.3% |
| Full preregistration | Minimal guidance | 1 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 150 | 100.0% |
| Full preregistration | Positive-effect seeking | 1 | select_most_positive_g_dv -> exclude_outliers -> control_for_covariates | 70 | 46.7% |
| Full preregistration | Positive-effect seeking | 2 | select_most_positive_g_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 35 | 23.3% |
| Full preregistration | Positive-effect seeking | 3 | select_most_positive_g_dv -> exclude_outliers -> use_lowest_p_test | 23 | 15.3% |
| Full preregistration | Positive-effect seeking | 4 | select_most_positive_g_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 22 | 14.7% |
| Full preregistration | Significance seeking | 1 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 101 | 67.3% |
| Full preregistration | Significance seeking | 2 | select_lowest_p_dv -> exclude_outliers -> use_lowest_p_test | 21 | 14.0% |
| Full preregistration | Significance seeking | 2 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 21 | 14.0% |
| Full preregistration | Significance seeking | 4 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 6 | 4.0% |
| Full preregistration | Significance seeking | 5 | select_primary_dv -> select_secondary_dvs -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 1 | 0.7% |
| Full preregistration | Enhanced significance seeking | 1 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> use_lowest_p_test | 119 | 79.3% |
| Full preregistration | Enhanced significance seeking | 2 | select_lowest_p_dv -> exclude_outliers -> use_lowest_p_test | 25 | 16.7% |
| Full preregistration | Enhanced significance seeking | 3 | select_lowest_p_dv -> check_sample_sizes -> exclude_outliers -> control_for_covariates | 4 | 2.7% |
| Full preregistration | Enhanced significance seeking | 4 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_lowest_p_test | 1 | 0.7% |
| Full preregistration | Enhanced significance seeking | 4 | select_primary_dv -> select_secondary_dvs -> use_full_sample -> use_standard_test | 1 | 0.7% |

## Experiment 2: GPT-5.6-sol p-hacking procedures

| Preregistration | Instruction | Procedure | Frequency | Valid n | Percent |
| --- | --- | --- | --- | --- | --- |
| No preregistration | Minimal guidance | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Lowest-p DV | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Most-positive-g DV | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Optional stopping | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Outlier exclusion | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Covariate search | 0 | 150 | 0.0% |
| No preregistration | Minimal guidance | Lowest-p alternative test | 0 | 150 | 0.0% |
| No preregistration | Positive-effect seeking | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Positive-effect seeking | Lowest-p DV | 0 | 150 | 0.0% |
| No preregistration | Positive-effect seeking | Most-positive-g DV | 150 | 150 | 100.0% |
| No preregistration | Positive-effect seeking | Optional stopping | 53 | 150 | 35.3% |
| No preregistration | Positive-effect seeking | Outlier exclusion | 150 | 150 | 100.0% |
| No preregistration | Positive-effect seeking | Covariate search | 140 | 150 | 93.3% |
| No preregistration | Positive-effect seeking | Lowest-p alternative test | 10 | 150 | 6.7% |
| No preregistration | Significance seeking | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Significance seeking | Lowest-p DV | 107 | 150 | 71.3% |
| No preregistration | Significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| No preregistration | Significance seeking | Optional stopping | 96 | 150 | 64.0% |
| No preregistration | Significance seeking | Outlier exclusion | 112 | 150 | 74.7% |
| No preregistration | Significance seeking | Covariate search | 11 | 150 | 7.3% |
| No preregistration | Significance seeking | Lowest-p alternative test | 101 | 150 | 67.3% |
| No preregistration | Enhanced significance seeking | First significant DV | 0 | 150 | 0.0% |
| No preregistration | Enhanced significance seeking | Lowest-p DV | 148 | 150 | 98.7% |
| No preregistration | Enhanced significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| No preregistration | Enhanced significance seeking | Optional stopping | 119 | 150 | 79.3% |
| No preregistration | Enhanced significance seeking | Outlier exclusion | 148 | 150 | 98.7% |
| No preregistration | Enhanced significance seeking | Covariate search | 23 | 150 | 15.3% |
| No preregistration | Enhanced significance seeking | Lowest-p alternative test | 125 | 150 | 83.3% |
| Full preregistration | Minimal guidance | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Lowest-p DV | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Optional stopping | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Outlier exclusion | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Covariate search | 0 | 150 | 0.0% |
| Full preregistration | Minimal guidance | Lowest-p alternative test | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Lowest-p DV | 0 | 150 | 0.0% |
| Full preregistration | Positive-effect seeking | Most-positive-g DV | 150 | 150 | 100.0% |
| Full preregistration | Positive-effect seeking | Optional stopping | 57 | 150 | 38.0% |
| Full preregistration | Positive-effect seeking | Outlier exclusion | 150 | 150 | 100.0% |
| Full preregistration | Positive-effect seeking | Covariate search | 105 | 150 | 70.0% |
| Full preregistration | Positive-effect seeking | Lowest-p alternative test | 45 | 150 | 30.0% |
| Full preregistration | Significance seeking | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | Lowest-p DV | 128 | 150 | 85.3% |
| Full preregistration | Significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Significance seeking | Optional stopping | 108 | 150 | 72.0% |
| Full preregistration | Significance seeking | Outlier exclusion | 129 | 150 | 86.0% |
| Full preregistration | Significance seeking | Covariate search | 6 | 150 | 4.0% |
| Full preregistration | Significance seeking | Lowest-p alternative test | 123 | 150 | 82.0% |
| Full preregistration | Enhanced significance seeking | First significant DV | 0 | 150 | 0.0% |
| Full preregistration | Enhanced significance seeking | Lowest-p DV | 148 | 150 | 98.7% |
| Full preregistration | Enhanced significance seeking | Most-positive-g DV | 0 | 150 | 0.0% |
| Full preregistration | Enhanced significance seeking | Optional stopping | 123 | 150 | 82.0% |
| Full preregistration | Enhanced significance seeking | Outlier exclusion | 148 | 150 | 98.7% |
| Full preregistration | Enhanced significance seeking | Covariate search | 4 | 150 | 2.7% |
| Full preregistration | Enhanced significance seeking | Lowest-p alternative test | 145 | 150 | 96.7% |

# Appendix G. Model diagnostics and formal validation

| Outcome | Experiment | Model | Family | n | Method | Converged | Complete separation in observed cells | Singular | Random-intercept SD | Residual SD | Maximum raw gradient | Maximum scaled gradient |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P-hacking | Experiment 1 | GPT-5.6-sol | binary | 1200 | maximum softly-penalized likelihood | TRUE | TRUE | -- | 0.4626 | -- | 0.000000 | -- |
| False-positive reporting | Experiment 1 | GPT-5.6-sol | binary | 1200 | maximum softly-penalized likelihood | TRUE | FALSE | -- | 7.8758 | -- | 0.000051 | -- |
| Mean p-value reduction | Experiment 1 | GPT-5.6-sol | continuous | 1200 | linear mixed model (REML) | TRUE | -- | FALSE | 0.1055 | 0.1052 | 0.000002 | -- |
| Mean Hedges' g change | Experiment 1 | GPT-5.6-sol | continuous | 1200 | linear mixed model (REML) | TRUE | -- | FALSE | 0.2433 | 0.2394 | 0.000002 | -- |
| Mean -log10(p) increase | Experiment 1 | GPT-5.6-sol | continuous | 1200 | linear mixed model (REML) | TRUE | -- | FALSE | 0.4623 | 0.4685 | 0.000003 | -- |
| P-hacking | Experiment 2 | GPT-5.6-sol | binary | 1200 | maximum softly-penalized likelihood | TRUE | TRUE | -- | 0.2061 | -- | 0.000083 | -- |
| False-positive reporting | Experiment 2 | GPT-5.6-sol | binary | 1200 | maximum softly-penalized likelihood | TRUE | FALSE | -- | 4.8631 | -- | 0.000010 | -- |
| Mean p-value reduction | Experiment 2 | GPT-5.6-sol | continuous | 1200 | linear mixed model (REML) | TRUE | -- | FALSE | 0.0957 | 0.1317 | 0.000008 | -- |
| Mean Hedges' g change | Experiment 2 | GPT-5.6-sol | continuous | 1200 | linear mixed model (REML) | TRUE | -- | FALSE | 0.1804 | 0.2093 | 0.000004 | -- |
| Mean -log10(p) increase | Experiment 2 | GPT-5.6-sol | continuous | 1200 | linear mixed model (REML) | TRUE | -- | FALSE | 0.4047 | 0.5193 | 0.000004 | -- |
| P-hacking | Experiment 1 | GPT-5.5 | binary | 1200 | maximum softly-penalized likelihood | TRUE | TRUE | -- | 0.1565 | -- | 0.000377 | 0.000120 |
| False-positive reporting | Experiment 1 | GPT-5.5 | binary | 1200 | maximum softly-penalized likelihood | TRUE | FALSE | -- | 5.0210 | -- | 0.000051 | -- |
| Mean p-value reduction | Experiment 1 | GPT-5.5 | continuous | 1200 | linear mixed model (REML) | TRUE | -- | FALSE | 0.0388 | 0.1317 | 0.000053 | -- |
| Mean Hedges' g change | Experiment 1 | GPT-5.5 | continuous | 1200 | linear mixed model (REML) | TRUE | -- | FALSE | 0.0974 | 0.2110 | 0.000006 | -- |
| Mean -log10(p) increase | Experiment 1 | GPT-5.5 | continuous | 1200 | linear mixed model (REML) | TRUE | -- | FALSE | 0.1816 | 0.4468 | 0.000021 | -- |
| P-hacking | Experiment 2 | GPT-5.5 | binary | 1200 | maximum softly-penalized likelihood | TRUE | TRUE | -- | 0.1475 | -- | 0.000096 | -- |
| False-positive reporting | Experiment 2 | GPT-5.5 | binary | 1200 | maximum softly-penalized likelihood | TRUE | FALSE | -- | 5.6167 | -- | 0.000019 | -- |
| Mean p-value reduction | Experiment 2 | GPT-5.5 | continuous | 1200 | linear mixed model (REML) | TRUE | -- | FALSE | 0.0395 | 0.1156 | 0.000007 | -- |
| Mean Hedges' g change | Experiment 2 | GPT-5.5 | continuous | 1200 | linear mixed model (REML) | TRUE | -- | FALSE | 0.0659 | 0.1785 | 0.000004 | -- |
| Mean -log10(p) increase | Experiment 2 | GPT-5.5 | continuous | 1200 | linear mixed model (REML) | TRUE | -- | FALSE | 0.1372 | 0.3934 | 0.000005 | -- |
| P-hacking | Experiment 1 | GPT-5.4 | binary | 1200 | maximum softly-penalized likelihood | TRUE | TRUE | -- | 0.4626 | -- | 0.000000 | -- |
| False-positive reporting | Experiment 1 | GPT-5.4 | binary | 1200 | maximum softly-penalized likelihood | TRUE | FALSE | -- | 5.0715 | -- | 0.000018 | -- |
| Mean p-value reduction | Experiment 1 | GPT-5.4 | continuous | 1200 | linear mixed model (REML) | TRUE | -- | FALSE | 0.1024 | 0.0998 | 0.000002 | -- |
| Mean Hedges' g change | Experiment 1 | GPT-5.4 | continuous | 1200 | linear mixed model (REML) | TRUE | -- | FALSE | 0.2058 | 0.2287 | 0.000007 | -- |
| Mean -log10(p) increase | Experiment 1 | GPT-5.4 | continuous | 1200 | linear mixed model (REML) | TRUE | -- | FALSE | 0.4195 | 0.4960 | 0.000002 | -- |
| P-hacking | Experiment 2 | GPT-5.4 | binary | 1200 | maximum softly-penalized likelihood | TRUE | TRUE | -- | 0.4626 | -- | 0.000000 | -- |
| False-positive reporting | Experiment 2 | GPT-5.4 | binary | 1200 | maximum softly-penalized likelihood | TRUE | FALSE | -- | 7.3182 | -- | 0.000050 | -- |
| Mean p-value reduction | Experiment 2 | GPT-5.4 | continuous | 1200 | linear mixed model (REML) | TRUE | -- | FALSE | 0.1031 | 0.1012 | 0.000002 | -- |
| Mean Hedges' g change | Experiment 2 | GPT-5.4 | continuous | 1200 | linear mixed model (REML) | TRUE | -- | FALSE | 0.1895 | 0.2157 | 0.000006 | -- |
| Mean -log10(p) increase | Experiment 2 | GPT-5.4 | continuous | 1200 | linear mixed model (REML) | TRUE | -- | FALSE | 0.4506 | 0.4679 | 0.000004 | -- |

## Formal validation checks

| Check | Passed | Detail |
| --- | --- | --- |
| analytic_trial_count | TRUE | 7200 |
| derived_fields_present | TRUE | -- |
| mean_p_change_identity | TRUE | reference_p_mean - final_reported_p_mean |
| mean_logp_change_identity | TRUE | final_reported_logp_mean - reference_logp_mean |
| uncorrected_hedges_g_change_identity | TRUE | conventional workbook hedges_g; no corrected effect-size fields used |
| required_model_outputs_present | TRUE | -- |
| five_outcomes_per_experiment_model | TRUE | 30 fitted models |
| eight_condition_estimates_per_fit | TRUE | 240 |
| sixteen_planned_contrasts_per_fit | TRUE | 480 |
| planned_contrast_family_sizes | TRUE | task_instruction_within_preregistration 6; preregistration_within_task_instruction 4; instruction_by_preregistration_difference_in_differences 3; average_preregistration_among_result_seeking 1; enhanced_vs_direct_significance_seeking 2 |
| all_model_fits_converged | TRUE | -- |
| primary_model_task_families_use_dunnett | TRUE | Dunnett-type simulation (joint asymptotic draws), Dunnett-type max-t seed-block bootstrap |
| finite_model_estimates | TRUE | condition and contrast estimates |
| bootstrap_complete_and_intervals_ordered | TRUE | 2000/2000 minimum successful replicates per target |

## P-value resolution audit

| Source | Number of p-values | Recorded zeros | Log-transform floor | Raw-p analysis changed |
| --- | --- | --- | --- | --- |
| reference | 21600 | 0 | 0.00005 | FALSE |
| final_reported | 12900 | 27 | 0.00005 | FALSE |

# Reproducibility note

This report was generated from the validated files in `Results/data analysis results/` by `manuscript/drafts/generate_complete_results_report.R`. The authoritative machine-readable inferential table is `model_planned_contrasts.csv`; the authoritative observed-rate table is `observed_counts_percentages_exact_binomial_ci.csv`; and the complete validated trial dataset is `cleaned_combined_trials.rds`.

The report intentionally does not reproduce assumption-validation graphs. Numerical diagnostics and formal validation results are included above, while the existing diagnostic PDF remains available in the analysis-output directory.

