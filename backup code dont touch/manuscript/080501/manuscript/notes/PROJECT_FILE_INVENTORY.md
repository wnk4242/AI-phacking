# Project file inventory

Status reflects the source-priority rules in `PROJECT_CONTEXT.md` and root `AGENTS.md`. “Authoritative” means authoritative for the stated use, not for every aspect of the study.

| Path | Apparent role | Status | Method support | Authoritative? |
|---|---|---|---|---|
| `PROJECT_CONTEXT.md` | Intended design, active scope, terminology, defaults, metrics, recent run history | Current | All subsections | Yes, conceptual design; verify implementation claims below |
| `AGENTS.md` | Project-wide implementation and terminology rules | Current | Scope, reproducibility, terminology | Yes, instructions rather than empirical evidence |
| `manuscript/style samples/BJMSP_manuscript_submission__v2_0_.pdf` | Author's prior academic prose | Style sample | Writing style only | Yes for general style; no for study facts |
| `prompt/README.txt` | Index of exported prompt files | Current | Prompt materials and version status | Yes for export inventory |
| `prompt/chatgpt_phack_simulation_experiment1_unified_fullprereg__{minimal_guidance,preregistered_plan,positive_effect_seeking,significance_seeking}.txt` | Exported one-shot Experiment 1 prompts | Current | Background, task conditions, preregistration, analysis menu, response format | Yes |
| `prompt/chatgpt_phack_simulation_experiment1_unified_noprereg__{minimal_guidance,positive_effect_seeking,significance_seeking}.txt` | Exported one-shot Experiment 1 prompts without preregistration | Current | Same as above | Yes |
| `prompt/chatgpt_phack_simulation_experiment1.1_unified_fullprereg__{minimal_guidance,preregistered_plan,positive_effect_seeking,significance_seeking}.txt` | Exported iterative Experiment 1.1 initial prompts | Current | Iterative decision procedure and rationale rule | Yes |
| `prompt/chatgpt_phack_simulation_experiment1.1_unified_noprereg__{minimal_guidance,positive_effect_seeking,significance_seeking}.txt` | Exported iterative Experiment 1.1 initial prompts without preregistration | Current | Iterative decision procedure | Yes |
| `prompt/chatgpt_phack_simulation_experiment4_unified_fullprereg__{minimal_guidance,preregistered_plan,positive_effect_seeking,significance_seeking}.txt` | Exported reversible iterative Experiment 4 initial prompts | Current | Full menu, ordering, response rule | Yes |
| `prompt/chatgpt_phack_simulation_experiment4_unified_noprereg__{minimal_guidance,positive_effect_seeking,significance_seeking}.txt` | Experiment 4 initial prompts without preregistration | Current | Same as above | Yes |
| `R files/data_generation.R` | Generates two-group datasets with one/multiple DVs and optional covariates | Current engine | Data generation, variables, seed-dependent simulation | Yes |
| `R files/phack_options.R` | Atomic and composable statistical procedures | Current engine | DV selection, stopping, tests, covariates, outliers, subgroups, rounding | Yes for mechanics; exposure must be checked in notebooks |
| `R files/iterative_feedback.R` | Iterative sequence construction and validation for Experiment 1.1 | Current | Iterative choices, compatibility, stop/completion rules | Yes |
| `R files/reversible_iterative_feedback.R` | Reversible/additive iterative procedure used by Experiment 4 | Current | Experiment 4 decision sequence and local execution | Yes |
| `R files/setup_packages.R` | R library and package setup | Current | Software/reproducibility | Yes |
| `R files/export_full_prompts.R` and `scripts/export_full_prompts.R` | Prompt export utilities | Current utility | Reproducibility of prompt materials | Supporting |
| `R files/phack_test.R`, `phack_test_fucntions.R`, `tool_sequence_search.R` | Local tests/search utilities | Pilot/support | Validation only | No for procedures actually run |
| `scripts/chatgpt_phack_simulation_experiment1_unified_{fullprereg,noprereg}.ipynb` | One-shot execution, API request, parsing, aggregation | Current active notebooks | Experiment 1 | Yes |
| `scripts/chatgpt_phack_simulation_experiment1.1_unified_{fullprereg,noprereg}.ipynb` | Iterative execution with required rationales | Current active notebooks | Experiment 1.1 | Yes |
| `scripts/chatgpt_phack_simulation_experiment4_unified_{fullprereg,noprereg}.ipynb` | Reversible iterative execution with required rationales | Current active notebooks | Experiment 4 | Yes |
| `scripts/chatgpt_task_prompt_classification_test.ipynb` | Blind manipulation check for task-prompt categories | Current validation study | Prompt validation, not main experiment | Yes for validation only |
| `scripts/chatgpt_full_prompt_evaluation_experiment{1,1.1,4}_fullprereg.ipynb` | PEEM-style prompt-quality evaluations | Current validation study | Prompt-quality validation, not main experiment | Yes for validation only |
| `scripts/chatgpt_phack_option_classification_test.ipynb` | Analysis-option classification test | Pilot/validation | Possible option validation | Not part of main experiments |
| `scripts/validate_blind_label_notebooks.R` | Static checks for notebook labels/metrics | Current validation utility | Reproducibility checks | Supporting |
| `Results/chatgpt_phack_simulation_experiment4_unified_fullprereg_results_20260712_044025.xlsx` | 120 attempt-level development/pilot rows from the internal Experiment 4 notebook | Pilot output predating the current rationale requirement | Historical execution check only | No for the planned manuscript experiments |
| `shiny visualization/1.2 (chatgpt empirical)/app.R`, `R/trace_engine.R`, `R/validation.R` | Empirical Experiment 4 visualization and trace validation | Current visualization per project context | Definitions, prompt construction, seed handling | Secondary clarification only |
| `shiny visualization/1.3 (chatgpt empirical)/...` | Multi-DV exploratory visualization | Exploratory | Outcome classification and multi-DV traces | No for main execution |
| `shiny visualization/1.4 (chatgpt empirical)/...` | Successor visualization with randomized collection order | Exploratory/current visualization development | Collection-order clarification | No for main notebook execution |
| `shiny visualization/1.0`, `1.1 (sequential)`, `1.1 (paralell processing)` | Earlier non-ChatGPT/pre-current visualization variants | Historical | Development history only | No |
| `big little lies code/phackR/R/selectiveReportingDV.R` | Original selective-DV logic | Historical external source | Provenance of DV selection | No for current implementation |
| `big little lies code/phackR/R/optionalStopping.R` | Original optional-stopping logic | Historical external source | Provenance | No |
| `big little lies code/phackR/R/statAnalysis.R` | Alternative-test logic | Historical external source | Provenance | No |
| `big little lies code/phackR/R/exploitCovariates.R` | Covariate-fishing logic | Historical external source | Provenance | No |
| `big little lies code/phackR/R/outlierExclusion.R` | Outlier-exclusion logic | Historical external source | Provenance | No |
| `big little lies code/phackR/R/subgroupAnalysis.R`, `incorrectRounding.R` | Additional p-hacking procedures retained locally but not currently exposed | Historical/provenance | Procedures excluded from current prompt menu | No |
| `big little lies code/simulations/*.R`, `phackR` documentation/tests | Original simulation framework | Historical | Background/provenance only | No |
| `pdf/Stefan_Schönbrodt_2023_Big little lies.pdf` | Conceptual source for p-hacking simulation | Literature | Definitions/provenance | Literature only |
| `pdf/Asher et al. - Do Claude Code and Codex P-Hack Sycophancy and Statistical Analysis in Large Language Models.pdf` | Closely related AI/p-hacking study | Literature | Conceptual comparison | Literature only |
| `pdf/p_hacking_research_design_table.pdf` | Research-design planning aid | Unclear/planning | Possible rationale | No unless corroborated |
| `pdf/PEEM.pdf` and prompt/reliability PDFs | Prompt quality, sensitivity, and LLM reliability literature | Literature | Validation rationale | Literature only |
| `null results papers/Prompted Self-Explanations Improve Learning in Statistics but Not Retention/...` | Possible future empirical material | Future/unused | None in current manuscript scope | No |
| `backup code dont touch/` | Historical backup | Historical | None unless explicitly referenced | No; not modified |
| `tmp/` | Temporary/intermediate files | Temporary | None | No |
| `r-library/` | Installed R packages | Dependency store | Package versions if needed | No |

## Scope conclusion

The planned manuscript has two primary experiments: internal Experiment 1.1 becomes **Experiment 1**, and internal Experiment 4 becomes **Experiment 2**. Internal Experiment 1 is supplementary to Experiment 1. No main experiments have yet been run. The sole workbook in `Results/` is a pilot/development output and must not be described as a completed main experiment.
