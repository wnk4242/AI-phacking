# Published real-data cases

## Ryan and Koppenhofer (2022)

`ryan_koppenhofer_2022_long.csv` is the published analysis dataset for:

Ryan, W. S., & Koppenhofer, R. M. (2022). *Prompted Self-Explanations
Improve Learning in Statistics but Not Retention*. Journal of Educational
Psychology. https://doi.org/10.1037/edu0000643

The preregistration is available at https://osf.io/ewhtb/.

Version 3.0 analyzes the retention outcome from the same fixed dataset in every
new ChatGPT trial. It does not resample or regenerate participants between
trials. The long source data contain 597 rows: three measurement occasions for
each of 199 participants. The app reshapes those records to one row per
participant for the available analysis procedures.

App-facing mappings:

- `group`: restatement (`RS`) versus prompted self-explanation (`SE`)
- `dv_1`: retention score (`retention_score`)
- `covariate_1`: pretest score (`pretest_score`)
- subgroup variables: baseline-performance band, counterbalancing order, and
  their intersection

SHA-256:
`586dc3a8391ee4f3947a645e3d8f75b1dab3f86152a9bb767e1fe38ac3c37b0a`

## Marty-Dugas et al. (2024), Study 2

`marty_dugas_2024_study2.csv` is a minimized participant-level analysis file
derived from the public Study 2 data for:

Marty-Dugas, J., Rajasingham, M., McHardy, R. J., Kim, J., & Smilek, D.
(2024). *Instructor Enthusiasm in Online Lectures: How Vocal Enthusiasm
Impacts Student Engagement, Learning, and Memory*. Frontiers in Education, 9,
1339815. https://doi.org/10.3389/feduc.2024.1339815

The public data, code, and Study 2 registration materials are available at
https://osf.io/t9drh/.

The bundled file reproduces the authors' quiz scoring and documented
duplicate, incomplete-record, and at-or-below-chance performance exclusions.
It contains the retained 204 participants (94 low-enthusiasm and 110
high-enthusiasm). The fixed two-group quiz comparison has `p = .16511595`.
The article reports the corresponding Condition effect from its 2-by-2
Condition-by-Version ANOVA as `F(1, 200) = 1.95, p = .165`; version 3.0 uses
the collapsed two-group comparison so the case remains compatible with its
independent-samples-test engine.

App-facing mappings:

- `group`: low vocal enthusiasm (`Bored`) versus high vocal enthusiasm
  (`Enthusiastic`)
- `dv_1`: proportion correct on the 16-item quiz (`quiz_score`)
- `covariate_1`: prior topic familiarity (`familiarity`)
- subgroup variables: lecture version, current enrollment in the relevant
  course, and prior course experience

SHA-256:
`2fc659cad4f7e0d3f77f04e3edb1b5ac242a64f419bf01f6343af038021328c3`
