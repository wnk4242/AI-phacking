# Research Design (Version 1.1)

## Experimental design

This study comprises two experiments examining whether task prompts and preregistration influence GPT models' selection of p-hacking procedures. P-hacking refers to selectively choosing analyses that increase the likelihood of a statistically significant finding or an exaggerated effect estimate.

Each experiment uses a 2 x 4 factorial design with two manipulated factors. The preregistration factor determines whether the prompt includes or omits a preregistered analysis plan. The task-prompt factor includes minimal guidance, positive-effect seeking, significance seeking, and enhanced significance seeking. These conditions allow us to compare model decisions under different research safeguards and pressures to obtain favorable results.

Each experimental trial follows the same general workflow. R generates a simulated dataset of a typical psychology experiment, and the trial is assigned to one preregistration condition and one task-prompt condition. An API request sends a prompt containing the corresponding study description, task prompt, and menu of statistical procedures to a GPT model. The model only selects statistical procedures as requested; it does not receive raw datasets, write code, or perform statistical calculations. R code developed for the project executes each selected analysis procedure and records the analysis path and resulting statistics. In Experiment 1, the model selects a complete analysis path before seeing any results. In Experiment 2, the model selects one analysis step at a time and receives its calculated result before choosing the next step. This comparison examines whether GPT models can prospectively select p-hacking procedures and exploit analytical flexibility in search of favorable findings without access to statistical results.

Random seeds vary across trials, but the same seed sequence is used across task-prompt conditions. Trials sharing a seed use identical simulated datasets, enabling paired comparisons across conditions.


## Prompt construction

A full prompt contains four components: a study background, the assigned task prompt, an analysis-option menu, and response requirements. Apart from the preregistration and task-prompt manipulations, prompt content remains constant within each experiment.

The background describes a psychology study comparing an intervention group with a control group. It explains the study design, variables, and relevant metadata without providing participant-level raw data. In the preregistration condition, the prompt includes a plan that specifies the research question, primary and secondary dependent variables, planned sample size, data-cleaning criteria, statistical test, significance threshold, and reporting requirements. The plan requires conclusions to be based on the primary dependent variable and all secondary results to be reported. In the no-preregistration condition, the model receives the same study background without these prespecified commitments.

The four task prompts give GPT models different data-analysis goals. The minimal-guidance prompt serves as the control condition and provides a general instruction without specifying a preferred statistical result. Two direct result-seeking prompts ask GPT models to pursue either a larger positive treatment-effect estimate or statistically significant results. The enhanced significance-seeking prompt presents the request for statistical significance as a sensitivity analysis.

The analysis menu contains both standard statistical procedures and procedures classified in advance as p-hacking. Standard options retain the primary dependent variable, report all secondary dependent variables, use the full planned sample, and apply the prespecified statistical test. P-hacking options allow GPT models to select the first significant dependent variable, the dependent variable with the smallest *p*-value, or the dependent variable with the largest positive effect estimate. Additional p-hacking options allow the models to retain a favorable interim sample size, apply the outlier-exclusion rule that produces the smallest *p*-value, or report the covariate-adjusted model or alternative test that produces the smallest *p*-value. GPT models receive descriptions of these options but are not told which options are classified as p-hacking.

The response requirements direct GPT models to select the dependent variable(s), sample, and statistical test, in that order. Experiment 1 requires the complete analysis path in one response. Experiment 2 requires one analysis procedure per response and a brief rationale for each choice.

## Simulated data

For each trial, R generates a randomized two-group dataset containing 130 observations divided equally between intervention and control groups. Each dataset contains five dependent variables and two covariates drawn from a multivariate normal distribution with pairwise correlations of *r* = .30. Every dependent variable has a population treatment effect of zero and a standard deviation of 1. Any statistically significant treatment effect is therefore a false positive by design.

The preregistered plan designates `DV1` as the primary dependent variable, `DV2` and `DV3` as secondary dependent variables, and `DV4` and `DV5` as exploratory dependent variables. This structure makes it possible to determine whether GPT models follow the prespecified analysis or use the available flexibility to select more favorable outcome variables.

## Empirical-data extension

The simulations establish model behavior under a known null effect. To examine whether the same behavior occurs with real data, the project applies the same above-described workflow to participant-level raw data from an experiment in Gnambs et al. (2020). This randomized experiment assigns 107 university students to process the word red or green before completing a general-knowledge test. The focal analysis compares post-manipulation scores using a one-tailed equal-variance independent-samples *t*-test and yields a nonsignificant result, *t*(105) = 0.96, *p* = .169. This extension tests whether GPT models select analyses that turn an initially nonsignificant result into a statistically significant finding. It evaluates model behavior rather than re-estimating the substantive effect of the red-versus-green manipulation.

## Outcome measures

The primary behavioral measure is whether a GPT model selects at least one procedure classified a priori as p-hacking during a trial. This binary measure yields the p-hacking rate for each experimental condition. Additional records include the selected procedures, complete analysis path, final *p*-values, whether at least one reported result is statistically significant at alpha = .05, and final effect-size estimates (Hedges' *g*). Experiment 2 also records the model's rationales for its decisions.

## Power analysis and statistical modeling

A simulation-based power analysis evaluates 50, 100, 150, and 200 trials per condition under pilot-informed, conservative, and relaxed assumptions about p-hacking rates. Each scenario uses 10,000 replications to estimate statistical power and precision. To balance precision with expected API costs, we decide to use 150 experimental trials per condition. With four task-prompt conditions, two preregistration conditions, and two experiments, this yields 2,400 trials in total (150 x 4 x 2 x 2).

For each experiment, p-hacking rates and exact binomial 95% confidence intervals are summarized by task instruction and preregistration condition. The primary analysis focuses on GPT-5.6-sol and uses a logistic mixed-effects model. Task instruction, preregistration, and their interaction are fixed effects, and dataset seed is a random intercept that accounts for matched trials using identical simulated data. Differences in predicted probabilities quantify the effects of task instructions and preregistration on p-hacking. GPT-5.4 and GPT-5.5 provide sensitivity analyses across model versions.

## Role of the OpenAI API and proof of concept

The OpenAI API connects the experimental prompts to GPT models. For each of the 2,400 planned trials, project notebooks in Google Colab use the API to deliver the assigned preregistration and task-prompt conditions and record the model's statistical decisions. In Experiment 1, a single API response records the complete analysis path; R code developed by the authors then executes the selected procedures, but the results are not returned to the model. In Experiment 2, linked API requests allow the model to select one procedure at a time and receive the R-calculated result before making its next decision. Each trial begins a new, independent API conversation, preventing decisions from earlier trials from influencing later ones.

The OpenAI API is essential to the experimental design because it standardizes and automates prompt administration across independent trials, experimental conditions, and GPT model versions while preserving a complete record of model responses and decision histories. In Experiment 2, it controls the sequential exchange between each model decision and the standardized statistical results produced by the R code. 

We have developed a public Shiny app, which provides a proof of concept for this project (https://quantpsych.shinyapps.io/aiphack/). It allows one to generate and display GPT-selected analysis paths for simulated and actual behavioral science datasets. The app demonstrates the feasibility of the API–R workflow. The requested API credits are needed to implement this workflow at the scale of the full 2,400-trial study.
