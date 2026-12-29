---
project_slug: auto
handoff_repository: auto # defaults to $AGENT_HANDOFF_REPO (e.g. <owner>/agent-handoffs)
---

# Multi-agent handoff policy for Vibe Analysis

This workspace supports two-way scientific and strategic consultation across
CLI coding agents (**Codex CLI**, **Claude Code**, **Antigravity / `agy`**) and
external collaborators (**ChatGPT**, **Claude**, and **Antigravity**) using the
skills installed from [`agents/skills/`](agents/skills/):

- **`ask-chatgpt`** — durable GitHub issue + optional compact evidence bundle
  for ChatGPT (`Ask ChatGPT ...`, `Ask Chatty ...`, `$ask-chatgpt`);
- **`ask-claude`** — durable GitHub issue + optional compact evidence bundle
  for Claude (`Ask Claude ...`, `$ask-claude`);
- **`ask-agy`** — direct local `agy -p --mode plan` consultation from Claude
  Code or Codex CLI with optional GitHub issue logging (`Ask agy ...`,
  `Ask Antigravity ...`, `$ask-agy`).

All three workflows work both inside GitHub-backed repositories (**Mode A**)
and inside non-Git scientific/HPC analysis directories (**Mode B**).

## Purpose

Use external consultation when the next step materially depends on an
independent second perspective, especially for:

- interpretation of a result or anomaly;
- comparison of competing biological or statistical explanations;
- deciding which analysis is most discriminating;
- judging whether current evidence supports a claim;
- identifying confounders, leakage, or missing controls;
- reviewing consequential architectural or experimental design choices;
- deciding how to communicate a result clearly.

Prefer a **different model** for an independent second opinion (e.g. Claude
Code prefers `ask-chatgpt` or `ask-agy`; Codex CLI prefers `ask-claude` or
`ask-agy`; Antigravity prefers `ask-chatgpt` or `ask-claude`).

An external collaborator is a partner in reasoning and critique, not a
replacement for the local durable scientific record.

## Autonomous invocation

Agents may initiate a handoff on their own judgement — without waiting for an
explicit user trigger — when an investigation hits a consequential, uncertain
scientific or design decision. When invoking autonomously:

- briefly tell the user what question is being handed off and why;
- do not block unrelated in-scope work while waiting for an asynchronous
  response;
- reserve this for decisions that genuinely matter, not routine coding choices.

## Shared handoff repository and project identity

For non-Git workspaces (Mode B) — or for GitHub repositories (Mode A) when
local/untracked derived summaries or figures are needed — evidence bundles live
in the private repository configured via `$AGENT_HANDOFF_REPO` (for example
`<owner>/agent-handoffs`), cloned locally to
`${AGENT_HANDOFF_DIR:-$HOME/.cache/agent-handoffs}` (or
`CHATGPT_HANDOFF_DIR` / `CLAUDE_HANDOFF_DIR` when set by those skills). Before
reusing an existing cached checkout, verify `git -C "$HANDOFF_DIR" remote
get-url origin` matches the target handoff repository; on mismatch (e.g. after
changing `AGENT_HANDOFF_REPO`), use a separate checkout so evidence is never
pushed to the wrong repository.

`project_slug: auto` means the agent should infer a stable project slug using
this priority:

1. an explicit `project_slug` in `AGENT_HANDOFF.md` (or legacy
   `CHATGPT_HANDOFF.md` / `CLAUDE_HANDOFF.md`);
2. an existing matching directory under `<handoff-repo>/projects/`;
3. the project name or title in `SCIENTIFIC_BRIEF.md`;
4. the current working-directory basename.

When instantiating a project, replace `auto` with a concise, stable slug, for
example:

```yaml
project_slug: PhageAtlas
```

The slug maps to:

```text
<handoff-repo>/projects/<project_slug>/
├── PROJECT.md
├── shared/
│   ├── snippets/
│   └── figures/
└── handoffs/
    └── <handoff-id>/       # e.g. 20261230-053000-lineage-clustering
        ├── README.md
        ├── snippets/
        └── figures/
```

Do not create a new project slug for every consultation.

## Local scientific state remains authoritative

