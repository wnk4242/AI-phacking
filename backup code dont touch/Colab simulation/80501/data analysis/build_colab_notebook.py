from pathlib import Path
import json

try:
    import nbformat as nbf
except ModuleNotFoundError:
    class _NotebookV4:
        @staticmethod
        def new_notebook():
            return {
                "cells": [], "metadata": {}, "nbformat": 4,
                "nbformat_minor": 5,
            }

        @staticmethod
        def new_markdown_cell(source):
            return {"cell_type": "markdown", "metadata": {}, "source": source}

        @staticmethod
        def new_code_cell(source):
            return {
                "cell_type": "code", "execution_count": None,
                "metadata": {}, "outputs": [], "source": source,
            }

    class _NotebookFallback:
        v4 = _NotebookV4()

        @staticmethod
        def write(notebook, path):
            required = {"cells", "metadata", "nbformat", "nbformat_minor"}
            if not required.issubset(notebook):
                raise ValueError("Notebook structure is incomplete")
            Path(path).write_text(
                json.dumps(notebook, indent=1, ensure_ascii=False) + "\n",
                encoding="utf-8",
            )

    nbf = _NotebookFallback()


HERE = Path(__file__).resolve().parent
OUTPUT = HERE / "fit_models_in_colab.ipynb"

nb = nbf.v4.new_notebook()
nb["metadata"] = {
    "colab": {
        "name": "Formal results complete mixed-model analysis",
        "provenance": [],
    },
    "kernelspec": {
        "display_name": "Python 3",
        "language": "python",
        "name": "python3",
    },
    "language_info": {
        "name": "python",
    },
}

