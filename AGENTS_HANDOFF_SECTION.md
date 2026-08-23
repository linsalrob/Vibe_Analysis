# AGENTS.md section: ChatGPT consultation

Add the following section to the project `AGENTS.md` when using this
Vibe_Analysis template.

---

## ChatGPT consultation and agent handoff

This workspace supports two-way consultation between Codex CLI and ChatGPT.

Read `CHATGPT_HANDOFF.md` before performing a ChatGPT handoff.

When the user says `Ask ChatGPT`, `Ask Chatty`, or explicitly invokes
`$ask-chatgpt`, use the installed personal `ask-chatgpt` skill.

The handoff is part of the scientific workflow, not a substitute for it.

Before creating a substantial handoff:

- identify the exact scientific or analytical question;
- inspect `SCIENTIFIC_BRIEF.md`, `ANALYSIS_PLAN.md`, `STATUS.md`,
  `DECISIONS.md`, and relevant results;
- ensure important established findings are recorded in the local scientific
  state where appropriate;
- select the smallest useful evidence package;
- include Codex's own current interpretation and uncertainty.

For non-Git analysis workspaces, use the shared repository:

```text
linsalrob/chatgpt-handoffs
```

under the project identity defined or inferred according to
`CHATGPT_HANDOFF.md`.

Do not upload large source datasets or sensitive/regulated data merely to make
them visible to ChatGPT. Prefer derived tables, summaries, and selected figures.

When a `### PROMPT FOR CODEX` response from ChatGPT is pasted back into the
session:

1. treat it as high-level analytical guidance, not as evidence that local state
   has remained unchanged;
2. inspect current files and results before acting;
3. pull the shared handoff repository first if ChatGPT added artifacts there;
4. reconcile the recommendation with any work completed since the handoff;
5. record consequential methodological or interpretive decisions in
   `DECISIONS.md`;
6. continue until the scientific question, rather than merely the code task, is
   addressed.

If ChatGPT's recommendation conflicts with direct evidence in the workspace,
surface the conflict and resolve it from the evidence rather than blindly
following either agent.
