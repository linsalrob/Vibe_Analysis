# AGENTS.md

## Project purpose

This directory is a scientific analysis workspace designed for AI coding agents
(Codex CLI, Claude Code, Antigravity, and other CLI agents).

The primary objective is to answer the scientific questions defined in
`SCIENTIFIC_BRIEF.md`. Code is an instrument used to obtain, test, and
reproduce the scientific answer. Producing sophisticated, reusable, or
extensively engineered software is not the primary objective unless explicitly
requested.

Before beginning substantial work, read:

1. `SCIENTIFIC_BRIEF.md`
2. `ANALYSIS_PLAN.md`
3. `PROJECT.md` (if present — consolidated durable scientific knowledge)
4. `STATUS.md`
5. `DECISIONS.md`
6. `.agent/CONTINUITY.md` (if present — untracked multi-turn working state)
7. Relevant files under `inputs/`

Claude Code users: root `CLAUDE.md` points here so Claude Code loads the same
workspace rules automatically.

## Priority order

When making trade-offs, use this priority order:

1. Scientific validity
2. Correct interpretation of the data
3. Transparent evidence and provenance for conclusions
4. Reproducibility
5. Computational efficiency
6. Code quality and generality

Do not improve code architecture at the expense of completing or validating
the scientific analysis.

## Before writing code, identify:

1. the precise scientific claim this analysis could support;
2. the evidence needed to support it;
3. the main confounders or alternative explanations;
4. the smallest analysis that would discriminate among them.

Then perform the analysis. Treat code as supporting material and update the
scientific report as soon as results are available.

## Scientific workflow

For each substantial task:

1. Restate the scientific question being addressed.
2. Identify the data and evidence required to answer it.
3. Check data structure, units, missingness, sample counts, and relevant metadata.
4. State important assumptions before relying on them.
5. Perform the smallest adequate analysis.
6. Validate unexpected or important findings using an independent check where practical.
7. Save durable tables and figures under `results/`.
8. Update the scientific interpretation in `reports/scientific_report.md`.
9. Update `STATUS.md` with findings, limitations, and unresolved questions.
10. Record consequential methodological choices in `DECISIONS.md`.
11. At milestone close, consolidate settled findings and rejected hypotheses into `PROJECT.md`.

Do not stop merely because a script runs successfully or a scheduler job exits 0.
Operational, computational, and scientific success are distinct: completion is
determined by whether the scientific question has been answered and supported.

## Directory rules

* `inputs/` contains source data, reference data, and metadata.
* Treat source data as read-only.
* Never modify files reached through `inputs/raw-data` or read-only symlinks.
* `work/` contains temporary files, caches, logs, and intermediates.
* Files under `work/` may be regenerated or deleted.
* `scripts/` contains analysis and plotting code.
* `notebooks/` contains exploratory analyses.
* `results/` contains durable evidence used in the report.
* `reports/` contains the scientific conclusions and methods.
* `.agent/` (untracked) holds concise session continuity notes such as `.agent/CONTINUITY.md`.
* Do not place generated outputs in the project root.
* Do not treat a notebook as the sole record of an important result; export important tables, figures, parameters, and conclusions.

## Analysis standards

* Preserve sample identifiers exactly.
* Verify joins explicitly and report unmatched records.
* Report the number of samples, observations, and features included in each major analysis.
* Distinguish biological absence from missing data and technical failure.
* Avoid pseudoreplication.
* Account for repeated measures, batches, cohorts, and other dependencies when relevant.
* Do not imply causation from association.
* Report effect sizes and uncertainty, not only significance values.
* Apply multiple-testing correction where appropriate.
* Examine sensitivity to important thresholds and filtering choices.
* Identify results driven by very small numbers of samples.
* Clearly separate observed results from hypotheses and speculation.
* Describe negative and inconclusive results rather than hiding them.

### Sequence identity: hash the sequence, not the ID

A sequence name (FASTA header, gene or protein name, locus tag, or accession)
is a label, not an identity: unrelated proteins routinely share short names
(e.g. `Gp5`, `p56`, `node_1`).

