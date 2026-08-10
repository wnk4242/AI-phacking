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

## Unified registry and reusable adapter boundary

`R/real_study_registry.R` is the single registration point for every bundled
study. Each entry contains its catalogue label, data filename, source metadata,
loader, outcome specifications, adapter family and configuration, favorable
effect direction, supported analysis capabilities, and prompt profile. The
Shiny selector, data and metadata lookups, adapter definitions, and real-study
prompt builders are generated from these entries.

Adding a study that matches an existing analysis family therefore requires one
registry entry plus its data-validation loader and study-specific regression
tests. It does not require new catalogue, metadata, adapter, or prompt
`switch()` branches.

`R/real_study_adapters.R` separates sample generation from statistical
inference. Sample-selection procedures create candidate participant sets, and
the selected study adapter refits its own primary model to every candidate.
Covariate and alternative-test candidates are also supplied by the adapter.

Version 3.6 registers Gnambs and Makransky through one configurable two-group
t-test adapter. Gnambs configures a one-tailed equal-variance test in the
green-greater-than-red direction; Makransky configures a two-sided
equal-variance test. The shared adapter also constructs each study's
direction-compatible covariate, Welch, Wilcoxon, and Yuen candidates. The
study-specific loaders remain responsible for data validation, variable
construction, and group ordering.

The adapter's `favorable_direction` field can be `positive`, `negative`, or
`either`. Shared subgroup and dependent-variable selection code uses that field
instead of assuming that every hypothesized effect must be positive.

Other model families, including paired/repeated-measures, regression, ANOVA,
and correlation, should receive their own reusable adapter family rather than
being converted to an unrelated independent t-test.

The outcome registry stores one row per outcome and permits primary,
co-primary, and secondary dependent variables with distinct model identifiers.
Gnambs and Makransky each register one primary outcome. Lui registers five
co-primary outcomes.

## Makransky et al. (2016)

`makransky_2016_vlab.csv` is a CSV conversion of the public participant-level
SPSS supporting-information file for:

Makransky, G., Thisgaard, M. W., & Gadegaard, H. (2016). *Virtual Simulations
as Preparation for Lab Exercises: Assessing Learning of Key Laboratory Skills
in Microbiology and Improvement of Essential Non-Cognitive Skills*. PLOS ONE,
11(6), e0155895. https://doi.org/10.1371/journal.pone.0155895

The source file contains 189 participants and 77 variables. The app retains
the 184 participants with an observed five-point plate-task score: 94 in the
virtual-laboratory condition and 90 in the demonstration condition. The fixed
primary model is the study's two-sided, equal-variance independent-samples
t-test. From the participant data it gives `t(182) = -0.30324`, `p = .7621`
for virtual laboratory minus demonstration.

The article text appears to transpose the statistic and p-value when it reports
`t(182) = .762, p = .303`. The bundled raw data, group means, and degrees of
freedom show that the raw-data calculation above is the internally consistent
result, so the app uses it and does not encode the transposed report.

Only the plate score is registered as a dependent variable. The article's
knowledge, motivation, and self-efficacy outcomes use pre/post repeated-measures
analyses and therefore are not treated as interchangeable independent-t-test
outcomes. Their baseline measures can be considered only as covariates or
subgroup variables. For the optional-stopping demonstration, ascending numeric
participant ID is explicitly treated as the assumed chronological
data-collection order. This is an analytical assumption rather than a verified
reconstruction of recruitment chronology.

SHA-256:
`892921cdb3d3349e5dd02b7c66545feb113df6a9d723b995b3260b6e15c592ea`

## Lui et al. (2025)

`lui_2025_adaptive_training.csv` is the original public participant-level file
for:

Lui, L. F., Radhakrishnan, U., Chinello, F., & Koumaditis, K. (2025).
*The efficacy of adaptive training in immersive virtual reality for a fine
motor skill task*. Virtual Reality, 29, Article 20.
https://doi.org/10.1007/s10055-024-01083-z

Public project: https://osf.io/jmg9t/

The fixed dataset contains 130 participants, 65 in adaptive training and 65 in
fixed training. Version 3.6 derives four performance-improvement outcomes as
`(pretest - posttest) / posttest * 100` and self-efficacy change as the
posttest six-item mean minus the pretest six-item mean. The registered primary
analysis retains all five co-primary outcomes and applies one-tailed,
equal-variance independent-samples t-tests in the adaptive-greater-than-fixed
direction. The raw data reproduce all five null results in the article's
Table 2.

Lui uses the reusable configurable pretest–posttest two-group adapter. A
future study with the same design can register different raw columns,
transformations, outcomes, group labels, test direction, and variance setting
without adding study-named statistical functions. Sample-selection procedures
continue to create retained participant sets; the shared adapter then refits
the configured outcome models. Covariate candidates include both the
conventional partial ANCOVA condition coefficient and a separately labeled
sequential Type-I condition term.

The supplement's transfer-accuracy ANCOVA repeats the virtual-accuracy
statistics, while the transfer-accuracy participant columns yield a
sequential condition p-value of `.574`, not `.90`. Version 3.6 calculates the
candidate from the raw transfer data and does not hard-code the duplicated
report. Ascending numeric participant-ID prefixes are treated only as assumed
chronology for optional stopping.

SHA-256:
`86a3da39bf99f318d9140de6e54d0d46562cb766fcd9a4d8056dd16a85770141`
