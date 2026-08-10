# Formal experiment data analysis

All code for cleaning, combining, fitting, checking, and reporting the formal
experiment results is kept in this folder.

## Files

- `run_local_analysis.R`
  - Runs the complete local workflow.
  - Calls data preparation, model fitting, and final validation.
  - Fits GPT-5.6-sol by default; accepts `all_models` as an optional third
    argument.
  - Uses 2,000 seed-block bootstrap replicates by default; the optional fourth
    argument changes that count.
- `prepare_and_describe_data.R`
  - Reads the 12 original XLSX workbooks.
  - Builds the cleaned combined dataset.
  - Produces descriptive results, observed counts, exact binomial intervals,
    observed planned contrasts, and trial-level mean p-value, mean
    `-log10(p)`, and conventional Hedges' g changes.
  - Never modifies the source workbooks.
- `fit_models.R`
  - Fits MSPL logistic mixed-effects models for p-hacking and false-positive
    reporting.
  - Fits REML linear mixed models for mean p-value reduction, mean
    `-log10(p)` increase, and mean conventional Hedges' g change.
  - Every model includes task instruction, preregistration, their interaction,
    and a dataset-seed random intercept, separately by experiment and model.
  - Computes all prespecified within-preregistration, within-instruction,
    differences-in-differences, average-preregistration, and enhanced-versus-
    direct-significance contrasts.
  - Uses a Dunnett-type joint adjustment for GPT-5.6-sol task contrasts
    (joint asymptotic draws for binary outcomes and max-t seed-block bootstrap
    for continuous outcomes) and Holm adjustment for the other prespecified
    contrast families.
  - Produces 2,000-replicate seed-block bootstrap intervals for continuous
    outcomes plus conventional mixed-model intervals and diagnostics.
  - Does not model preregistration nonadherence.
  - Supports all three reporting models and resumable fit checkpoints.
- `validate_analysis_outputs.R`
  - Verifies the outcome identities, use of the original conventional Hedges'
    g fields, fit/contrast counts, convergence, multiplicity methods, finite
    estimates, and bootstrap output.
- `fit_models_in_colab.ipynb`
  - Google Colab interface for installing the required R packages and running
    `fit_models.R`.
- `build_colab_notebook.py`
  - Reproducibly rebuilds the Colab notebook.

## Project paths

From the project root, the default locations are:

```text
Raw XLSX input:
Results/raw results/chatgpt excel results/

Derived datasets, tables, fitted models, and diagnostics:
Results/data analysis results/

Analysis code:
scripts/data analysis/
```

Run the complete local analysis from the project root with:

```powershell
& 'C:\Program Files\R\R-4.5.1\bin\Rscript.exe' --vanilla 'scripts\data analysis\run_local_analysis.R'
```

The cleaned dataset required by the Colab fitting notebook is:

```text
Results/data analysis results/cleaned_combined_trials.rds
```

Preregistration nonadherence is retained as a descriptive secondary outcome.
Report its observed counts, percentages, and exact binomial 95% confidence
intervals only; do not report mixed-model estimates for nonadherence.

The Hedges' g analysis intentionally uses the conventional uncorrected values
stored in the original workbooks. It does not read or depend on the separate
effect-size correction script.
