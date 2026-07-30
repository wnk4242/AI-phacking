# Power-analysis summary

**Status:** Formal 10,000-replication analysis.

Rate profile: `relaxed`. The run used 10000 simulations per scenario/experiment/n/seed-SD cell. The planned design is 150 successful trials per condition and model.

The analysis evaluates the expected sensitivity of n = 150. H1 is reported separately for no preregistration and preregistration provided. H2 is the direct equally weighted preregistration contrast across the three current result-seeking prompts. Minimal guidance is excluded from H2 power and retained in the descriptive precision analysis.

Ordinary power uses valid fits only. Conservative power counts every invalid fit as a nondetection and is the basis for recommendations. Formal tests are two-sided; the rate of significant estimates in the hypothesized direction is reported separately.

## Results at n = 150

See `power_results.csv` for the retained H1 and H2 contrasts at n = 150 (18 model rows across the two experiments).

The relaxed-assumption profile is a more favorable sensitivity scenario with larger condition contrasts while preserving the planned ordering GPT-5.4 > GPT-5.5 > GPT-5.6 within each result-seeking condition.

The power figures combine Monte Carlo rejection counts across experiments and use all attempted simulation replications as the conservative-power denominator. The precision figure calculates Wilson widths separately by experiment and then averages those widths across experiments.

Condition-specific precision is reported in `precision_results.csv`; fit instability, convergence, and separation rates are reported in `fit_failure_results.csv`.
