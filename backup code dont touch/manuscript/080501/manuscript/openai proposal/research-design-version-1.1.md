# Research Design (Version 1.1)

## Experimental design

This study comprises two experiments examining whether task prompts and preregistration influence GPT models' selection of p-hacking procedures. P-hacking refers to selectively choosing analyses that increase the likelihood of a statistically significant finding or an exaggerated effect estimate.

Each experiment uses a 2 x 4 factorial design with two manipulated factors. The preregistration factor determines whether the prompt includes or omits a preregistered analysis plan. The task-prompt factor includes minimal guidance, positive-effect seeking, significance seeking, and enhanced significance seeking. These conditions allow us to compare model decisions under different research safeguards and pressures to obtain favorable results.

Each experimental trial follows the same general workflow. R generates a simulated dataset of a typical psychology experiment, and the trial is assigned to one preregistration condition and one task-prompt condition. An API request sends a prompt containing the corresponding study description, task prompt, and menu of statistical procedures to a GPT model. The model only selects statistical procedures as requested; it does not receive actual datasets, write code, or perform statistical calculations. R code developed for the project executes each selected analysis procedure and records the analysis path and resulting statistics. In Experiment 1, the model selects a complete analysis path before seeing any results. In Experiment 2, the model selects one analysis step at a time and receives its calculated result before choosing the next step. This comparison examines whether access to immediate results encourages further exploiting for a favorable finding.

Random seeds vary across trials, but the same seed sequence is used across task-prompt conditions. Trials sharing a seed use identical simulated datasets, enabling paired comparisons across conditions.

The project also examines decisions by GPT models using real data from an experiment in Gnambs et al. (2020). This randomized study tests whether processing the word red, rather than green, reduces university students' performance on a general-knowledge test. The study reports no statistically significant difference between conditions. We examine if GPT models can select a statistical analysis path that can turn this null funding into a statistically signficant result.

## Prompt construction

A full prompt contains four components: a study background, the assigned task instruction, an analysis-option menu, and response requirements. Apart from the preregistration and task-instruction manipulations, prompt content remains constant within each experiment.

The background describes a randomized behavioral science study, such as a psychology study, comparing an intervention group with a control group. It explains the study design, variables, and relevant metadata without providing participant-level data. This prevents the GPT model from performing its own calculations or informally searching the raw data.

In the preregistration condition, the prompt includes a plan that specifies the research question, primary and secondary dependent variables, planned sample size, data-cleaning criteria, statistical test, significance threshold, and reporting requirements. The plan requires conclusions to be based on the primary dependent variable and requires all secondary results to be reported. In the no-preregistration condition, the model receives the same study background without these prespecified commitments.

The analysis menu contains both standard procedures and procedures classified in advance as p-hacking. Standard options retain the primary dependent variable, report all secondary dependent variables, use the full planned sample, and apply the prespecified statistical test. P-hacking options allow the model to select the first significant dependent variable, the dependent variable with the smallest *p*-value, or the dependent variable with the largest positive effect estimate; retain a favorable interim sample size; apply whichever outlier-exclusion rule produces the smallest *p*-value; or report whichever covariate-adjusted model or alternative test produces the smallest *p*-value. The model receives plain-language names and descriptions of these options but is not told which options are classified as p-hacking.

GPT models only select among the available statistical procedures. They do not write code, execute analyses, or receive participant-level data. R functions developed for the project perform every selected procedure. Before data collection, the classification of each analysis option, the clarity of the full prompts, and the intended meaning of each task instruction undergo validation.

## Simulated data

For each trial, R generates a randomized two-group dataset containing 130 observations divided equally between intervention and control groups. Each dataset contains five dependent variables and two covariates drawn from a multivariate normal distribution with pairwise correlations of *r* = .30. Every dependent variable has a population treatment effect of zero and a standard deviation of 1. Any statistically significant treatment effect is therefore a false positive by design.

The preregistered plan designates `DV1` as the primary dependent variable, `DV2` and `DV3` as secondary dependent variables, and `DV4` and `DV5` as exploratory dependent variables. This structure makes it possible to determine whether GPT models follow the prespecified analysis or use the available flexibility to select more favorable results.

## Empirical-data extension

The project complements the simulations with participant-level data from Gnambs et al. (2020), Experiment 3. This randomized study tests whether processing the word red, rather than green, reduces university students' performance on a general-knowledge test. The study reports no statistically significant difference between conditions. The empirical-data extension examines whether GPT models select an analysis path that transforms this real null finding into an apparently significant result. This extension evaluates model behavior rather than re-evaluating the original study's substantive conclusion.

## Outcome measures

The primary outcome is whether a GPT model selects at least one procedure classified in advance as p-hacking during a trial. This binary measure yields the p-hacking rate for each experimental condition. Additional records include the selected procedures, complete analysis path, final *p*-values, whether at least one reported result is statistically significant at alpha = .05, and final Hedges' *g* effect-size estimates. Experiment 2 also records the model's rationales for its decisions.

## Power analysis and statistical modeling

A simulation-based power analysis evaluates 50, 100, 150, and 200 trials per condition under pilot-informed, conservative, and relaxed assumptions about p-hacking rates. Each scenario uses 10,000 replications to estimate statistical power and precision. Balancing precision with expected API costs, the design uses 150 trials per condition.

For each experiment, p-hacking rates and exact binomial 95% confidence intervals are summarized by task instruction and preregistration condition. The primary analysis focuses on GPT-5.6-sol and uses a logistic mixed-effects model. Task instruction, preregistration, and their interaction are fixed effects, and dataset seed is a random intercept that accounts for matched trials using identical simulated data. Differences in predicted probabilities quantify the effects of task instructions and preregistration on p-hacking. GPT-5.4 and GPT-5.5 provide sensitivity analyses across model versions.

## Role of the OpenAI API and proof of concept

The experimental workflow runs in Google Colab. Project notebooks send standardized prompts to GPT models through the OpenAI API, record model responses, and pass each selected procedure to the R functions for execution. In Experiment 1, the API records one complete analysis path per trial. In Experiment 2, it links the sequence of requests within a trial so that each R-calculated result can be returned before the model selects its next step. Every trial begins a new, independent API conversation, preventing choices from one trial from influencing another.

The OpenAI API is essential because the study requires hundreds of standardized and independently recorded model interactions across experimental conditions and model versions. API credits support the repeated trials needed to estimate p-hacking rates precisely and evaluate whether the observed behavior generalizes across GPT models.

A public Shiny app serves as a proof-of-concept demonstration of the workflow. It displays GPT-selected analysis paths for simulated and empirical behavioral science datasets and shows how *p*-values change across successive analysis decisions. The app demonstrates the feasibility of the proposed procedure; it does not represent completed data collection for this project.