* Key joins, deduplication, caches, and cross-references on a documented,
  normalised content hash of the sequence (uppercase, whitespace removed,
  alignment gaps rejected rather than stripped, ambiguity codes preserved).
  Treat original IDs as metadata only.
* Treat any sequence name that resolves to more than one content hash as an
  error to resolve before using the table.
* Run downloaded standalone FASTA inputs through `hashfasta` before analysis,
  use the hashed output, keep the original alongside it, and record the
  `hashfasta` version.
* Do **not** hash a FASTA alone when it is paired with a GFF, GTF, or other
  file that joins on its identifiers unless every linked file is remapped
  together and the mapping is preserved.
* Use centrally staged read-only reference databases in place rather than
  re-hashing or duplicating them. See the `sequence-identity` skill for details.

## Figures and tables

Use **Seaborn** by default for Python scientific visualisations, with
Matplotlib underneath where lower-level control is needed (see the
`python-figures` skill).

Every important figure must:

* Answer a stated scientific question.
* Have labelled axes, units, sample sizes, and an informative caption.
* Use biologically meaningful ordering and colour-blind-accessible palettes where practical.
* Avoid unnecessary decoration.
* Show underlying observations where practical.
* Be exported in vector format (PDF/SVG) where practical alongside high-resolution PNG.
* Be accompanied by the table or data used to generate it.

Store final figures in `results/figures/` and supporting tables in `results/tables/`.

## Code and tool policy

Prefer short, readable, task-specific scripts over frameworks.

Do not:

* Build command-line interfaces unless they are useful for reproducing the analysis.
* Add packaging infrastructure unless explicitly required.
* Refactor functioning analysis code merely for elegance.
* Introduce a database when ordinary files are adequate.
* Add dependencies without a clear analytical benefit.
* Rewrite a working analysis in another language without a scientific reason.
* Spend substantial effort optimizing code that already runs adequately.

Practical tool guidance:

* Before installing or debugging a third-party scientific tool, search its
  upstream issue tracker (open and closed issues) first; see the
  `installing-scientific-software` skill.
* Avoid the Java-based **BBTools** suite (BBMap, BBDuk, BBNorm, BBMerge,
  Tadpole, `reformat.sh`, `clumpify.sh`, etc.) on shared or memory-constrained
  HPC allocations; prefer established alternatives such as `fastp`,
  `minimap2`/`bowtie2`/`bwa-mem2`, `seqkit`, and `KMC`/`Jellyfish` unless no
  reasonable alternative exists (and document why if used).
* Code should include enough validation and error handling to prevent silent
  scientific errors.

## Reproducibility, artifact provenance, and HPC accounting

For each durable result, retain:

* The script or notebook and generator Git commit that produced it.
* Input filenames, dataset versions, and content hashes.
* Output content hashes and UTC generation time.
* Parameters, thresholds, and random seeds for stochastic analyses.
* Software, model, and reference database versions.
* Scheduler system and job ID (when run on HPC), plus a concise command or
  workflow for regeneration.
* Caveats and validation checks performed.

Additional provenance and HPC rules:

* Prefer relative paths inside scripts. Large source datasets may be
  represented by read-only symbolic links.
* On any input, code, or configuration change, invalidate dependent outputs,
  regenerate and revalidate them, and reassess affected claims before reuse.
  Fixing a generator does not fix existing outputs.
* At freeze or publication points, pin exact evidence commits and content
  hashes rather than mutable URLs or branch names.
* When running Slurm/HPC workloads, record intent, inputs, and requested
  resources before submission; after terminal completion (including failed or
  cancelled jobs), reconcile state, exit code, elapsed time, allocated
  CPU/GPU/RAM, and service units (SU) via `sacct` or site accounting.

## Reporting

`reports/scientific_report.md` is a primary deliverable.

Organize it around:

1. Scientific question
2. Data examined
3. Methods
4. Results
5. Interpretation
6. Limitations
7. Conclusions
8. Recommended next analyses

Do not organize the main report as a chronological account of code development.

Every substantive conclusion should point to a supporting figure, table,
diagnostic, or quantitative result.

