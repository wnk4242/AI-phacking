# ChatGPT experiments with monitoring dashboard

This folder is an isolated monitoring-enabled copy of the active ChatGPT
experiment notebooks. The source notebooks in the sibling
`chatgpt experiments/` folder are not modified by this workflow.

## Formal configuration

- Models are fixed by folder: `gpt-5.4`, `gpt-5.5`, and
  `gpt-5.6-sol`.
- Both code Experiment 1 and code Experiment 4 are included. Code Experiment 4
  uses the manuscript-facing `experiment2` output folder.
- Both `fullprereg` and `noprereg` variants are included.
- The experiment notebooks use `N_REPS_PER_CONDITION <- 150`.
- The monitoring copies use `BASE_SEED <- 100`, so the first actual
  simulated-study seed is 101.

## How monitoring works

Run the experiment notebooks manually as usual. Each notebook writes a small
JSON progress sidecar beside its XLSX output location:

```text
Results/<experiment>/<model>/<experiment>_<model>_<prereg>_progress.json
```

The sidecar is monitoring-only. Its writer is protected by `tryCatch()`, so a
Drive or JSON error produces a message and cannot stop experiment collection.
The original XLSX schema, prompts, randomization, seed-block acceptance logic,
and statistical execution remain unchanged.

The dashboard status changes follow the experiment lifecycle:

- `Not started`: no progress file has been written for that notebook.
- `Starting`: the notebook has mounted Drive and begun setup, but the
  experimental collection cell has not started making trial requests.
- `Running`: the experimental collection loop has started.
- `Completed`: collection has finished and the XLSX output has been saved.

If setup or preflight work is interrupted before collection, the status can
remain `Starting`; rerunning the notebook updates it normally. Both the early
Python writer and the collection-stage R writer treat monitoring failures as
nonfatal.

During collection, each progress update is first written to a temporary JSON
file and then atomically published to the monitored path. This avoids another
Colab runtime retaining an in-place-overwritten Google Drive file until the
experiment cell finishes. A `Running` heartbeat is published immediately
before each experimental trial request and again after its result returns.

Dashboard labels use `Valid seeds` for accepted matched dataset seeds and
`Total seeds` for every seed whose four-condition attempt has begun. A total
seed may still be in progress or may later be rejected if any condition errors.

Estimated time remaining is calculated separately for each run from its
observed elapsed time per valid seed. It appears after the first valid seed,
automatically incorporates time spent on rejected seeds and chained requests,
and becomes more stable as additional valid seeds finish.

Open `chatgpt_experiment_monitor.ipynb` in a separate Colab runtime, run its
cells in order, and leave the final automatic-refresh cell running. The
dashboard reads only Google Drive progress files and does not require access to
an API key. Progress refreshes every 10 seconds.

For reliable Colab refresh, run the dashboard's final automatic-refresh code
cell and leave it running. Stop it with Colab's stop-cell button. Stopping the
monitoring cell does not stop or alter any experiment notebook.

These monitoring-enabled notebooks are configured for formal collection with
150 valid matched seeds per task-prompt condition.
