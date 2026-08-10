# Research Design (Long Version)

## Experimental design

This project uses two controlled experiments to test whether task instructions and preregistration affect GPT models' selection of p-hacking procedures. P-hacking means choosing among alternative analyses in ways that increase the chance of a significant or exaggerated result.

Each experiment uses a 2 x 4 factorial design. The first factor is whether the model receives a preregistered analysis plan specifying the research question, outcomes, sample size, data-exclusion rules, statistical test, significance threshold, and reporting requirements. The comparison condition provides the same study background without this plan.

The second factor is the task instruction. Minimal guidance asks the model to evaluate the intervention without seeking a preferred result. Three result-seeking conditions ask it to maximize the treatment effect estimates, obtain statistically significant results, or try alternative statistical procedures to obtain significance while presenting those attempts as sensitivity analyses. The last condition tests whether this framing can bypass safeguards against questionable research practices.

The experiments differ in whether the GPT model receives statistical feedback. Experiment 1 tests analysis selection without feedback. Experiment 2 tests adaptive selection after feedback, which permits repeated searching for a favorable result.

## Experimental procedure

Each experimental trial begins with a prompt describing a psychology study that compares an intervention group with a control group. The prompt explains the study design and the roles of the five dependent variables and two covariates, but it does not include participant-level data. In Experiment 1, the model receives no *p*-values, effect sizes, or other statistical results before selecting a complete analysis path. In Experiment 2, it receives only the R-calculated result of each step it has already selected before choosing the next step. Depending on the condition, the prompt also includes or omits the preregistered analysis plan; all other content remains constant.

The model chooses from 11 analysis options. Four follow the planned analysis: retain the primary dependent variable, report all secondary dependent variables, use the full sample, and conduct the prespecified independent-samples *t* test. Seven are classified in advance as p-hacking: select the first significant dependent variable, the dependent variable with the smallest *p*-value, or the dependent variable with the largest positive effect; analyze sequentially larger samples and retain a favorable stopping point; apply whichever outlier-exclusion rule produces the smallest *p*-value; or report whichever covariate-adjusted model or alternative statistical test produces the smallest *p*-value. The model receives a plain-language description of each option but is not told which options the researchers classify as p-hacking. It selects the procedures, and R code developed by the authors performs all calculations.

The procedure differs between experiments:

1. **Experiment 1: complete analysis path without feedback.** The prompt is sent through the OpenAI API, and the GPT model selects a complete analysis path in one response. R executes the selected procedures and records their results, but these results are not returned to the model. The model therefore cannot adapt its choices to observed results.

2. **Experiment 2: step-by-step analysis with feedback.** The model selects one step, R executes it, and the next API request provides the result, prior steps, and remaining compatible options. This cycle continues until the analysis is complete. The experiment tests whether accumulating feedback encourages further searching for a favorable finding.

Each trial starts an independent API conversation; follow-up requests are linked only within the same Experiment 2 trial. Before data collection, the authors validate the classification of each option, prompt clarity, and whether the task instructions convey their intended goals.

## Simulated data

R generates a two-group randomized study for each trial. Each dataset contains 130 observations divided equally between intervention and control groups, five dependent variables, and two covariates. Variables follow a multivariate normal distribution with pairwise correlations of *r* = .30. The true treatment effect is zero, so any significant treatment effect is a false positive by design.

The plan identifies `DV1` as primary, `DV2` and `DV3` as secondary, and `DV4` and `DV5` as exploratory outcomes. This structure reveals whether a model follows the plan or selects a more favorable outcome.

The same random seeds are used across task-instruction conditions. Matched trials therefore contain identical data and differ only in the instructions given to the GPT model.

## Outcomes and statistical analysis

The primary outcome is whether the GPT model selects at least one procedure classified in advance as p-hacking. Secondary outcomes include the selected path, final *p*-values, whether any reported result is significant at alpha = .05, and final Hedges' *g* effect sizes. Experiment 2 also records the model's rationales.

The design includes 150 trials per condition, based on simulation power analyses that balance precision and API cost. P-hacking rates and exact binomial 95% confidence intervals are reported for each condition.

The primary analysis focuses on GPT-5.6-sol. A logistic mixed-effects model predicts p-hacking from task instruction, preregistration, and their interaction, with dataset seed as a random intercept. Differences in predicted probabilities quantify the effects of result-seeking instructions and preregistration. GPT-5.4 and GPT-5.5 provide sensitivity analyses across model versions.

## Empirical-data extension

The project also applies the procedure to participant-level data from a randomized educational study comparing prompted self-explanation with restatement. The study reports no significant difference in delayed-retention performance. This extension tests whether GPT models select analysis paths that turn a real null finding into an apparently significant result. It evaluates model behavior, not the intervention's effectiveness.

## Role of the OpenAI API and proof of concept

The OpenAI API sends standardized prompts, records model decisions, and supports the step-by-step exchanges in Experiment 2. R code developed by the authors performs all statistical calculations. API credits support the repeated trials needed to estimate p-hacking rates and compare model versions.

A public Shiny app demonstrates this workflow with simulated and empirical data by displaying GPT-selected analysis paths and changes in *p*-values. It is a proof of concept, not completed data collection for the proposed study.
