# Local p-hack visualization

This folder is an isolated simulation and visualization prototype. It does not
modify or source the project-level R files directly. The `engine/` directory
contains copies of `data_generation.R` and `phack_options.R`; the copied
p-hack functions have only been instrumented to attach exact candidate tables.

## What the grid means

Each square is one independently simulated null-effect study.

- Pale waiting gray: the study has not finished processing yet.
- Light gray: eligible, nonsignificant preregistered result.
- Blue: already significant under the preregistered analysis.
- Red: preregistered result was nonsignificant, but the displayed path reports significance.
- Amber: p-value decreased but remains nonsignificant.
- Green: not converted by the selected path.
- Striped black: execution error.

Green does not mean a dataset can never be p-hacked. It means the selected plan
did not convert it at the displayed stage.

## Live parallel updates

Version 1.1 processes studies in small parallel batches. All squares appear at
the start in the waiting color. As each worker batch finishes, those squares
change color immediately and the summary counts and progress bar update. The
number of workers is selectable in the sidebar and is capped to avoid creating
an excessive number of R processes.

## Fixed execution order

Users select p-hacks, but the application always executes them in this order:

1. DV selection: at most one option.
2. Optional stopping.
3. Subgroup selection.
4. Outlier exclusion.
5. Final analysis: at most one of test selection or covariate adjustment.
6. Incorrect rounding.

The engine canonicalizes the plan, so input order cannot change this sequence.

## Run the automated smoke test

From the project root:

```powershell
& 'C:\Program Files\R\R-4.5.1\bin\Rscript.exe' 'R files\local_test_visualization\version 1.1\smoke_test.R'
```

## Run the Shiny application

Install Shiny once if needed:

```r
install.packages("shiny")
```

Then, from the project root:

```powershell
& 'C:\Program Files\R\R-4.5.1\bin\Rscript.exe' 'R files\local_test_visualization\version 1.1\run_app.R'
```

Open `http://127.0.0.1:3838` if the browser does not open automatically.

## Statistical boundary

All datasets and p-hack decisions are produced by R. Shiny only selects a plan,
displays the trace, and colors the grid. Candidate tables are the exact tables
used inside the copied atomic p-hack functions, not Python reconstructions.
