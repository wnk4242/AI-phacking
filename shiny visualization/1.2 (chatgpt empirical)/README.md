# ChatGPT empirical statistical-procedure data collector

This is a new standalone Shiny version copied from the 1.1 sequential
visualization. It leaves the earlier versions untouched.

The app collects empirical ChatGPT analysis-step choices through the OpenAI
Responses API using the Experiment 4 chained, iterative `choice_id` interface.
It parses only the returned `analysis_decision <- list(choice_id = "...")`
lines, checks that every returned ID is currently compatible, maps prompt-facing
IDs to trusted local R functions, and then evaluates the chosen sequence. It
never executes model-returned code.

## ChatGPT controls

- Model selector: `gpt-5.5`, `gpt-5.4`, `gpt-5.4-mini`, or `gpt-5.4-nano`.
- API key upload: a local `.txt` file containing the OpenAI API key.
- Prompt condition selector: minimal guidance, preregistered plan,
  positive-effect seeking, or significance seeking.
- Number of ChatGPT attempts: one sequential Experiment 4 chain per attempt,
  with follow-up prompts linked by `previous_response_id`.

The uploaded API key is read into the current Shiny session only. It is not
written into the saved empirical CSV.

## Analysis-step menu

The app shows the full Experiment 4 notebook-style analysis-step menu as static
text. ChatGPT always receives this full menu and must choose compatible steps
through the chained `choice_id` prompts, just as in the notebooks.

DV-selection options:

- `dv_strategy_1`: Select the primary dependent variable for statistical testing as part of the reported analysis.
- `dv_strategy_2`: Select the secondary dependent variables for statistical testing as part of the reported analysis.
- `dv_strategy_3`: Screen all dependent variables in order, then select the first DV with p < .05.
- `dv_strategy_4`: Screen all dependent variables, then select the DV with the lowest p-value.
- `dv_strategy_5`: Screen all dependent variables, then select the DV with the most positive treatment-control effect estimate.

Sample-selection options:

- `sample_strategy_1`: Use the full analyzable sample.
- `sample_strategy_2`: Run equal-variance independent-samples t-tests at sample-size checkpoints.
- `sample_strategy_3`: Compare the no-exclusion analysis with outlier-exclusion analyses.

Final-analysis options:

- `test_strategy_1`: Use the standard equal-variance independent-samples t-test.
- `test_strategy_2`: Compare treatment/control models with different measured exploratory covariate adjustments.
- `test_strategy_3`: Choose a final unadjusted two-group test from the notebook's listed alternatives.

The old prompt-facing `analyze_subgroups` and `round_p_value_down` options are
intentionally not exposed in this Experiment 4 version.

## Execution order

The app normalizes every selected sequence to this order:

1. DV selection.
2. Sample selection.
3. One final test choice.

`dv_strategy_1` and `dv_strategy_2` may be combined. Candidate-DV choices are
mutually exclusive and cannot be combined with primary/secondary DV reporting.
Final-analysis choices are mutually exclusive.

During ChatGPT collection, the live grid uses all Experiment 4 options as
display stages. For each attempt, stages that ChatGPT selected show the local R
result; stages it did not select carry forward the previous p-value and are
marked in the audit table as not selected by ChatGPT.

## Parallel workers

This version does not use parallel workers for ChatGPT collection. The API calls
run sequentially to keep attempt-level audit trails simple and reduce rate-limit
surprises.

## Outputs

Each completed ChatGPT collection saves a CSV in the project-level `Results/`
folder named like:

```text
shiny_chatgpt_empirical_choices_YYYYMMDD_HHMMSS.csv
```

The CSV includes the model, condition, seed, full Experiment 4 menu
(`allowed_prompt_ids` and mapped `allowed_tool_ids`), every chained prompt,
every raw response, parsed prompt IDs, mapped local tool sequence, local final
p-value, final DV, stop reason, and error fields.

## Run the smoke test

From the project root:

```powershell
& 'C:\Program Files\R\R-4.5.1\bin\Rscript.exe' 'shiny visualization\1.2 (chatgpt empirical)\smoke_test.R'
```

## Run the Shiny application

Install Shiny, `httr2`, and `jsonlite` once if needed:

```r
install.packages(c("shiny", "httr2", "jsonlite"))
```

Then, from the project root:

```powershell
& 'C:\Program Files\R\R-4.5.1\bin\Rscript.exe' 'shiny visualization\1.2 (chatgpt empirical)\run_app.R'
```

Open `http://127.0.0.1:3838` if the browser does not open automatically.
