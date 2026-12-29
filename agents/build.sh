#!/usr/bin/env bash
# Installs REAL COPIES (not symlinks) of the shared AGENTS.md config and
# skills into ~/.codex/, ~/.claude/, and ~/.gemini/config/.
#
# Why copies instead of symlinks: this repo checkout lives under
# $HOME/GitHubs, which on this system is itself symlinked onto /scratch —
# subject to Pawsey's 21-day scratch purge policy. A symlink into a purged
# path breaks silently and takes down the agents' config with it. GitHub is
# the durable source of truth; run this script (after `git pull` if you're
# restoring onto a fresh /scratch) to (re)install working local copies.
#
# Re-run after editing AGENTS.md, AGENTS.codex.md, AGENTS.claude.md,
# AGENTS.antigravity.md, or anything under skills/. This script also wires up
# a post-merge git hook (see hooks/post-merge) so it reruns itself
# automatically after future `git pull`s — you only need to run it by hand once
# per fresh checkout.
#
# Other users can run this from their own clone. Three settings personalise the
# installed copies (export them in ~/.bashrc so the post-merge hook sees them
# too):
#   AGENT_GH_OWNER      GitHub owner used in the pre-approved `gh` commands
#                       (default: linsalrob)
#   AGENT_HANDOFF_REPO  repo the ask-chatgpt / ask-claude skills push evidence
#                       bundles to, e.g. linsalrob/agent-handoffs. If unset,
#                       handoffs are disabled: those skills are not installed
#                       (previously installed copies are removed) and the
#                       installed instructions tell the agent not to use them.
#   AGENT_RULE_PREFIX   filename prefix for Antigravity rule chunks under
#                       ~/.gemini/config/rules/ (default: vibe-analysis)
#
# Before overwriting an install target, any existing file that this script
# did not write (or that has been edited since) is backed up alongside it as
# <file>.bak.<timestamp>. What this script last wrote is recorded, with
# checksums, in ~/.config/vibe-analysis-agents/installed.sha256.
set -euo pipefail
cd "$(dirname "$0")"

AGENT_GH_OWNER="${AGENT_GH_OWNER:-linsalrob}"
AGENT_HANDOFF_REPO="${AGENT_HANDOFF_REPO:-}"
AGENT_RULE_PREFIX="${AGENT_RULE_PREFIX:-vibe-analysis}"
HANDOFF_SKILLS="ask-chatgpt ask-claude"
CLAUDE_CODEX_ONLY_SKILLS="ask-agy"
echo "GitHub owner: $AGENT_GH_OWNER    handoff repo: ${AGENT_HANDOFF_REPO:-<unset: handoffs disabled>}    rule prefix: $AGENT_RULE_PREFIX"

agents_dir="$(pwd)"
agents_dir_real="$(readlink -f "$agents_dir")"
manifest=~/.config/vibe-analysis-agents/installed.sha256
mkdir -p "$(dirname "$manifest")"
touch "$manifest"
stamp=$(date +%Y%m%d-%H%M%S)

