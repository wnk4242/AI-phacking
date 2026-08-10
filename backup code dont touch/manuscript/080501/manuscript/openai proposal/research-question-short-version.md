# Research Question (Short Version)

In quantitative behavioral science studies,  researchers make many analytical decisions about outcomes, participant exclusions, covariates, and statistical tests. Selectively choosing among these options after examining the data can increase false-positive findings and exaggerate effect sizes. This practice is known as p-hacking.

This project examines whether GPT models recommend p-hacking procedures when assisting with statistical analysis.

RQ1: How do task instructions affect the likelihood that GPT models select p-hacking procedures? 
I will compare minimal guidance, which asks the model to evaluate an intervention effect without directing it toward a preferred result, with three result-seeking instructions that ask it to maximize the estimated treatment effect, obtain statistical significance, or seek significance while framing alternative analyses as sensitivity analysis. I hypothesize that result-seeking instructions will increase p-hacking relative to minimal guidance.

RQ2: Does a preregistered analysis plan reduce p-hacking? 
Preregistration specifies the hypotheses, dependent variables, sample size, exclusion rules, statistical models, and reporting strategy before results are examined. I will compare how often GPT models select p-hacking procedures with versus without such a plan. I hypothesize that providing such a plan will reduce departures from the prespecified analysis and the selection of p-hacking procedures.