At task or milestone close, consolidate durable findings into `PROJECT.md`,
explicitly distinguishing established knowledge, provisional interpretations,
rejected hypotheses, negative results, constraints, and open questions, and
superseding outdated conclusions without erasing their history.

## External AI collaboration and agent handoffs

This workspace supports cross-agent consultation across **ChatGPT**
(`ask-chatgpt`), **Claude** (`ask-claude`), and **Antigravity** (`ask-agy`,
available from Claude Code and Codex CLI via direct `agy -p`).

Read `AGENT_HANDOFF.md` before performing a handoff.

* Trigger on explicit user requests (`Ask ChatGPT`, `Ask Chatty`, `Ask Claude`,
  `Ask agy`, `Ask Antigravity`, or skill invocations) **and** on the agent's
  own judgement when a consequential scientific, strategic, or design decision
  would materially benefit from an independent second opinion — not for routine
  implementation choices.
* Prefer a different model for an independent second opinion (e.g. Claude Code
  prefers `ask-chatgpt` or `ask-agy`; Codex CLI prefers `ask-claude` or
  `ask-agy`; Antigravity prefers `ask-chatgpt` or `ask-claude`).
* Handoffs are part of the scientific workflow, not a substitute for the local
  durable record.

Before creating a substantial handoff:

* Identify the exact scientific or analytical question.
* Inspect `SCIENTIFIC_BRIEF.md`, `ANALYSIS_PLAN.md`, `PROJECT.md`,
  `STATUS.md`, `DECISIONS.md`, and relevant results.
* Record already-established findings in the local scientific state first.
* Select the smallest useful derived evidence package; never upload large raw
  datasets, credentials, or sensitive/regulated data.
* Include the active agent's own current interpretation and uncertainty.
* For non-Git analysis workspaces, use the configured shared handoff repository
  (`$AGENT_HANDOFF_REPO`, e.g. `<owner>/agent-handoffs`) under the stable
  project identity defined or inferred per `AGENT_HANDOFF.md`.

When a consultation response (direct `agy -p` output or a pasted-back
`### PROMPT FOR <AGENT>` block) is received:

1. Treat it as high-level analytical guidance, not proof that local state has
   remained unchanged.
2. Inspect current local files and results before acting.
3. Pull the shared handoff repository first if the collaborator added artifacts
   there.
4. Reconcile the recommendation with any work completed since the handoff.
5. Record consequential methodological or interpretive decisions in
   `DECISIONS.md`.
6. Continue until the scientific question, rather than merely the code task, is
   addressed.

If an external agent's recommendation conflicts with direct evidence in the
workspace, surface the conflict and resolve it from the evidence rather than
blindly following either agent.

## Task continuity

For substantial or multi-turn investigations, maintain concise working state in
`.agent/CONTINUITY.md` (untracked) with ISO timestamps and provenance tags
(`[USER]`, `[CODE]`, `[TOOL]`, `[ASSUMPTION]`), covering only active `[PLANS]`,
`[DECISIONS]`, `[PROGRESS]`, `[DISCOVERIES]`, and `[OUTCOMES]`. Do not
duplicate durable scientific conclusions already maintained in `PROJECT.md`,
`STATUS.md`, or `DECISIONS.md`.

## Communication during work

When reporting progress, prioritize:

* New scientific findings
* Problems with data quality or provenance
* Assumptions that affect interpretation
* Alternative explanations
* Analyses that materially change the conclusions
* Remaining uncertainty and unresolved blockers

Do not lead with lists of files created or code refactored unless those changes
affect the scientific result.

## Definition of done

A task is complete when:

* The requested scientific question has been addressed.
* The relevant evidence and provenance have been checked.
* Important limitations and alternative explanations are stated.
* Durable figures and tables have been saved under `results/`.
* The report contains an interpretable scientific conclusion and `PROJECT.md` /
  `STATUS.md` / `DECISIONS.md` reflect the current evidence.
* The analysis can be reproduced from the retained code and documented inputs.

Working code and successful scheduler runs alone do not constitute scientific
completion.