is_own_symlink() {
    local link="$1" raw resolved
    [ -L "$link" ] || return 1
    raw=$(readlink "$link")
    resolved=$(readlink -f "$link" 2>/dev/null || true)
    case "$raw" in
        "$agents_dir"|"$agents_dir"/*) return 0 ;;
    esac
    case "$resolved" in
        "$agents_dir_real"|"$agents_dir_real"/*) return 0 ;;
    esac
    return 1
}

# Handle a legacy symlink at ~/.claude/skills without disconnecting a
# user-managed skills directory symlink.
if [ -L ~/.claude/skills ]; then
    if is_own_symlink ~/.claude/skills; then
        rm -f ~/.claude/skills
        echo "  replaced legacy repo symlink: ~/.claude/skills"
    elif [ -d ~/.claude/skills ]; then
        echo "NOTE: ~/.claude/skills is a user-managed symlink (-> $(readlink ~/.claude/skills)) — leaving it in place."
    else
        mv ~/.claude/skills ~/.claude/skills.bak."$stamp"
        echo "  backed up dangling symlink ~/.claude/skills -> ~/.claude/skills.bak.$stamp (target: $(readlink ~/.claude/skills.bak."$stamp"))"
    fi
fi

prepare_skill_dir() {
    local dir="$1" backup
    [ -L "$dir" ] || return 0
    if is_own_symlink "$dir"; then
        rm -f "$dir"
        echo "  replaced legacy repo symlink: $dir"
    else
        backup="$dir.bak.$stamp"
        mv "$dir" "$backup"
        echo "  backed up symlink $dir -> $backup (target: $(readlink "$backup"))"
        if [ -d "$backup" ]; then
            mkdir -p "$dir"
            cp -a "$backup"/. "$dir"/
        fi
    fi
}

remove_skill_dir_symlink() {
    local dir="$1" backup
    [ -L "$dir" ] || return 0
    if is_own_symlink "$dir"; then
        rm -f "$dir"
        echo "  removed legacy repo symlink: $dir"
    else
        backup="$dir.bak.$stamp"
        mv "$dir" "$backup"
        echo "  backed up symlink $dir -> $backup (target: $(readlink "$backup"))"
    fi
}

install_file() {
    local src="$1" dst="$2" cur recorded
    mkdir -p "$(dirname "$dst")"
    if [ -L "$dst" ]; then
        if is_own_symlink "$dst"; then
            rm -f "$dst"
            echo "  replaced legacy repo symlink: $dst"
        else
            mv "$dst" "$dst.bak.$stamp"
            echo "  backed up symlink $dst -> $dst.bak.$stamp (target: $(readlink "$dst.bak.$stamp"))"
        fi
    elif [ -f "$dst" ] && ! cmp -s "$src" "$dst"; then
        # Back up an existing file unless it is identical to what we're about to
        # install, or is exactly what this script installed last time.
        cur=$(sha256sum "$dst" | cut -d' ' -f1)
        recorded=$(awk -F'\t' -v p="$dst" '$2 == p { print $1 }' "$manifest")
        if [ "$cur" != "$recorded" ]; then
            cp -p "$dst" "$dst.bak.$stamp"
            echo "  backed up $dst -> $dst.bak.$stamp"
        fi
    fi
    rm -f "$dst"
    cp "$src" "$dst"
    {
        awk -F'\t' -v p="$dst" '$2 != p' "$manifest"
        printf '%s\t%s\n' "$(sha256sum "$dst" | cut -d' ' -f1)" "$dst"
    } > "$manifest.tmp"
    mv "$manifest.tmp" "$manifest"
    echo "Installed $dst"
}

# Remove a previously installed file, backing it up first unless it is exactly
# what this script installed last time.
remove_file() {
    local dst="$1" cur recorded
    [ -L "$dst" ] || [ -f "$dst" ] || return 0
    if [ -L "$dst" ]; then
        if is_own_symlink "$dst"; then
            rm -f "$dst"
        else
            mv "$dst" "$dst.bak.$stamp"
            echo "  backed up symlink $dst -> $dst.bak.$stamp (target: $(readlink "$dst.bak.$stamp"))"
        fi
    else
        cur=$(sha256sum "$dst" | cut -d' ' -f1)
        recorded=$(awk -F'\t' -v p="$dst" '$2 == p { print $1 }' "$manifest")
        if [ "$cur" != "$recorded" ]; then
            cp -p "$dst" "$dst.bak.$stamp"
            echo "  backed up $dst -> $dst.bak.$stamp"
        fi
        rm -f "$dst"
    fi
    rmdir "$(dirname "$dst")" 2>/dev/null || true
    awk -F'\t' -v p="$dst" '$2 != p' "$manifest" > "$manifest.tmp"
    mv "$manifest.tmp" "$manifest"
    echo "Removed $dst"
}

# Appended to the installed instructions when handoffs are disabled.
handoff_note() {
    [ -n "$AGENT_HANDOFF_REPO" ] && return 0
    printf '\n\n## Handoffs disabled on this install\n\n'
    printf 'AGENT_HANDOFF_REPO was not set when agents/build.sh installed this file,\n'
    printf 'so the `ask-chatgpt` and `ask-claude` skills are not installed. Ignore\n'
    printf 'those handoff skills in the "External AI collaboration" section above and\n'
    printf 'do not create handoff issues or `agent-handoffs` evidence bundles. (`ask-agy`\n'
    printf 'remains available for Claude Code and Codex CLI via direct local `agy -p`\n'
    printf 'calls, without `agent-handoffs` bundles.) If the user asks for GitHub\n'
    printf 'handoffs, tell them to set AGENT_HANDOFF_REPO (for example in ~/.bashrc)\n'
    printf 'and rerun agents/build.sh.\n'
}

# Substitute the per-user GitHub owner and handoff repo into a source file.
personalise() {
    sed -e "s#linsalrob/agent-handoffs#${AGENT_HANDOFF_REPO:-linsalrob/agent-handoffs}#g" \
        -e "s#--repo linsalrob/#--repo ${AGENT_GH_OWNER}/#g" \
        -e "s#repos/linsalrob/#repos/${AGENT_GH_OWNER}/#g" \
        "$1"
}

# --- AGENTS.md (Codex) / CLAUDE.md (Claude Code) / Antigravity rules ---

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

build_combined() {
    local overlay="$1" out="$2"
    {
        printf '<!-- INSTALLED FILE — do not edit directly.\n'
        printf '     Source: agents/AGENTS.md + agents/%s in linsalrob/Vibe_Analysis.\n' "$overlay"
        printf '     Edit those, commit, push, then rerun agents/build.sh. -->\n\n'
        personalise AGENTS.md
        printf '\n\n'
        personalise "$overlay"
        handoff_note
    } > "$out"
}

build_combined AGENTS.codex.md  "$tmp/AGENTS.codex.md"
build_combined AGENTS.claude.md "$tmp/CLAUDE.md"
{ personalise AGENTS.md; handoff_note; } > "$tmp/AGENTS.md"

install_file "$tmp/AGENTS.codex.md" ~/.codex/AGENTS.md
install_file "$tmp/CLAUDE.md"       ~/.claude/CLAUDE.md
install_file "$tmp/AGENTS.md"       ~/.claude/AGENTS.md   # plain shared base, manual reference only

# Antigravity caps each rule file at 24,000 bytes (truncating on line
# boundaries above that), so split the combined guidance on section boundaries
# into modular always_on rule files under ~/.gemini/config/rules/.
{
    personalise AGENTS.md
    printf '\n\n'
    personalise AGENTS.antigravity.md
    handoff_note
} > "$tmp/ANTIGRAVITY.body.md"

mkdir -p "$tmp/agy-rules"
python3 - "$tmp/ANTIGRAVITY.body.md" "$tmp/agy-rules" "$AGENT_RULE_PREFIX" <<'PY'
import os
import re
import sys

src_path, out_dir, rule_prefix = sys.argv[1], sys.argv[2], sys.argv[3]
MAX_BODY_BYTES = 20000
HARD_CAP_BYTES = 24000

with open(src_path, "r", encoding="utf-8") as f:
    text = f.read()

def split_by_heading(block, prefix):
    parts = []
    cur = []
    fence = None
    for line in block.splitlines(True):
        stripped = line.lstrip()
        m = re.match(r'^(`{3,}|~{3,})', stripped)
        if m:
            marker = m.group(1)
            if fence is None:
                fence = (marker[0], len(marker))
            elif fence[0] == marker[0] and len(marker) >= fence[1] and stripped.strip() == marker[0] * len(stripped.strip()):
                fence = None
        if fence is None and line.startswith(prefix) and cur:
            parts.append("".join(cur))
            cur = [line]
        else:
            cur.append(line)
    if cur:
        parts.append("".join(cur))
    return parts

def split_by_blank_lines(block):
    parts = []
    cur = []
    fence = None
    for line in block.splitlines(True):
        stripped = line.lstrip()
        m = re.match(r'^(`{3,}|~{3,})', stripped)
        if m:
            marker = m.group(1)
            if fence is None:
                fence = (marker[0], len(marker))
            elif fence[0] == marker[0] and len(marker) >= fence[1] and stripped.strip() == marker[0] * len(stripped.strip()):
                fence = None
        cur.append(line)
        if fence is None and line.strip() == "" and len("".join(cur).encode("utf-8")) > MAX_BODY_BYTES // 2:
            parts.append("".join(cur))
            cur = []
    if cur:
        parts.append("".join(cur))
    return parts

def split_to_fit(block):
    if len(block.encode("utf-8")) <= MAX_BODY_BYTES:
        return [block]
    for prefix in ("## ", "### ", "#### "):
        sub = split_by_heading(block, prefix)
        if len(sub) > 1:
            out = []
            for item in sub:
                out.extend(split_to_fit(item))
            return out
    paras = split_by_blank_lines(block)
    if len(paras) > 1:
        out = []
        for item in paras:
            out.extend(split_to_fit(item))
        return out
    # Last resort: split by line boundary.
    out = []
    cur = []
    cur_len = 0
    for line in block.splitlines(True):
        lb = len(line.encode("utf-8"))
        if cur and cur_len + lb > MAX_BODY_BYTES:
            out.append("".join(cur))
            cur = [line]
            cur_len = lb
        else:
            cur.append(line)
            cur_len += lb
    if cur:
        out.append("".join(cur))
    return out

units = split_to_fit(text)
chunks = []
cur = []
cur_len = 0
for unit in units:
    ub = len(unit.encode("utf-8"))
    if cur and cur_len + ub > MAX_BODY_BYTES:
        chunks.append("".join(cur).strip() + "\n")
        cur = [unit]
        cur_len = ub
    else:
        cur.append(unit)
        cur_len += ub
if cur:
    chunks.append("".join(cur).strip() + "\n")

total = len(chunks)
for idx, body in enumerate(chunks, 1):
    header = (
        "---\n"
        "trigger: always_on\n"
        'description: "Shared agent guidance + Antigravity overlay (part %d of %d)"\n'
        "---\n\n"
        "<!-- INSTALLED FILE — do not edit directly.\n"
        "     Source: agents/AGENTS.md + agents/AGENTS.antigravity.md in linsalrob/Vibe_Analysis.\n"
        "     Edit those, commit, push, then rerun agents/build.sh. -->\n\n"
    ) % (idx, total)
    content = header + body
    byte_len = len(content.encode("utf-8"))
    if byte_len > HARD_CAP_BYTES:
        raise SystemExit("ERROR: Antigravity rule chunk %d exceeds %d bytes (%d)" % (idx, HARD_CAP_BYTES, byte_len))
    out_path = os.path.join(out_dir, "%s-%02d.md" % (rule_prefix, idx))
    with open(out_path, "w", encoding="utf-8") as out_f:
        out_f.write(content)
PY

for rule_file in "$tmp/agy-rules"/"${AGENT_RULE_PREFIX}"-*.md; do
    install_file "$rule_file" ~/.gemini/config/rules/"$(basename "$rule_file")"
done

agy_rules_prefix="$HOME/.gemini/config/rules/${AGENT_RULE_PREFIX}-"
while IFS= read -r installed_path; do
    [ -n "$installed_path" ] || continue
    base=$(basename "$installed_path")
    if [ ! -f "$tmp/agy-rules/$base" ]; then
        remove_file "$installed_path"
    fi
done < <(awk -F'\t' -v p="$agy_rules_prefix" 'index($2, p) == 1 { print $2 }' "$manifest")

# --- Skills ---

for skill_dir in skills/*/; do
    name=$(basename "$skill_dir")
    if [ -z "$AGENT_HANDOFF_REPO" ] && [[ " $HANDOFF_SKILLS " == *" $name "* ]]; then
        for s in ~/.codex/skills/"$name" ~/.claude/skills/"$name" ~/.gemini/config/skills/"$name"; do
            if [ -L "$s" ]; then
                remove_skill_dir_symlink "$s"
            else
                remove_file "$s/SKILL.md"
            fi
        done
        continue
    fi
    personalise "$skill_dir/SKILL.md" > "$tmp/$name.SKILL.md"
    prepare_skill_dir ~/.codex/skills/"$name"
    install_file "$tmp/$name.SKILL.md" ~/.codex/skills/"$name"/SKILL.md
    prepare_skill_dir ~/.claude/skills/"$name"
    install_file "$tmp/$name.SKILL.md" ~/.claude/skills/"$name"/SKILL.md
    if [[ " $CLAUDE_CODEX_ONLY_SKILLS " == *" $name "* ]]; then
        if [ -L ~/.gemini/config/skills/"$name" ]; then
            remove_skill_dir_symlink ~/.gemini/config/skills/"$name"
        else
            remove_file ~/.gemini/config/skills/"$name"/SKILL.md
        fi
    else
        prepare_skill_dir ~/.gemini/config/skills/"$name"
        install_file "$tmp/$name.SKILL.md" ~/.gemini/config/skills/"$name"/SKILL.md
    fi
done

# --- Git hook: auto-reinstall after `git pull` ---
# Wires .git/hooks/post-merge (untracked, per-checkout) to the tracked
# agents/hooks/post-merge, so a fresh checkout gets this on the first manual
# build.sh run and every later `git pull` reinstalls itself automatically.

hook_path=$(git rev-parse --git-path hooks/post-merge 2>/dev/null || true)
if [ -n "$hook_path" ]; then
    hook_target="$(pwd)/hooks/post-merge"
    hook_target_real="$(readlink -f "$hook_target")"
    if [ ! -e "$hook_path" ] && [ ! -L "$hook_path" ]; then
        mkdir -p "$(dirname "$hook_path")"
        ln -s "$hook_target" "$hook_path"
        echo "Linked git hook: $hook_path -> $hook_target"
    elif [ -L "$hook_path" ]; then
        existing_target=$(readlink "$hook_path")
        existing_real=$(readlink -f "$hook_path" 2>/dev/null || true)
        if [ "$existing_target" = "$hook_target" ] || [ "$existing_real" = "$hook_target_real" ]; then
            ln -sf "$hook_target" "$hook_path"
            echo "Linked git hook: $hook_path -> $hook_target"
        else
            echo "NOTE: $hook_path is a symlink to $existing_target (not this installer's hook) — leaving it alone."
        fi
    else
        echo "NOTE: $hook_path exists and isn't a symlink this script manages — leaving it alone."
    fi
fi

echo "Done. Everything above is a plain file copy — rerun build.sh after any source edit or after restoring this checkout from GitHub."