Before a substantial handoff, inspect the relevant local state:

1. `SCIENTIFIC_BRIEF.md`
2. `ANALYSIS_PLAN.md`
3. `PROJECT.md`
4. `STATUS.md`
5. `DECISIONS.md`
6. `reports/scientific_report.md`
7. relevant durable files under `results/`

If a result is already established, record it in `STATUS.md`, `DECISIONS.md`,
`PROJECT.md`, or the scientific report first. Never let a GitHub handoff issue
become the only record of an important scientific finding.

## What to share and size limits

Share the **smallest derived evidence package** that lets the collaborator
reason well about the question.

Good examples:

- a 20-row table of the strongest associations;
- a compact model-comparison table;
- a summary of sample counts, filtering, and unmatched joins;
- selected diagnostic statistics;
- a small subset illustrating an anomaly;
- one or two directly relevant figures with full captions and quantitative
  summaries;
- a concise Markdown explanation of an intermediate result.

Guidance size limits (not targets):

- Markdown/text: under 100 KB per file;
- TSV/CSV/JSON snippets: under 1 MB per file;
- images: under 5 MB each;
- total new material per handoff: under 10 MB;
- **no Git LFS**: if an artifact needs LFS, summarise or subset it instead.

Each handoff directory `projects/<project>/handoffs/<handoff-id>/` must contain
a `README.md` explaining the exact question, objective, current analysis state,
included files, key quantitative facts, caveats, local-only files deliberately
omitted, and the active agent's current assessment.

## Figures

When sharing figures:

- use descriptive filenames;
- provide a caption in the handoff `README.md`;
- state what observations, transformations, normalisations, and sample sizes
  are shown;
- include a small supporting table or quantitative summary in case the
  collaborator cannot render a repository-hosted image directly.

## Data governance

Never automatically copy into a GitHub issue or handoff repository:

- credentials, tokens, passwords, private keys, or secrets;
- patient-identifiable information or regulated/restricted health data;
- confidential or embargoed data whose terms prohibit upload;
- large raw sequencing files (FASTQ, BAM/CRAM, metagenome collections);
- reference databases or model weights;
- raw full session transcripts.

For unpublished but non-sensitive research, share only the minimum derived
snippet required. Private repository status does not override ethics, consent,
institutional, or contractual restrictions.

## Structured evaluation header (long-horizon projects)

For multi-agent or long-horizon scientific projects, prefix durable handoff
issues and updates with a machine-readable header (`null` if unknown; never
guess values):

```yaml
schema: agent-handoff/v1
event_id: null
timestamp: null # UTC
project: null
task_id: null
actor: null
actor_type: null
identity_verified: false
role: null
model: null
system: null
session_id: null
event_type: null # e.g. handoff_requested, handoff_completed, decision_recorded
evidence_commit: null
related_event: null
status: null
scheduler_jobs: [] # system/scheduler/job_id
```

Use `<AGENT> → <TARGET>` issue titles (substituting the real agent name such as
`Codex`, `Claude`, or `Antigravity` — never leave literal `<AGENT>`).

## After a collaborator responds

For browser handoffs (`ask-chatgpt`, `ask-claude`, or fallback `ask-agy`), the
response should end with:

```text
### PROMPT FOR <AGENT>
```

(for example `### PROMPT FOR CODEX`, `### PROMPT FOR CLAUDE`, or
`### PROMPT FOR ANTIGRAVITY`) followed by a self-contained prompt.

When that prompt is pasted back — or when `ask-agy` returns a direct `agy -p`
response:

1. treat it as high-level analytical guidance, not proof that local state has
   remained unchanged;
2. inspect current local files, paths, and results before acting;
3. if the collaborator added files to the shared handoff repository, pull it
   first (`git pull --ff-only`);
4. reconcile the recommendation with any work completed since the handoff;
5. if the recommendation conflicts with direct workspace evidence, surface the
   conflict and resolve it from the evidence rather than blindly deferring;
6. record consequential decisions in `DECISIONS.md` and update `STATUS.md`,
   `PROJECT.md`, and `reports/scientific_report.md` as warranted;
7. continue until the scientific question is answered.
