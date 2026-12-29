# Vibe Analysis

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.21833903.svg)](https://doi.org/10.5281/zenodo.21833903)

This repository is a template and multi-agent harness for using AI coding agents (**Codex CLI**, **Claude Code**, and **Antigravity / `agy`**) as scientific collaborators rather than only code generators. It provides:

1. **A scientific analysis workspace template** (at the repository root): a scientific brief, an evidence-driven analysis plan, durable project memory, provenance rules, and multi-agent consultation policy.
2. **A shared multi-agent global configuration and skill library** (under [`agents/`](agents/README.md)): shared `AGENTS.md` operating rules, per-agent overlays for Codex CLI, Claude Code, and Antigravity, on-demand `skills/` to keep session startup small, and an installer (`agents/build.sh`) adapted from [`linsalrob/pawsey/agents/`](https://github.com/linsalrob/pawsey/tree/main/agents).

Our worked example in `SCIENTIFIC_BRIEF.md` and `ANALYSIS_PLAN.md` concerns population genomics and remote-family discovery for a bacteriophage. Replace that scientific content with your own project, while retaining the separation of responsibilities among the files. That separation is what helps an agent remain scientifically directed across long, multi-session investigations.

## Quick start

### 1. Optional: install the shared global agent instructions and skills

If you want your CLI agents (Codex CLI, Claude Code, and Antigravity) to share the global operating rules and on-demand skills (`ask-chatgpt`, `ask-claude`, `ask-agy`, `sequence-identity`, `python-figures`, `installing-scientific-software`, `pr-workflow`, plus HPC/Setonix examples):

```bash
# Optional: enable GitHub-backed cross-agent handoffs (add to ~/.bashrc)
export AGENT_GH_OWNER="your-github-username"
export AGENT_HANDOFF_REPO="your-github-username/agent-handoffs"

bash agents/build.sh
```

See [`agents/README.md`](agents/README.md) for details, including why `build.sh` installs real copies instead of symlinks, how Antigravity's 24 KB per-file rule cap is handled, and how the `post-merge` hook keeps installed copies in sync after `git pull`.

### 2. Start your agent in the analysis workspace

Launch **Codex CLI**, **Claude Code**, or **Antigravity** in the project directory and give it this prompt:

```text
Read AGENTS.md, SCIENTIFIC_BRIEF.md, ANALYSIS_PLAN.md, PROJECT.md, STATUS.md,
and DECISIONS.md if they are present (and .agent/CONTINUITY.md if continuing
an earlier session). If some are not yet present, we will create them as we
proceed. Summarise the current scientific state in no more than ten lines,
then continue with the highest-value unresolved analysis. Do not begin by
refactoring code.
```

> **Note for Claude Code users:** Claude Code auto-loads `CLAUDE.md` rather than `AGENTS.md`. This template includes a root [`CLAUDE.md`](CLAUDE.md) that points Claude Code straight to `AGENTS.md`, so Codex CLI, Claude Code, and Antigravity all follow the same workspace rules automatically.

## How the workspace works

The core documents answer different questions:

| File | Question it answers | How the agent uses it |
| --- | --- | --- |
| `SCIENTIFIC_BRIEF.md` | What are we trying to discover, and why? | Establishes hypotheses, scientific questions, available evidence, scope, non-goals, and success criteria. |
| `ANALYSIS_PLAN.md` | What evidence and analyses could answer those questions? | Provides phases, controls, outputs, decision gates, validation criteria, and stop conditions. |
| `AGENTS.md` (and `CLAUDE.md`) | How must the agent behave while doing the work? | Supplies persistent operating rules: scientific validity first, source data read-only, sequence identity by content hash, explicit assumptions, provenance, durable evidence, and reporting obligations. |
| `PROJECT.md` | What durable scientific knowledge has been established? | Consolidates settled findings, provisional interpretations, rejected hypotheses, negative results, constraints, and open questions across the life of the project. |
| `STATUS.md` | What is currently known, uncertain, blocked, or next? | Acts as concise scientific working memory across sessions. It should reflect evidence, not merely task completion. |
| `DECISIONS.md` | Why were consequential methodological choices made? | Preserves choices about thresholds, exclusions, models, statistical methods, and changes of direction, plus which downstream outputs must be revalidated. |
| `AGENT_HANDOFF.md` | How do agents consult ChatGPT, Claude, or Antigravity? | Defines the project slug, shared handoff repository (`agent-handoffs`), evidence selection, data governance, and paste-back/reconciliation rules. |
| `.agent/CONTINUITY.md` | What in-flight state should survive across turns or restarts? | Untracked, concise working state (job IDs, active plans, discoveries) for long-running or multi-turn sessions. |
| `agents/` | How are global multi-agent rules and skills installed? | Holds the reusable shared base, per-agent overlays, on-demand `skills/`, and `build.sh` installer. |
| `README.md` | How should a person adopt and operate this template? | Provides the human-facing entry point. |

Together they create a feedback loop:

```text
Scientific question
        ↓
Evidence and analysis plan
        ↓
Agent inspects data and performs the smallest adequate analysis
        ↓
Durable tables, figures, diagnostics, provenance, and report conclusions
        ↓
Status, decisions, and durable project knowledge updated from the evidence
        ↓
Optional independent second opinion (ChatGPT / Claude / Antigravity)
        ↓
Next question or revised analysis
```

This is deliberately not a prompt that tells an agent to execute a fixed pipeline from beginning to end. The decision gates in the plan require the evidence to determine what happens next. Unexpected findings, missing metadata, confounding, or failed assumptions should change the investigation.

## Multi-agent setup and on-demand skills

Global rules live under [`agents/`](agents/README.md) and are split into two layers so session startup stays small and fast:

- **Always-loaded core (`agents/AGENTS.md` + per-agent overlays):** core safety, git workflow, HPC/Slurm lifecycle, scientific data standards, external AI collaboration policy, and long-horizon scientific agent practices (identity/authority, HPC accounting, artifact provenance, coordination, recovery, structured evaluation, and durable knowledge).
- **On-demand skills (`agents/skills/*/SKILL.md`):** detailed procedures loaded only when relevant:
  - **Cross-agent consultation:** `ask-chatgpt`, `ask-claude`, and `ask-agy` (direct local `agy -p --mode plan` consultation from Claude Code or Codex CLI, with optional GitHub issue logging).
  - **Scientific computing & reproducibility:** `sequence-identity` (hashing sequences by content and running standalone downloaded FASTAs through `hashfasta`), `python-figures` (Seaborn on top of Matplotlib defaults), `installing-scientific-software` (searching upstream open & closed issues first), and `pr-workflow` (versioning and resolving GitHub review threads).
  - **HPC / Setonix examples:** `setonix-large-campaigns`, `setonix-conda-envs`, `setonix-rust`, `setonix-structure-prediction`, and `video-editing` (adapt or remove if you run on another cluster).

## What to change for a new project

Start by copying the repository, then edit the documents in this order.

### 1. Rewrite `SCIENTIFIC_BRIEF.md`

Replace all example-specific content, including:

- the system, organism, cohort, treatment, or phenomenon being studied;
- the central hypothesis and primary scientific questions;
- input datasets, metadata, identifiers, units, and known sample counts;
- the scientific scope and explicit non-goals;
- expected confounders and plausible alternative explanations;
- the evidence required for each claim;
- meaningful deliverables and success criteria.

Write questions that can be answered or narrowed by evidence. Distinguish exploratory aims from confirmatory tests, and do not encode the hoped-for conclusion as an assumption.

### 2. Adapt `ANALYSIS_PLAN.md`

Replace the phage-specific work packages with the smallest analyses capable of discriminating among the hypotheses. For each phase, define:

- its scientific objective;
- required inputs and metadata;
- data-quality checks, units, missingness checks, and sample counts;
- baselines and controls;
- confounders and dependency structure, such as repeated measures or batches;
- methods and configurable thresholds;
- durable tables, figures, diagnostics, and report sections;
- a decision gate stating when to proceed, revise, or stop;
- independent validation for important or unexpected findings where practical.

Avoid turning the plan into a speculative catalogue of every analysis that might be possible. A shorter plan with explicit evidence requirements and decision gates is usually more useful than a large pipeline that the available data cannot support.

### 3. Specialise `AGENTS.md` and `AGENT_HANDOFF.md` cautiously

Keep the general scientific safeguards in `AGENTS.md`, and adjust project-specific details such as:

- required documents and their reading order;
- source-data and sensitive-data locations;
- expected output directories;
- domain-specific statistical standards;
- compute environment, scheduler, or approved workflow conventions;
- the primary scientific report path;
- project-specific completion criteria.

In `AGENT_HANDOFF.md`, replace `project_slug: auto` with a stable project identifier (e.g. `HAB`, `PhageAtlas`, `CF-metagenomes`) if you plan to use the shared `agent-handoffs` repository.

Instructions closer to a working subdirectory can be placed in another `AGENTS.md` (and a companion `CLAUDE.md` pointer if needed); agents apply the nearest relevant instructions. Use that mechanism for genuinely different subprojects, not to weaken repository-wide safety or scientific standards.

### 4. Initialise `PROJECT.md`, `STATUS.md`, and `DECISIONS.md`

Before the first analysis, populate `STATUS.md` with the current question, confirmed inputs, known data-quality issues, and the next highest-value analysis. Leave unsupported finding sections empty rather than filling them with expectations.

Consolidate established, evidence-backed conclusions into `PROJECT.md` as milestones close so future sessions and collaborating agents share a single durable source of scientific truth.

Add entries to `DECISIONS.md` only for choices that affect interpretation or reproducibility. A useful entry records the date, decision, evidence or rationale, alternatives considered, consequences, and any downstream artifacts that must be regenerated or revalidated.

## What to leave alone

Preserve the following principles unless the scientific domain genuinely requires a stricter version:

- Scientific validity and correct interpretation take priority over code elegance.
- Source data are read-only; derived outputs go to separate locations.
- Original sample identifiers and provenance are preserved.
- Biological sequences are identified by normalised content hash (e.g. `HashFASTA`), never by FASTA header or gene name alone; FASTAs paired with identifier-joined GFF/GTF files are kept paired unless all linked files are remapped together.
- Joins, missingness, units, sample counts, exclusions, and unmatched records are checked explicitly.
- Observations, interpretations, hypotheses, and unresolved uncertainty remain distinct.
- Effect sizes and uncertainty accompany significance tests.
- Repeated measures, batches, cohorts, leakage, multiple testing, and pseudoreplication are addressed where relevant.
- Simple, interpretable baselines precede complex or AI-based methods.
- Figures use Seaborn on top of Matplotlib by default, with clear labels, units, sample sizes, vector + raster exports, and supporting tables.
- Key outputs record full provenance (input/output content hashes, generator commit, command/params/seed, software/database versions, scheduler job ID, UTC timestamp) and are invalidated and regenerated when inputs or code change.
- Operational success, computational/scheduler success, and scientific validity are evaluated separately.
- Negative and inconclusive results are reported rather than hidden.
- The agent stops at genuine decision gates instead of silently inventing metadata, resolving ambiguity, or forcing a result.
- Working code is not treated as scientific completion.

Also leave `LICENSE` and its attribution unchanged unless the copyright holder intentionally chooses different licensing terms.

## Recommended directory layout

The documents describe a useful separation between immutable inputs, temporary work, reproducible analysis, durable evidence, interpretation, and reusable agent configuration:

```text
.
├── AGENTS.md               # workspace-level scientific rules (Codex, Antigravity, etc.)
├── CLAUDE.md               # pointer to AGENTS.md for Claude Code
├── SCIENTIFIC_BRIEF.md     # scientific questions, hypotheses, scope, success criteria
├── ANALYSIS_PLAN.md        # phased plan, controls, decision gates, stop conditions
├── PROJECT.md              # durable consolidated scientific knowledge
├── STATUS.md               # concise current scientific working memory
├── DECISIONS.md            # consequential methodological choices
├── AGENT_HANDOFF.md        # multi-agent consultation & data-governance policy
├── agents/                 # optional global multi-agent config, overlays, skills, build.sh
├── .agent/                 # untracked local continuity notes (e.g. CONTINUITY.md)
├── inputs/                 # source data and metadata; treat as read-only
├── work/                   # caches, logs, and regenerable intermediates (untracked)
├── scripts/                # reproducible analysis and plotting code
├── notebooks/              # exploration, not the sole record of key results
├── results/
│   ├── tables/             # durable numerical evidence
│   └── figures/            # final, reproducible figures (PDF/SVG + PNG)
└── reports/
    └── scientific_report.md
```

This layout is a convention, not a requirement. If an existing project already has a coherent structure, update the documents to match it rather than reorganising data merely to resemble this example. Never place large source datasets in Git. Read-only symbolic links can be appropriate on shared or HPC systems.

## Running an investigation with an agent

Open your CLI agent (Codex CLI, Claude Code, or Antigravity) in the repository root after customising the brief and plan. A useful first request is:

> Read `SCIENTIFIC_BRIEF.md`, `ANALYSIS_PLAN.md`, `PROJECT.md`, `STATUS.md`, and `DECISIONS.md`, then audit the repository and inputs according to `AGENTS.md`. Do not modify source data. Report blockers and complete only the smallest analysis needed to pass the first decision gate. Update the scientific report, status, and decisions with evidence.

For later sessions, ask the agent to continue from `STATUS.md` and `PROJECT.md` (plus `.agent/CONTINUITY.md` if present) and verify that the stated next step still follows from the available evidence. Requests should be framed around scientific outcomes, for example:

- “Determine whether the apparent group difference survives adjustment for batch and repeated sampling.”
- “Validate this unexpected association using an independent calculation and update the report.”
- “Compare the complex model with the predefined baseline and quantify when it adds information.”
- “Review the evidence behind each substantive conclusion and identify unsupported claims.”
- “Ask ChatGPT / Ask Claude / Ask agy whether these two competing explanations are distinguishable with the current controls.”

The agent should first inspect the repository, data structure, existing results, environment, and uncommitted changes. It should then perform the smallest adequate analysis, save evidence under `results/`, update the scientific interpretation promptly, and record only consequential decisions.

## Human responsibilities

Agentic work does not remove the need for scientific oversight. A domain expert remains responsible for:

- confirming that the hypothesis and measurements are scientifically meaningful;
- providing correct metadata, units, study design, and data-access constraints;
- reviewing exclusions, thresholds, labels, and causal language;
- approving external actions, disclosure, licence acceptance, sensitive-data use, and compute beyond budget;
- challenging alternative explanations and checking external validity;
- deciding whether evidence is strong enough for publication or operational use.

The agent can make analysis faster and more systematic, but it cannot recover study-design information that was never recorded or turn biased data into a causal experiment.

## Signs the workflow is working

A healthy project accumulates concise, connected evidence: every major conclusion in the scientific report links to a reproducible result with provenance; `PROJECT.md` separates settled knowledge from open questions; `STATUS.md` makes remaining uncertainty obvious; `DECISIONS.md` explains why consequential choices were made; and the analysis plan changes when observed data invalidate its assumptions.

Warning signs include many scripts but no scientific conclusions, undocumented thresholds, findings that exist only in notebooks or chat, unhashed sequence joins that silently collide on gene names, complex AI models without baselines, ignored negative results, or a status file that reports implementation progress without saying what has been learned.

The goal is not autonomous execution for its own sake. The goal is a traceable collaboration in which agents help turn well-posed questions and carefully governed data into defensible scientific knowledge.
