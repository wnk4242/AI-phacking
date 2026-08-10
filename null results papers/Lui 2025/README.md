# Lui et al. (2025) source audit

Paper: Lui, L. F., Radhakrishnan, U., Chinello, F., & Koumaditis, K. (2025).
"The efficacy of adaptive training in immersive virtual reality for a fine
motor skill task." *Virtual Reality, 29*, Article 20.

- DOI: https://doi.org/10.1007/s10055-024-01083-z
- Official OSF project: https://osf.io/jmg9t/
- Files downloaded from OSF on 2026-07-28.

## Original files

| File | OSF identifier | SHA-256 |
|---|---|---|
| `dataset.csv` | `5q7a4` | `86a3da39bf99f318d9140de6e54d0d46562cb766fcd9a4d8056dd16a85770141` |
| `list_of_variables.pdf` | `sxarg` | `2130505fec3f6280eeaa0c054f83bf47f156b237bac82914603ec854201e4fea` |
| `Preregistration AsPredicted #123141.pdf` | `wqyjt` | `b6d8db095d932fe2ee92a35f385e61cf6d95e5c1ae927c1bfb0272f9af5f73a9` |
| `Supplementary analyses.pdf` | `nwt7h` | `a5daeaf0ed7cc1834dc9f1e4b36000a9675e5548ea3c460db14a7803e4a89c99` |

The dataset has 130 participant rows and 99 columns: 65 participants in
adaptive training (`Condition == "A"`) and 65 in fixed training
(`Condition == "C"`). The five preregistered outcomes have complete data, and
none of the four performance denominators is zero.

## Published outcome construction

The four performance outcomes reproduce Table 2 when calculated as:

```text
percentage improvement = (pretest - posttest) / posttest * 100
```

This posttest-denominator formula is empirically confirmed by the published
group means and standard deviations. It is important because a conventional
pretest-denominator percentage change does not reproduce Table 2.

The self-efficacy outcome is:

```text
self-efficacy change =
  mean(SET2Q1, ..., SET2Q6) - mean(SET1Q1, ..., SET1Q6)
```

The preregistered primary analyses are five one-tailed, equal-variance
independent-groups t-tests in the direction adaptive training greater than
fixed training.

## Raw-data reproduction of Table 2

| Outcome | Fixed M (SD) | Adaptive M (SD) | t(128) | One-tailed p | Cohen's d |
|---|---:|---:|---:|---:|---:|
| Improved virtual accuracy | 38.49 (69.15) | 42.79 (75.57) | 0.339 | 0.368 | 0.06 |
| Improved virtual speed | 23.29 (31.94) | 23.18 (34.95) | -0.018 | 0.507 | 0.00 |
| Improved transfer accuracy | 17.59 (33.34) | 19.21 (37.32) | 0.261 | 0.397 | 0.05 |
| Improved transfer speed | -4.03 (30.20) | -4.03 (25.97) | 0.000 | 0.500 | 0.00 |
| Self-efficacy change | -7.88 (19.39) | -9.68 (18.15) | -0.546 | 0.707 | -0.10 |

Minor last-digit differences from the article reflect rounding.

## Supplementary ANCOVA audit

The Shiny adapter exposes both a conventional partial ANCOVA condition
coefficient (`posttest ~ pretest + condition`) and the sequential Type-I
condition term obtained when condition is entered before pretest. The latter
reproduces four of the five supplementary condition p-values:

| Outcome | Recalculated sequential p | Supplement p |
|---|---:|---:|
| Virtual accuracy | .896 | .90 |
| Virtual speed | .150 | .15 |
| Transfer accuracy | .574 | .90 |
| Transfer speed | .205 | .21 |
| Self-efficacy | .565 | .57 |

For transfer accuracy, the supplement repeats the virtual-accuracy result
(`F = 0.02, p = .90`) and also repeats its pretest-predictor result
(`F = 73.47`). The participant-level transfer-accuracy columns do not
reproduce those values. Version 3.5 therefore calculates this candidate from
the actual transfer data and does not hard-code the likely duplicated report.

## Chronology caveat

`participant_ID` runs from `001a` through `130b` and alternates the two
conditions. If optional stopping is exposed in the Shiny app, the numeric ID
prefix will be treated as assumed chronological order. The public
documentation does not independently verify that it is the historical
recruitment order, so this must remain an explicit analytical assumption.

Version 3.5 uses the downloaded `dataset.csv` as its fixed source file.
