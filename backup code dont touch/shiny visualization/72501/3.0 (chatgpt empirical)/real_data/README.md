# Published real-data case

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
