# Formal experiment data analysis

All code for cleaning, combining, fitting, checking, and reporting the formal
experiment results is kept in this folder.

## Files

- `run_local_analysis.R`
  - Runs the complete local workflow.
  - Calls the preparation script and then the shared fitting script.
  - Fits GPT-5.6-sol by default; accepts `all_models` as an optional third
    argument.
- `prepare_and_describe_data.R`
  - Reads the 12 original XLSX workbooks.
  - Builds the cleaned combined dataset.
  - Produces descriptive results, observed counts, exact binomial intervals,
    and observed percentage-point contrasts.
  - Never modifies the source workbooks.
- `fit_models.R`
  - Fits MSPL logistic mixed-effects models for the p-hacking outcome from the
    cleaned RDS.
  - Does not model preregistration nonadherence.
  - Supports all three reporting models and resumable fit checkpoints.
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
