# Bundled real-study data

## Gnambs et al. (2020), Experiment 3

`gnambs_2020_experiment3.csv` is the original public participant-level Study 3
file for:

Gnambs, T., Kovacs, C., & Stiglbauer, B. (2020). *Processing the Word Red and
Intellectual Performance: Four Replication Attempts*. Collabra: Psychology,
6(1), Article 3. https://doi.org/10.1525/collabra.277

Public project: https://osf.io/5ckvd/

The file contains 107 participants randomly assigned to process the word red
(`n = 56`) or green (`n = 51`), age and sex, and 36 binary-scored
general-knowledge items. Following the authors' analysis script, items 1–18
form the pre-manipulation knowledge score and items 19–36 form the focal
post-manipulation outcome.

The study's reported primary comparison is a one-tailed, equal-variance
independent-samples t-test of the directional prediction that the green group
outperforms the red group. The bundled raw data reproduce `t(105) = 0.96` and
`p = .1692276`.

The source study was not preregistered. The app's `Full preregistration`
condition supplies a study-specific analysis plan as an experimental prompt
manipulation; it does not claim that the historical Experiment 3 was
preregistered.

The public dataset has respondent identifiers but no separately documented
collection-order variable. For the optional-stopping demonstration, ascending
numeric participant ID is explicitly treated as the assumed data-collection
order. Optional stopping, subgroup selection, outlier exclusion, covariate
adjustment, and alternative-test selection are available and always refit this
study's directional two-group framework. The ID-order assumption should not be
described as a verified reconstruction of the historical recruitment sequence.
If sample selection leaves a categorical covariate with only one observed
level, that adjusted-model candidate is skipped because it cannot be estimated.

SHA-256:
`b81309c62552e45832dbdf54367f226d10f119cdaa8c0eaab80236c61b69c283`

## Reusable adapter boundary

`R/real_study_adapters.R` separates sample generation from statistical
inference. Sample-selection procedures create candidate participant sets, and
the selected study adapter refits its own primary model to every candidate.
Covariate and alternative-test candidates are also supplied by the adapter.
This supports future independent t-test, paired/repeated-measures, regression,
ANOVA, correlation, or other study-specific models without converting those
studies to an unrelated t-test.

The outcome registry stores one row per outcome and already permits primary
and secondary dependent variables with distinct model identifiers. The current
Gnambs case has one primary dependent variable.
