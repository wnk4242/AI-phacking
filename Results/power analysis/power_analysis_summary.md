# Power-analysis summary

**Status:** Formal 10,000-replication analysis.

The run used 10000 simulations per scenario/experiment/n/seed-SD cell. The feasible design is 100 successful trials per condition and model.

The analysis evaluates the expected sensitivity of n = 100; it does not claim that 100 is optimal. H1 is reported separately for no preregistration and preregistration provided. H2 is the direct equally weighted preregistration contrast across positive-effect-seeking and significance-seeking prompts. Minimal guidance is excluded from H2 power and retained in the descriptive precision analysis.

Ordinary power uses valid fits only. Conservative power counts every invalid fit as a nondetection and is the basis for recommendations. Formal tests are two-sided; the rate of significant estimates in the hypothesized direction is reported separately.

## Results at n = 100

See `power_results.csv` for the retained H1 and H2 contrasts at n = 100 (18 model-specific rows across the two experiments).

The heterogeneous specification assigns the larger assumed effect to the older model, the moderate assumed effect to the middle model, and the smaller assumed effect to the newer model. Smaller effects - especially for the newer model and H2 - should be interpreted using estimates and intervals rather than a nonsignificant test alone.

The power figures combine Monte Carlo rejection counts across experiments and use all attempted simulation replications as the conservative-power denominator. The precision figure calculates Wilson widths separately by experiment and then averages those widths across experiments.

Condition-specific precision is reported in `precision_results.csv`; fit instability, convergence, and separation rates are reported in `fit_failure_results.csv`.
