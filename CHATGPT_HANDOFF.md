---
project_slug: auto
handoff_repository: linsalrob/chatgpt-handoffs
---

# ChatGPT handoff policy for vibe analysis

This analysis workspace may consult ChatGPT through the personal Codex
`ask-chatgpt` skill.

The command:

```text
Ask ChatGPT ...
```

should work even when the instantiated analysis directory is not itself a Git
repository.

## Purpose

The handoff is for scientific and analytical consultation, especially when the
next step depends on:

- interpretation of a result;
- comparison of plausible explanations;
- deciding which analysis is most discriminating;
- judging whether evidence supports a claim;
- identifying confounders or missing controls;
- deciding how to communicate a result;
- strategic or methodological choices where a second reasoning agent is useful.

ChatGPT is a collaborator in interpretation and planning. It is not a
replacement for the durable scientific record in this workspace.

## Project identity

`project_slug: auto` means Codex should infer a stable project name from the
scientific brief or analysis-directory name.

When an instantiated project should use an explicit shared name, replace
`auto`, for example:

```yaml
project_slug: HAB
```

or:

```yaml
project_slug: VijiPhage
```

The project slug maps to:

```text
linsalrob/chatgpt-handoffs/projects/<project_slug>/
```

Do not create a new shared project name for every consultation.

## Local scientific state remains authoritative

Before a substantial handoff, inspect the relevant local state:

1. `SCIENTIFIC_BRIEF.md`
2. `ANALYSIS_PLAN.md`
3. `STATUS.md`
4. `DECISIONS.md`
5. `reports/scientific_report.md`
6. relevant durable files under `results/`

If a result is sufficiently established that it belongs in `STATUS.md`,
`DECISIONS.md`, or the scientific report, record it there according to the
normal analysis workflow.

Do not make the GitHub handoff issue the only record of an important scientific
finding.

## What to share

The handoff repository is a bridge between agents. Share the minimum derived
evidence needed to reason about the current question.

Good examples:

- a 20-row table of the strongest associations;
- a compact model-comparison table;
- a summary of sample counts and filtering;
- selected diagnostic statistics;
- a small subset illustrating an anomaly;
- one or two relevant plots;
- a Markdown explanation of a complex intermediate result.

Prefer a useful reduction such as:

```text
top_correlations.tsv
candidate_hosts.tsv
lag_summary.tsv
maltschvirus_vs_dinophyceae.png
```

over:

```text
all_results.tsv
entire_work_directory/
all_intermediate_files/
```

## Handoff snapshots

Question-specific evidence belongs under:

```text
projects/<project>/handoffs/<handoff-id>/
```

A handoff directory should be a small, self-describing snapshot of the evidence
available when the question was asked.

Each handoff must contain a `README.md` explaining:

- the question;
- the state of the analysis;
- key quantitative facts;
- each included artifact;
- important caveats;
- any important local-only files that were deliberately not copied.

## Persistent shared material

Small evidence that will predictably be useful across many consultations may be
stored under:

```text
projects/<project>/shared/snippets/
projects/<project>/shared/figures/
```

Use this sparingly.

Most outputs belong in a question-specific handoff directory so there is no
ambiguity about which version of an artifact supported a particular discussion.

## Images

Figures are encouraged when they materially help interpretation.

For each shared figure:

- use a descriptive filename;
- provide a caption in the handoff README;
- state what observations are shown;
- state important transformations or normalizations;
- include sample size where relevant;
- include a small supporting data table or numerical summary when practical.

This is especially important because an agent may occasionally be unable to
render a repository-hosted image directly.

## Data governance

Never automatically copy:

- patient-identifiable information;
- regulated or restricted health data;
- credentials or secrets;
- source data that cannot appropriately be stored in GitHub;
- large raw sequencing files;
- BAM/CRAM collections;
- complete metagenomic datasets;
- large databases or model files.

For unpublished but non-sensitive research, use only the smallest derived
snippet necessary for the consultation.

The shared handoff repository being private does not make otherwise prohibited
data appropriate to upload.

## After ChatGPT responds

The user's ChatGPT response should end with:

```text
### PROMPT FOR CODEX
```

followed by a self-contained prompt.

When that prompt is pasted back:

1. inspect current local analysis state before acting;
2. if ChatGPT says it added files to `chatgpt-handoffs`, pull that repository;
3. reconcile ChatGPT's recommendation with results generated since the handoff;
4. record consequential decisions in `DECISIONS.md`;
5. update `STATUS.md` and the scientific report as results warrant;
6. continue the scientific analysis rather than merely implementing a list of
   code changes.

The scientific objective remains the governing criterion.
