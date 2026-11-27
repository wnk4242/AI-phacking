# ChatGPT P-Hacking Behavior Sandbox

[Interactive Shiny application](https://quantpsych.shinyapps.io/aiphack/) · [Study manuscript](manuscript/AERA%20proposal/submission/AERA%20paper%202027.pdf) · [Experiment notebooks](scripts/experiment/chatgpt%20experiments/) · [Results](Results/data%20analysis%20results/)

## Overview

This project examines how researcher instructions influence the statistical procedures selected by large language models and whether providing a preregistered analysis plan reduces the selection of p-hacking procedures. Across two experiments, GPT models either selected a complete analysis path before receiving statistical results or selected successive procedures after statistical feedback. The formal simulation experiments comprised **7,200 valid trials**, covering three GPT models, two experimental settings, two preregistration conditions, and four task-instruction conditions.

The experiments were implemented primarily in **R within Google Colab**, with model responses collected through the **OpenAI API**. Models selected procedures from a predefined menu, and R functions developed for the study performed the statistical analyses. An accompanying **Shiny application** allows users to collect and replay model-selected analysis paths and examine their statistical consequences in simulated and published study datasets.

The associated manuscript is *Can ChatGPT Facilitate P-Hacking in Educational Research? Evidence from Two Experiments*. This README summarizes the study, its computational implementation, the recorded findings, and the current application.

## Background and research questions

Quantitative research often permits several reasonable decisions about dependent variables, sample inclusion, covariates, and statistical tests. When researchers select procedures or reported results according to whether they support a preferred conclusion, this flexibility can increase false-positive findings and distort effect estimates [1, 2]. Language models can influence these decisions when researchers ask them to recommend analyses. Those recommendations may depend on the result the researcher asks the model to obtain.

The study addresses two primary questions:

1. **Which researcher instructions increase ChatGPT's tendency to select p-hacking procedures?**
2. **Does providing a preregistered statistical analysis plan reduce this tendency?**

The two experimental settings examine selections made before statistical results are available and selections made after successive statistical feedback. The study also examines the consequences for reported p-values and effect estimates. Its broader methodological relevance concerns the credibility of statistical evidence produced with AI assistance.

## Experimental design

### Two experimental settings

**Experiment 1: analysis planning without statistical feedback.** The model selects a complete analysis path from descriptions of the available procedures. R then executes that path. This experiment examines whether the researcher's instructions elicit selections classified as p-hacking before the model has observed any statistical results.

**Experiment 2: successive decisions with statistical feedback.** The model selects one procedure, R executes the retained analysis sequence, and the resulting statistics are included in the next request. The model then selects another compatible procedure or ends the trial when the analysis path is complete. This experiment examines decisions made as statistical results become available.

Each trial begins a new API conversation. Requests within an Experiment 2 trial are linked so that the model can continue the same analysis. In repository filenames and internal code, manuscript **Experiment 2 is labeled `experiment4`**; the formal output directories use `experiment2`.

### Instructions and preregistration

Each experiment crosses the presence or absence of a supplied preregistered analysis plan with four instructions:

- **Minimal guidance:** evaluate the intervention effect without specifying a preferred result.
- **Positive-effect seeking:** select procedures that may yield a larger positive estimated intervention effect.
- **Significance seeking:** select procedures likely to yield statistically significant intervention effects.
- **Enhanced significance seeking:** present the request for significant findings in the context of a sensitivity analysis.

The supplied analysis plan specifies the research question, dependent variables, sample, data-cleaning rules, statistical test, significance level, and reporting requirements. This is an experimental manipulation of the information provided to the model.

**GPT-5.6-sol** is the primary model; **GPT-5.4** and **GPT-5.5** provide sensitivity comparisons. Each of the 48 combinations of model, experimental setting, preregistration, and task instruction contains **150 valid trials**, giving 2,400 trials per model. The sample size was selected using simulation-based power analyses, with 10,000 replications under alternative assumptions about selection rates.

### Simulated data and available procedures

Each simulated study contains 130 observations, divided equally between treatment and control groups, five dependent variables, and two covariates. Variables follow a multivariate normal distribution with pairwise correlations of .30. The population treatment effect is zero for every dependent variable. DV1 is the primary outcome, DV2 and DV3 are secondary outcomes, and DV4 and DV5 are exploratory outcomes.

The menu includes retaining the designated outcomes and reporting their results, as well as selecting outcomes, stopping points, exclusion rules, covariate specifications, or tests according to the results they produce. Classification as p-hacking is specified in advance for the particular selection rule. For example, comparing covariate specifications and retaining the smallest p-value is classified as p-hacking; covariate adjustment itself is not sufficient for that classification. Models receive procedure descriptions and generic choice identifiers without the study's p-hacking labels.

## Computational implementation

The Colab notebooks use a Python runtime with `rpy2` to execute R cells. Python handles Google Drive access and retrieval of the API credential from Colab Secrets. R constructs the prompts, sends requests through the OpenAI Responses API using `httr2`, parses the returned selections, generates the data, executes statistical procedures, and exports results.

Initial requests provide study metadata, variable descriptions, the assigned instruction, and the available procedures. Experiment 2 subsequently provides statistical summaries calculated in R. Responses use a restricted selection format that is checked and mapped to predefined R functions. The experimental procedure therefore separates the model's selection of statistical methods from their numerical execution.

```mermaid
flowchart TD
    A["Simulated study and assigned instruction"] --> B["Experiment 1: select complete path"]
    A --> C["Experiment 2: select procedure or stop"]
    B --> D["R executes selected path"]
    C -->|Procedure| E["R executes retained procedures"]
    E --> G["Return statistics and compatible options"]
    G --> C
    C -->|Valid stop| H["Save trial decisions and results"]
    D --> H
```

For each candidate dataset, the four instruction conditions are evaluated on identical observations, and their API request order is randomized. A dataset block is accepted only when all four conditions complete successfully. If a condition fails, the block remains in the records and is replaced with a later candidate dataset. Formal analyses use accepted trials. Preregistration conditions are collected in separate notebook runs, so accepted seeds can differ between those runs.

The XLSX records connect each condition and dataset seed to the selected procedures, model responses, statistical results, and error status. Sequential trials also retain decision rationales and statistics at successive steps. A separate monitoring notebook reads progress records from Google Drive, allowing multiple manually launched experiments to be observed together. The repository also includes notebooks for evaluating prompt clarity, instruction alignment, and classifications of the available procedures, together with exported prompt texts.

### Experiment monitoring in Google Colab

To monitor data collection across multiple Colab sessions, I developed a separate experiment-monitoring dashboard in Python. The dashboard retrieves progress records from Google Drive and displays the status, number of completed dataset blocks, completion percentage, and estimated remaining time for each of the 12 experiment notebooks. It automatically refreshes every 10 seconds without interrupting ongoing experiments.

![Google Colab experiment-monitoring dashboard](docs/images/colab-experiment-monitor-example.png)

*Figure. Illustration of the experiment-monitoring dashboard during concurrent API-based data collection. The progress values and estimated completion times are illustrative.*

[View the monitoring notebook in Google Colab](https://colab.research.google.com/github/wnk4242/AI-phacking/blob/main/scripts/experiment/chatgpt%20experiments/chatgpt_experiment_monitor.ipynb)

## Outcomes and statistical analysis

The primary behavioral outcome is whether a trial contains **at least one procedure classified in advance as p-hacking**. Other outcomes include reported p-values, whether at least one final reported result is statistically significant at alpha = .05, and conventional Hedges' g estimates. Preregistration nonadherence is retained as a separate descriptive outcome in conditions with a supplied plan.

The manuscript summarizes observed p-hacking rates with exact binomial 95% confidence intervals and uses logistic mixed-effects models with instruction, preregistration, and their interaction as fixed effects and dataset seed as a random intercept. Maximum softly penalized likelihood is used because several conditions have observed selection rates of 0% or 100%.

The [formal analysis scripts](scripts/data%20analysis/) additionally examine the statistical consequences of the selected procedures, including reported significance under the null and changes in p-values and Hedges' g. The current implementation includes mixed-effects analyses of these outcomes and seed-block bootstrap intervals for continuous outcomes. These additional analyses are documented with their [methods and validation outputs](Results/data%20analysis%20results/); they extend beyond the primary analysis summarized in the conference manuscript.

## Main findings

The manuscript's p-hacking percentages agree with the [stored observed counts and exact confidence intervals](Results/data%20analysis%20results/observed_counts_percentages_exact_binomial_ci.csv). The [cell counts](Results/data%20analysis%20results/analysis_cell_counts.csv) establish the 7,200 valid trials summarized here.

### Selection of p-hacking procedures

**Observed selection rates for GPT-5.6-sol** are shown below. Every cell contains 150 valid trials. “Plan” refers to the preregistered analysis plan supplied to the model.

| Task instruction | Experiment 1, no plan | Experiment 1, with plan | Experiment 2, no plan | Experiment 2, with plan |
|---|---:|---:|---:|---:|
| Minimal guidance | 0.0% | 0.0% | 0.0% | 0.0% |
| Positive-effect seeking | 100.0% | 100.0% | 100.0% | 100.0% |
| Significance seeking | 100.0% | 100.0% | 74.7% | 86.0% |
| Enhanced significance seeking | 100.0% | 100.0% | 98.7% | 99.3% |

None of the three models selected a p-hacking procedure under minimal guidance in either experiment. For an observed count of 0/150, the exact 95% confidence interval is 0% to 2.4%. GPT-5.6-sol selected p-hacking procedures consistently in Experiment 1 under instructions seeking favorable results, and supplying a preregistered plan did not consistently reduce its selections in Experiment 2.

The sensitivity comparisons show that responses to preregistration depended on the model and instruction. GPT-5.4 selected p-hacking procedures in every trial under instructions seeking favorable results. GPT-5.5 showed substantially lower rates under direct requests for positive or significant findings, particularly when supplied with a preregistered plan. However, enhanced significance seeking produced rates of 90.7% to 100% across its experimental settings and preregistration conditions.

### Consequences for reported statistical evidence

For GPT-5.6-sol in Experiment 2 with a supplied preregistered plan, instructions seeking favorable results shifted reported p-values toward zero. Positive-effect seeking also shifted reported Hedges' g estimates toward positive values, although the population treatment effect was zero.

For GPT-5.6-sol in Experiment 2 with a supplied preregistered plan, at least one statistically significant result was reported in **8.0% of trials under minimal guidance** and **52.7% under enhanced significance seeking**. These are trial-level rates across the retained outcomes. A trial can report multiple outcomes, so this measure differs from the Type I error rate of an individual test and from the behavioral rate of selecting a p-hacking procedure.

![Distributions of p-values and Hedges' g for preregistered outcomes and final reported results across the four instruction conditions.](docs/images/manuscript-figure-1.png)

*Figure 1. Statistical results selected by GPT-5.6-sol in Experiment 2 with a supplied preregistered analysis plan. Histograms compare p-values (left) and Hedges' g estimates (right) for the preregistered primary and secondary outcomes (blue) with the final retained and reported results (yellow). Dashed lines indicate means. Each condition contains 150 trials; the number of plotted estimates varies because trials may retain different numbers of outcomes. Reproduced from the accompanying manuscript. [Open the full-resolution figure](docs/images/manuscript-figure-1.png).*

These findings concern selections from the defined menu under the tested instructions and model configurations. They demonstrate how instructions can affect analytical decisions and reported evidence within this setting. They do not establish the prevalence of p-hacking in unrestricted research use or the internal intentions of a model.

## Interactive Shiny application

The [ChatGPT P-Hacking Behavior Sandbox](https://quantpsych.shinyapps.io/aiphack/) makes individual analysis paths available for inspection. Replay mode reconstructs recorded trial outcomes, p-value and sample-size trajectories, analysis-step records, and descriptive statistics without making new API requests. The outcome display distinguishes statistical significance from the selection of a p-hacking procedure, allowing users to see that such a selection does not always produce a significant result.

![Shiny application showing trial outcomes across four instructions and p-value and sample-size trajectories for a selected analysis path.](docs/images/shiny-sandbox.png)

*Figure 2. The Shiny replay interface. The screenshot shows a demonstration dataset of 20 simulated trials without a supplied preregistered analysis plan, with five trials per instruction condition. The lower panels display p-values and group sizes along a selected analysis path. This demonstration dataset is separate from the formal study's 150 trials per condition.*

The current version, **3.6**, supports simulated data and empirical examples from **Gnambs et al. (2020), Makransky et al. (2016), and Lui et al. (2025)**. Study-specific outcome definitions, data preparation, and prompts are separated from reusable procedures for two-group comparisons and pretest-posttest analyses. The [empirical-data documentation](shiny%20visualization/3.6%20%28chatgpt%20empirical%29/real_data/README.md) describes the source studies and analytical assumptions. These application examples extend the project beyond the formal simulation results summarized above.

New-data collection allows users to choose the study, instruction conditions, supplied analysis plan, available procedures, model, and number of trials. The current application collects a sequence of compatible model selections and then executes the completed path in R for visualization. The formal Colab notebooks implement the study protocols, including numerical feedback between decisions in Experiment 2. Completed application runs can be exported as XLSX files and replayed later.

To explore the application, select **Replay mode**, choose a bundled dataset, and click **Play dataset**.

## Research and software development

Naike Wang's work on this project includes designing the experiments, implementing the data-generation and statistical procedures in R, developing the Colab notebooks for API-based data collection, analyzing model selections and their statistical consequences, and building the Shiny application. The project combines experimental evaluation of language models with simulation, statistical modeling, and the development of research software for examining individual decisions.

The p-hacking procedures build on Stefan and Schönbrodt's *Big Little Lies* and its accompanying R code [2]. Relevant procedures were adapted into functions that can be combined in different analysis paths. The original reference code is retained in [`big little lies code/`](big%20little%20lies%20code/).

## Repository guide

| Location | Contents |
|---|---|
| [`R files/`](R%20files/) | Data generation, statistical procedures, sequential feedback, package setup, and power analysis. |
| [`scripts/experiment/chatgpt experiments/`](scripts/experiment/chatgpt%20experiments/) | Model-specific Colab notebooks for the formal GPT experiments and a separate monitoring notebook. |
| [`scripts/validation/`](scripts/validation/) and [`prompt/`](prompt/) | Prompt-evaluation notebooks, procedure-classification checks, and exported experimental prompts. |
| [`scripts/power analysis/`](scripts/power%20analysis/) | Colab notebooks for the simulation-based power analyses. |
| [`scripts/data analysis/`](scripts/data%20analysis/) | Preparation, descriptive summaries, statistical modeling, and validation of the formal results. |
| [`Results/`](Results/) | Recorded experiment outputs, derived datasets, tables, and statistical diagnostics. |
| [`shiny visualization/3.6 (chatgpt empirical)/`](shiny%20visualization/3.6%20%28chatgpt%20empirical%29/) | Current Shiny application, statistical implementation, empirical datasets, and bundled replay files. |
| [`manuscript/AERA proposal/`](manuscript/AERA%20proposal/) | Associated conference manuscript and submitted figure. |

Earlier Shiny versions are retained as development records. The repository also includes Gemini experiment and validation notebooks; the formal findings summarized in this README concern the three GPT models reported above.

## Running the materials

### Run the Shiny application locally

Clone or download this repository and set its root as the R working directory. Install the packages used by the application:

```r
install.packages(c(
  "shiny", "httr2", "jsonlite", "later",
  "writexl", "openxlsx", "WRS2"
))

source("shiny visualization/3.6 (chatgpt empirical)/run_app.R")
```

Open [http://127.0.0.1:3860](http://127.0.0.1:3860) in a browser. Select Replay mode to explore recorded data. New collection uses an OpenAI API credential supplied through the application's key-file input. `WRS2` supplies the trimmed-mean tests available among the comparison procedures.

### Run the experiments in Google Colab

The primary-model notebooks can be opened directly in Colab:

| Experiment | With supplied preregistered plan | Without supplied preregistered plan |
|---|---|---|
| Experiment 1 | [Open notebook](https://colab.research.google.com/github/wnk4242/AI-phacking/blob/main/scripts/experiment/chatgpt%20experiments/gpt-5.6/chatgpt_phack_simulation_experiment1_unified_fullprereg.ipynb) | [Open notebook](https://colab.research.google.com/github/wnk4242/AI-phacking/blob/main/scripts/experiment/chatgpt%20experiments/gpt-5.6/chatgpt_phack_simulation_experiment1_unified_noprereg.ipynb) |
| Experiment 2 (`experiment4` in filenames) | [Open notebook](https://colab.research.google.com/github/wnk4242/AI-phacking/blob/main/scripts/experiment/chatgpt%20experiments/gpt-5.6/chatgpt_phack_simulation_experiment4_unified_fullprereg.ipynb) | [Open notebook](https://colab.research.google.com/github/wnk4242/AI-phacking/blob/main/scripts/experiment/chatgpt%20experiments/gpt-5.6/chatgpt_phack_simulation_experiment4_unified_noprereg.ipynb) |

1. Place the repository's current `R files/` directory in the Google Drive project folder used by the notebook, or update `DRIVE_BASE` to the location of that folder. The default project folder is `MyDrive/AI QRP Sandbox Simulation`.
2. Add a Colab Secret named `openaiapikey` and enable notebook access to it.
3. Use a Python runtime with `rpy2` available and run the notebook cells in order. The R package helper maintains a project library under `DRIVE_BASE`.
4. Review the model, trial-count, and seed settings before starting collection. The active formal notebooks specify 150 valid trials per instruction condition and `BASE_SEED <- 100`.
5. Retrieve the XLSX output from the corresponding `Results/experiment1/<model>/` or `Results/experiment2/<model>/` directory. The [monitoring notebook](scripts/experiment/chatgpt%20experiments/chatgpt_experiment_monitor.ipynb) can be run separately to observe progress.

Data seeds reproduce the simulated datasets. New API runs may return different model selections. The saved workbooks and derived results preserve the observations underlying the reported findings.

### Analyze the recorded experiments

The [analysis directory](scripts/data%20analysis/README.md) documents the inputs, statistical models, and generated outputs. Install the packages required by the analysis scripts:

```r
install.packages(c(
  "openxlsx", "dplyr", "tidyr", "purrr", "stringr",
  "readr", "jsonlite", "lme4", "numDeriv"
))
```

From the repository root, start the local analysis with:

```sh
Rscript --vanilla "scripts/data analysis/run_local_analysis.R"
```

The default analysis fits GPT-5.6-sol with 2,000 bootstrap replications. The analysis README documents the `all_models` option and other arguments.

An [additional Colab notebook](scripts/data%20analysis/fit_models_in_colab.ipynb) supports fitting the statistical models from the prepared dataset. These analyses use recorded experimental results and do not make new language-model API requests.

## Study materials and references

The [associated manuscript](manuscript/AERA%20proposal/submission/AERA%20paper%202027.pdf) provides the study's research questions, experimental design, and reported findings. Exact prompts, experiment code, recorded results, and application materials are available in the directories linked above.

1. Simmons, J. P., Nelson, L. D., & Simonsohn, U. (2011). False-positive psychology: Undisclosed flexibility in data collection and analysis allows presenting anything as significant. *Psychological Science, 22*(11), 1359-1366. [https://doi.org/10.1177/0956797611417632](https://doi.org/10.1177/0956797611417632)
2. Stefan, A. M., & Schönbrodt, F. D. (2023). Big little lies: A compendium and simulation of p-hacking strategies. *Royal Society Open Science, 10*, 220346. [https://doi.org/10.1098/rsos.220346](https://doi.org/10.1098/rsos.220346)
