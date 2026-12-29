# Agent instructions and skills

Shared global instructions, per-agent overlays, and on-demand skills for AI
coding agents (**Codex CLI**, **Claude Code**, and **Antigravity / `agy`**),
adapted from [`linsalrob/pawsey/agents/`](https://github.com/linsalrob/pawsey/tree/main/agents).
They cover scientific data-processing rules, sequence identity (`HashFASTA`),
Seaborn figures, Slurm/HPC lifecycle management, git safety, cross-agent
consultation, and long-horizon scientific agent practices.

## What's here

| Path | What it is |
| --- | --- |
| `AGENTS.md` | The main shared instructions every agent follows. Start here. |
| `AGENTS.claude.md` | Extra instructions for Claude Code only. |
| `AGENTS.codex.md` | Extra instructions for Codex CLI only. |
| `AGENTS.antigravity.md` | Extra instructions for Antigravity (`agy`) only. |
| `skills/` | Guidance loaded only when relevant: second opinions from ChatGPT, Claude, or Antigravity (`ask-chatgpt`, `ask-claude`, `ask-agy`), scientific & git practices (`sequence-identity`, `python-figures`, `installing-scientific-software`, `pr-workflow`), and Pawsey/Setonix HPC examples (`setonix-large-campaigns`, `setonix-conda-envs`, `setonix-rust`, `setonix-structure-prediction`, `video-editing`). |
| `build.sh` | Installs real copies of the instructions and skills into your home directory. |
| `hooks/post-merge` | Git hook wired automatically by `build.sh` to reinstall after every `git pull`. |
| `antigravity/` | Optional Antigravity status-line script (`statusline_long.sh`) and sanitized `settings.example.json`. |

## Install

### Optional: enable cross-agent GitHub handoffs

If you want to use `ask-chatgpt` and `ask-claude` with a private shared
evidence-bundle repository (for non-Git scientific workspaces or untracked
summaries/figures), create a private repository called `agent-handoffs`:

```bash
gh repo create agent-handoffs --private --clone
```

Then add the following lines to your `~/.bashrc` (or shell profile):

```bash
export AGENT_GH_OWNER="your-github-username"
export AGENT_HANDOFF_REPO="your-github-username/agent-handoffs"
```

Once set, your CLI agents can exchange compact evidence bundles and GitHub
issues with ChatGPT and Claude, and `ask-agy` can also log consultations to the
same repository when requested.

*(Note: if `AGENT_HANDOFF_REPO` is not set, `ask-chatgpt` and `ask-claude` are
disabled and not installed; `ask-agy` remains available for Claude Code and
Codex CLI via direct local `agy -p` calls.)*

### Run the installer

From a clone of this repository:

```bash
git clone https://github.com/linsalrob/Vibe_Analysis.git
bash Vibe_Analysis/agents/build.sh
```

This installs real file copies where each agent reads them:

- **Codex CLI:** `~/.codex/AGENTS.md` and `~/.codex/skills/`
- **Claude Code:** `~/.claude/CLAUDE.md` (plus plain shared base `~/.claude/AGENTS.md`) and `~/.claude/skills/`
- **Antigravity (`agy`):** `~/.gemini/config/rules/vibe-analysis-*.md` (auto-split on section boundaries to stay under Antigravity's 24 KB per-file cap, customisable via `AGENT_RULE_PREFIX`) and `~/.gemini/config/skills/`

If you already have your own copies at any target path, `build.sh` backs them
up as `<file>.bak.<timestamp>` first and tracks checksums in
`~/.config/vibe-analysis-agents/installed.sha256`.

## Keeping startup small

Every agent reads the whole of `AGENTS.md` at the start of every session, but
only the one-line description of each skill. Put guidance that matters only for
one kind of task (a tool, a model, a cluster, or a workflow) in a skill under
`skills/<name>/SKILL.md`, and leave a short pointer and any always-applicable
rule in `AGENTS.md`.

## Updating

Edit the source files in `agents/`, not the installed copies in `~/.codex/`,
`~/.claude/`, or `~/.gemini/config/`. Then rerun `agents/build.sh`. After the
first run, the `post-merge` hook reinstalls automatically on every `git pull`.

Files are installed as **real copies, not symlinks**, because HPC scratch
filesystems (such as Setonix `/scratch`) are purged periodically and symlinks
into a purged checkout break agent configuration silently.

## Running local LLMs on HPC (`llama.cpp`)

On Pawsey Setonix (and similar Slurm GPU clusters), prefer **`llama.cpp`**,
not Ollama, inside a Slurm GPU allocation (never on a login node).

### 1. Request a GPU allocation

```bash
salloc -p gpu-dev --account=${PAWSEY_PROJECT}-gpu \
       --nodes=1 --ntasks=1 --gres=gpu:1 --time=00:30:00
```

If the dev queue is too short, use the regular `gpu` partition with a longer
`--time`.

### 2a. Chat in the terminal

```bash
srun --pty <LLAMA_BIN>/llama-cli \
     -m <MODEL_DIR>/Qwen3-32B-Q4_K_M.gguf \
     -ngl 99 -c 8192 --jinja
```

- `-ngl 99` offloads all layers to the GPU.
- `--jinja` uses the chat template stored in the GGUF.
- Recent `llama-cli` builds open in conversation mode by default; add `-cnv` if
  yours shows a raw prompt.
- For Qwen3 models that think by default, put `/no_think` in a message to turn
  reasoning off.
- `Ctrl-C` or `/exit` quits.

### 2b. Run `llama-server` over localhost with API key authentication

For regular Setonix use, see the `serve.slurm` and `interactive.sh` launchers in
[`linsalrob/pawsey/llm/llama.cpp/`](https://github.com/linsalrob/pawsey/tree/main/llm/llama.cpp).
To run `llama-server` manually inside an interactive allocation:

```bash
# salloc keeps your shell on the login node; open a shell on the compute node first:
srun --pty bash
KEYFILE=$(mktemp)   # mode 600; keeps the key off the llama-server command line
head -c 24 /dev/urandom | base64 > "$KEYFILE"
<LLAMA_BIN>/llama-server -m <MODEL> -ngl 99 -c 8192 --jinja \
     --host 127.0.0.1 --port 8080 --api-key-file "$KEYFILE" &
# wait for "server is listening", then on the same compute node:
curl -s http://127.0.0.1:8080/v1/chat/completions \
  -H "Authorization: Bearer $(cat "$KEYFILE")" \
  -H 'Content-Type: application/json' \
  -d '{"messages":[{"role":"user","content":"Hello"}],"max_tokens":256}'
```

- **Binding and authentication:** keep the server on `127.0.0.1` **and** require
  `--api-key-file` (other users on a shared GPU node can reach loopback ports).
  Never bind to `0.0.0.0` on a shared node.
- **Browser access from your laptop:** forward to `127.0.0.1:8080` by
  terminating an SSH tunnel on the compute node through the login node
  (`ssh -N -L 8080:127.0.0.1:8080 -J USER@<login-host> USER@<compute-node>`),
  confirming first that port forwarding complies with your site's policy.