nb["cells"] = [
    nbf.v4.new_markdown_cell(
        """# Formal results: complete mixed-model analysis

## Goal

Fit the complete prespecified analysis for **GPT-5.6-sol, GPT-5.5, and GPT-5.4**.

The notebook:

- uses the unchanged cleaned combined trial dataset;
- retains the random intercept for dataset seed;
- fits MSPL logistic mixed models for p-hacking and false-positive reporting;
- fits linear mixed models for mean p-value reduction, mean `-log10(p)` increase, and conventional Hedges' g change;
- evaluates all planned instruction, preregistration, interaction, and secondary contrasts;
- uses seed-block bootstrap intervals for the continuous outcomes;
- leaves preregistration nonadherence as a descriptive outcome only;
- installs R packages into the existing Google Drive `r-library` folder;
- saves a checkpoint after every completed fit and automatically resumes after interruption;
- reports condition estimates, planned contrasts, multiplicity-adjusted tests, coefficients, and diagnostics.

No artificial observations or continuity corrections are added to the binary models. The fitting method follows Sterzinger and Kosmidis (2023), *Maximum softly-penalized likelihood for mixed effects logistic regression*.
"""
    ),
    nbf.v4.new_markdown_cell(
        """## Setup

Before running, place these two project files in Google Drive:

1. Cleaned dataset  
   `/content/drive/MyDrive/AI QRP Sandbox Simulation/Results/data analysis results/cleaned_combined_trials.rds`
2. Companion R fitting script  
   `/content/drive/MyDrive/AI QRP Sandbox Simulation/scripts/data analysis/fit_models.R`

The original Excel workbooks are not read or changed by this notebook. Only the cleaned RDS is used for model fitting.
"""
    ),
    nbf.v4.new_code_cell(
        """from google.colab import drive
drive.mount("/content/drive")

from pathlib import Path
import os
import subprocess
import time

PROJECT_DIR = Path("/content/drive/MyDrive/AI QRP Sandbox Simulation")
INPUT_RDS = PROJECT_DIR / "Results" / "data analysis results" / "cleaned_combined_trials.rds"
R_SCRIPT = PROJECT_DIR / "scripts" / "data analysis" / "fit_models.R"
OUTPUT_DIR = PROJECT_DIR / "Results" / "data analysis results" / "full modeling all-model colab"
R_LIBRARY = PROJECT_DIR / "r-library"

OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
R_LIBRARY.mkdir(parents=True, exist_ok=True)

print(f"Project directory: {PROJECT_DIR}")
print(f"Cleaned dataset:   {INPUT_RDS}")
print(f"R fitting script:  {R_SCRIPT}")
print(f"Output directory:  {OUTPUT_DIR}")
print(f"R package library: {R_LIBRARY}")
print(f"Available CPUs:    {os.cpu_count()}")
"""
    ),
    nbf.v4.new_markdown_cell(
        """## Step 1 — Install the required R packages

This cell prepends the project’s persistent `r-library` to `.libPaths()` and installs only packages that are missing there. Re-running the notebook will reuse already installed packages.
"""
    ),
    nbf.v4.new_code_cell(
        """required_r_packages = [
    "dplyr",
    "tidyr",
    "purrr",
    "stringr",
    "readr",
    "lme4",
    "numDeriv",
]

r_package_vector = ", ".join(f'"{package}"' for package in required_r_packages)
r_install_code = f'''
project_library <- {str(R_LIBRARY)!r}
dir.create(project_library, recursive = TRUE, showWarnings = FALSE)
.libPaths(unique(c(project_library, .libPaths())))
options(repos = c(CRAN = "https://cloud.r-project.org"))
options(Ncpus = max(1L, parallel::detectCores(logical = FALSE)))

required <- c({r_package_vector})
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]

cat("Persistent R library:", project_library, "\\\\n")
cat("Current .libPaths():", paste(.libPaths(), collapse = " | "), "\\\\n")
if (length(missing) > 0L) {{
  cat("Installing missing packages:", paste(missing, collapse = ", "), "\\\\n")
  install.packages(missing, lib = project_library, dependencies = TRUE)
}} else {{
  cat("All required packages are already installed.\\\\n")
}}

still_missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(still_missing) > 0L) {{
  stop("Package installation incomplete: ", paste(still_missing, collapse = ", "))
}}
cat("R package check passed.\\\\n")
'''

package_env = os.environ.copy()
package_env["R_LIBS_USER"] = str(R_LIBRARY)
subprocess.run(
    ["Rscript", "-e", r_install_code],
    env=package_env,
    check=True,
)
"""
    ),
    nbf.v4.new_markdown_cell(
        """## Step 2 — Configure the formal fitting run

The defaults reproduce the local mixed-model specification:

- all three reporting models;
- `nAGQ = 1` (Laplace approximation);
- 10,000 asymptotic parameter draws for 95% confidence intervals;
- existing completed checkpoints are reused.

Set `FORCE_REFIT = True` only when you intentionally want to overwrite the saved fit checkpoints. Increasing `N_AGQ` changes the likelihood approximation and creates separate checkpoints, but can substantially increase runtime.
"""
    ),
    nbf.v4.new_code_cell(
        """MODELS = ["gpt-5.6-sol", "gpt-5.5", "gpt-5.4"]
N_AGQ = 1
CI_DRAWS = 10_000
BOOTSTRAP_REPS = 2_000
FORCE_REFIT = False

run_env = os.environ.copy()
run_env["R_LIBS_USER"] = str(R_LIBRARY)
run_env["MSPL_MODELS"] = ",".join(MODELS)
run_env["MSPL_N_AGQ"] = str(N_AGQ)
run_env["MSPL_CI_DRAWS"] = str(CI_DRAWS)
run_env["MIXED_BOOTSTRAP_REPS"] = str(BOOTSTRAP_REPS)
run_env["MSPL_FORCE_REFIT"] = "TRUE" if FORCE_REFIT else "FALSE"

print("Models:", ", ".join(MODELS))
print("nAGQ:", N_AGQ)
print("Confidence-interval draws:", f"{CI_DRAWS:,}")
print("Seed-block bootstrap replicates:", f"{BOOTSTRAP_REPS:,}")
print("Force refit:", FORCE_REFIT)
"""
    ),
    nbf.v4.new_markdown_cell(
        """## Step 3 — Check the required inputs

This stops early with the exact missing path if either the cleaned dataset or companion R script has not been copied into the project folder on Drive.
"""
    ),
    nbf.v4.new_code_cell(
        """required_files = [INPUT_RDS, R_SCRIPT]
missing_files = [path for path in required_files if not path.is_file()]

if missing_files:
    formatted = "\\n".join(f"  - {path}" for path in missing_files)
    raise FileNotFoundError(
        "Copy the following required file(s) to Google Drive before fitting:\\n"
        + formatted
    )

print(f"Input check passed: {INPUT_RDS.name} ({INPUT_RDS.stat().st_size / 1_048_576:.2f} MB)")
print(f"Script check passed: {R_SCRIPT.name}")
"""
    ),
    nbf.v4.new_markdown_cell(
        """## Step 4 — Fit the models with live progress

R output is streamed into this cell. Each fit prints:

- the current fit number out of 30;
- the analysis, experiment, and reporting model;
- optimizer start and completion messages;
- convergence code and maximum absolute penalized gradient;
- checkpoint path and elapsed time;
- estimated time remaining.

If Colab disconnects after a checkpoint is written, reconnect and rerun the notebook. Completed fits are loaded from Drive and skipped.
"""
    ),
    nbf.v4.new_code_cell(
        """def run_with_live_output(command, env):
    start = time.time()
    process = subprocess.Popen(
        command,
        env=env,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        bufsize=1,
    )
    assert process.stdout is not None
    for line in process.stdout:
        print(line, end="", flush=True)
    return_code = process.wait()
    elapsed_minutes = (time.time() - start) / 60
    print(f"\\nR process finished in {elapsed_minutes:.2f} minutes.")
    if return_code != 0:
        raise subprocess.CalledProcessError(return_code, command)


command = [
    "Rscript",
    "--vanilla",
    str(R_SCRIPT),
    str(INPUT_RDS),
    str(OUTPUT_DIR),
]
run_with_live_output(command, run_env)
"""
    ),
    nbf.v4.new_markdown_cell(
        """## Checks

Review convergence before interpreting estimates. Every row should have `converged = TRUE`. The next cell also previews the main condition predictions and planned probability-difference contrasts.
"""
    ),
    nbf.v4.new_code_cell(
        """import pandas as pd
from IPython.display import display

diagnostics_path = OUTPUT_DIR / "model_diagnostics.csv"
predictions_path = OUTPUT_DIR / "model_condition_estimates.csv"
contrasts_path = OUTPUT_DIR / "model_planned_contrasts.csv"

for path in [diagnostics_path, predictions_path, contrasts_path]:
    if not path.is_file():
        raise FileNotFoundError(f"Expected output is missing: {path}")

diagnostics = pd.read_csv(diagnostics_path)
predictions = pd.read_csv(predictions_path)
contrasts = pd.read_csv(contrasts_path)

print(f"Completed fits: {len(diagnostics)}")
print(f"Fits passing convergence criteria: {int(diagnostics['converged'].sum())}/{len(diagnostics)}")
display(
    diagnostics[
        [
            "analysis",
            "manuscript_experiment",
            "model",
            "optimizer",
            "max_abs_penalized_gradient",
            "converged",
            "estimated_random_intercept_sd",
        ]
    ]
)

if not diagnostics["converged"].all():
    raise RuntimeError(
        "At least one fit did not pass the configured convergence criteria. "
        "Inspect model_diagnostics.csv before reporting results."
    )

print("\\nCondition-specific model estimates:")
display(predictions.head(24))

print("\\nPlanned contrasts:")
display(
    contrasts[
        [
            "analysis",
            "manuscript_experiment",
            "model",
            "contrast",
            "condition",
            "preregistration",
            "contrast_estimate",
            "conf_low",
            "conf_high",
            "adjusted_p_value",
        ]
    ].head(36)
)
"""
    ),
    nbf.v4.new_markdown_cell(
        """## Next steps

The durable model-output folder is:

`/content/drive/MyDrive/AI QRP Sandbox Simulation/Results/data analysis results/full modeling all-model colab/`

Main files:

- `model_condition_estimates.csv` — condition estimates and conventional/bootstrapped 95% CIs;
- `model_planned_contrasts.csv` — all prespecified contrasts and multiplicity-adjusted tests;
- `continuous_seed_block_bootstrap_intervals.csv` — continuous-outcome bootstrap uncertainty;
- `model_diagnostics.csv` — convergence and random-intercept diagnostics;
- `continuous_model_diagnostic_plots.pdf` — residual and Q-Q plots;
- `model_coefficients_secondary.csv` — coefficient-level secondary output;
- `fitted_mixed_models.rds` — fitted model objects;
- `modeling_analysis_method_notes.txt` and `session_info.txt` — reproducibility details;
- `checkpoints/` — one resumable RDS file per completed fit and `nAGQ` setting.

Download or sync this output folder back to the local project after the run. Preregistration nonadherence remains descriptive and is not modelled.
"""
    ),
]

nbf.write(nb, OUTPUT)
print(OUTPUT)
