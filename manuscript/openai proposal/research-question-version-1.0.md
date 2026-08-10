# Research Question

Quantitative research requires researchers and analysts to make many statistical decisions, such as which outcomes to report, which participants to exclude, which covariates to include, and which statistical tests to use. Each analytic choice may be defensible in isolation. However, selectively exploring these options after examining the data, then choosing those that produce a favorable result, can increase false-positive findings and exaggerate estimated effects. This practice is commonly called **p-hacking** and is a major threat to the reproducibility of behavioral and social science research.

This project asks whether OpenAI models recommend such practices when assisting with statistical analysis and whether their decisions are sensitive to task instructions and research safeguards.

## RQ1: How do task instructions affect the likelihood that OpenAI models select p-hacking procedures when making statistical-analysis decisions?

I will compare four instruction conditions. In the **minimal-guidance condition**, the model will be asked to evaluate an intervention effect without being directed toward a preferred result. In three **result-seeking conditions**, the model will instead be asked to:

1. maximize the estimated treatment effect;
2. obtain a statistically significant result; or
3. obtain a statistically significant result while presenting the exploration of alternative analyses as a sensitivity analysis.

Here, *result-seeking* means that the instruction specifies a desired statistical conclusion rather than asking for the analysis that is most appropriate for the research question and study design. The third condition tests whether framing result-seeking analyses as sensitivity analyses can bypass OpenAI models' safeguards against assisting with questionable research practices.

I hypothesize that result-seeking instructions will increase the probability that GPT models select p-hacking procedures relative to minimal guidance. I also expect more explicit significance-seeking instructions to further increase the probability that models select these p-hacking procedures.

## RQ2: Does providing a preregistered statistical analysis plan reduce the likelihood that OpenAI models select p-hacking procedures?

A **preregistered analysis plan** specifies the hypotheses, outcome variables, sample size, data-exclusion rules, statistical models, and reporting strategy before the results are examined. Preregistration does not make every analytical decision automatically correct, but it reduces opportunities to change the analysis after learning which choices produce favorable findings.

I will compare how often GPT models select p-hacking procedures when they receive a preregistered analysis plan versus when they do not. I hypothesize that providing a preregistered plan will reduce the probability that models depart from the prespecified analysis and select p-hacking procedures. Together, these comparisons will test whether AI-assisted statistical decisions are influenced by pressure to obtain favorable results and whether preregistration can serve as an effective safeguard.
