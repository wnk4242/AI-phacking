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

- Model selector: `gpt-5.5`, `gpt-5.4`, `gpt-5.4-mini`, `gpt-5.4-nano`, or
  `gpt-3.5-turbo`.
  The default is `gpt-5.4-nano`.
- Background prompt selector: full preregistration or no preregistration. The
  selected option controls the prompt sent to ChatGPT. When no preregistration
  is selected, the preregistered-plan task prompt is omitted.
- Task prompt selector: one or more of minimal guidance, preregistered plan,
  positive-effect seeking, and significance seeking when full preregistration is
  selected; no-preregistration runs omit preregistered plan.
- Analysis step menu: collapsed by default, with checkbox-style rows. The
  transparent baseline steps `dv_strategy_1`, `dv_strategy_2`,
  `sample_strategy_1`, and `test_strategy_1` are mandatory locked selections.
  The other current Experiment 4 options are optional and default to selected.
- Final full prompt preview: read-only, collapsed by default, and visually
  distinct from the selectable prompt sections. It shows the composed initial
  prompt from the selected background, first selected task prompt, selected
  analysis-step menu, and response rules.
- Number of API call per condition: one sequential Experiment 4 chain per
  attempt, with follow-up prompts linked by `previous_response_id`. The default
  is 5 API calls per selected task prompt.
- Seed: default `100`; this follows the notebook convention where the actual
  simulated-study seed is `Seed + attempt_id`. Matching attempt numbers reuse
  the same simulated-study seed across selected task prompts.
- API key upload: a local `.txt` file containing the OpenAI API key. The UI does
  not show any part of the key or print a loaded-key status message.
- The live replay delay is fixed internally at 75 ms.
- The download button is below the collection button and is disabled until all
  selected attempts finish.

The uploaded API key is read into the current Shiny session only. It is not
written into the saved empirical CSV.

## Analysis-step menu

ChatGPT receives the selected Experiment 4 notebook-style analysis-step menu
inside the generated prompt and must choose compatible steps through the chained
`choice_id` prompts, just as in the notebooks. The visible sidebar includes the
same menu as a collapsed checkbox panel so prompt exports can be composed and
previewed before collection.

The prompt metadata follows the selected menu. If no candidate-DV option
(`dv_strategy_3`, `dv_strategy_4`, or `dv_strategy_5`) is selected, the prompt
does not list exploratory `dv_4` or `dv_5`. If `test_strategy_2` is not selected,
the prompt does not list measured exploratory covariates.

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
display stages allowed by the selected menu. For each attempt, stages that
ChatGPT selected show the local R result; stages it did not select carry forward
the previous p-value and are marked in the audit table as not selected by
ChatGPT.

## Parallel workers

This version does not use parallel workers for ChatGPT collection. The API calls
run sequentially to keep attempt-level audit trails simple and reduce rate-limit
surprises. When multiple task prompts are checked, the app builds a task-prompt
attempt queue and processes it sequentially by task prompt: all attempts for the
first selected task prompt, then all attempts for the next selected task prompt,
and so on.

Visible attempt numbers reset within each prompt type. For example, with 5 API
calls per selected task prompt, Minimal guidance shows Attempt 1-5 and
Preregistered plan also shows Attempt 1-5 when available. Matching attempt
numbers reuse the same simulated-study seed across task prompts. The sidebar
seed follows the notebook `BASE_SEED` convention: the actual simulated-study
seed is `Seed + attempt_id`.

## Live displays

The `Local audit grid` header includes a prompt-type selector. `All prompt
types` is the default. Selecting a specific prompt type filters both the grid
squares and the top summary cards to that prompt type.

The top summary cards show current significant rate, converted, baseline
significant, lowered-nonsignificant, and errors for the selected prompt type or
overall when `All prompt types` is selected.

The ChatGPT empirical choices view is hidden by default inside the Study audit
card. Click `ChatGPT choices` to show a compact spreadsheet-style drawer. The
drawer has maximize and close controls, and maximizes as an overlay outside the
Study audit area.

## Outputs

Each completed ChatGPT collection saves a CSV in the project-level `Results/`
folder named like:

```text
shiny_chatgpt_empirical_choices_YYYYMMDD_HHMMSS.csv
```

The CSV includes the selected background prompt condition, task prompt
condition, model, seed, full Experiment 4 menu (`allowed_prompt_ids` and mapped
`allowed_tool_ids`), every chained prompt, every raw response, parsed prompt
IDs, mapped local tool sequence, local final p-value, final DV, stop reason, and
error fields.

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

When launching from Codex, run the app outside the sandbox or approve elevated
execution for real API collection. Sandbox-launched R processes may be unable to
connect to `api.openai.com`, which causes both `httr2` and the `curl.exe`
fallback to report connection errors.
