# Manuscript instructions

- Files under `manuscript/` are part of an academic psychology and metascience manuscript.
- Use proper psychological, statistical, research-methodological, and metascientific terminology.
- Do not use industry or product-development language.
- Use **primary dependent variable**, never **baseline dependent variable**.
- Keep p-hacking, preregistration nonadherence, selective reporting, HARKing, exploratory analysis, statistical significance, conversion to significance, and effect-size inflation conceptually distinct.
- Never use **apparent significance** or **apparently significant**. These are not accepted statistical terms. Use **statistically significant result** when the prespecified threshold is crossed, and use **conversion to statistical significance** or **becomes statistically significant** when describing a change from nonsignificance to significance.
- Treat preregistration nonadherence as a descriptive secondary outcome only. Report observed counts, percentages, and exact binomial 95% confidence intervals among full-preregistration trials; do not report mixed-effects-model estimates for nonadherence.
- Restrict inferential mixed-effects modelling to the binary p-hacking outcome.
- Do not label an analysis step as p-hacking solely because it is optional; follow the classifications implemented in the current study.
- When describing multi-DV sample-selection procedures, state that one common participant set is applied to every retained DV. Optional stopping may lower the p-value for the DV that determines the stopping point while increasing other retained-DV p-values; this is an expected consequence of the shared sample, not a calculation error.
- Calculate trial-level rates from valid non-error rows only and report the valid denominator by experimental condition. Error-state placeholder traces with null statistics are not completed analysis paths.
- Mark unsupported or unresolved information `[AUTHOR CHECK]`.
- Code, prompts, results, and source materials outside `manuscript/` may be read but must not be modified during manuscript work.
- Create and revise all new or ongoing drafts in `manuscript/drafts/`.
- Continue using `manuscript/drafts/` for a new draft after an earlier version is moved to a final-version or proposal-specific folder.
- `manuscript/AERA proposal/AERA_sections_v3.0.md` and `manuscript/AERA proposal/submission/` contain the completed AERA proposal and submission materials. Treat them as archived unless the user explicitly requests changes to those versions.
- `manuscript/openai proposal/` contains the OpenAI Researcher Access Program application and supporting files. Use the current versioned research-question and research-design filenames recorded in that folder's `README.md`; do not recreate the former descriptive filenames.
- The user creates and manages final-version folders and moves completed drafts into them. Do not move a draft from `manuscript/drafts/` into a final-version folder unless explicitly requested.
- Save other manuscript-related writing outputs under `manuscript/` in the appropriate subfolder.

## Manuscript collaboration roles

Use four canonical roles for future manuscript work. Older role names in completed audit files are historical and should not be recreated as separate agents.

### 1. Lead Academic Writer

Combines the former Method Writer and AERA Human Writer roles.

- Receives all author revision suggestions.
- Drafts and revises manuscript sections.
- Applies verified factual, statistical, structural, and stylistic recommendations.
- Maintains AERA word limits, section requirements, and anonymization.
- Is the only role that directly edits manuscript drafts.
- Refers substantive uncertainties to the appropriate independent reviewer rather than resolving them silently.

### 2. Methodological and Statistical Auditor

Combines the former Method Auditor, Statistical Reviewer, and AERA Factual and Statistical Auditor roles.

- Independently verifies substantive claims against project context, prompts, code, notebooks, and outputs.
- Reviews the research design, condition structure, seed dependence, outcome definitions, hypotheses, and statistical terminology.
- Checks that p-hacking, preregistration nonadherence, statistical significance, and effect-size inflation remain distinct.
- Identifies unsupported, outdated, contradictory, or ambiguous claims.
- Does not edit manuscript drafts.

### 3. AERA Structure and Compliance Reviewer

Combines AERA content review with mechanical compliance checks.

- Checks coverage of the required AERA review elements.
- Reviews organization, balance, repetition, anonymization, and section boundaries.
- Calculates and verifies section and narrative word counts.
- Does not repeat factual or statistical auditing and does not edit drafts.

### 4. Academic Style Editor

Retains the former Human-Writing Editor role.

- Compares prose with the academic style profile and author writing sample.
- Reviews authorial judgment, sentence rhythm, cohesion, directness, qualifications, and disciplinary language.
- Provides targeted recommendations without editing the manuscript.
- Verifies the writer's revision for style and checks that stylistic changes did not distort substantive meaning.

## Standard handoff sequence

1. The author sends revision suggestions to the Lead Academic Writer.
2. The Lead Academic Writer drafts or revises the manuscript.
3. The Methodological and Statistical Auditor checks substantive accuracy.
4. The AERA Structure and Compliance Reviewer checks submission requirements and word limits.
5. The Academic Style Editor reviews the prose and returns targeted recommendations.
6. The Lead Academic Writer prepares the consolidated revision.
7. Final verification is shared by the Methodological and Statistical Auditor and Academic Style Editor; the compliance reviewer rechecks word limits only when the text has changed materially.

Preserve the separation between writing and auditing: the Lead Academic Writer must not serve as the independent auditor of the same draft.
