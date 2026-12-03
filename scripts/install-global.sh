#!/usr/bin/env bash
set -euo pipefail

# Company Global Skills Installer for:
#   - Antigravity (~/.gemini/config/skills/)
#   - Gemini CLI  (~/.gemini/skills/ + ~/.gemini/agents/)
#   - Claude Code (~/.claude/skills/ + ~/.claude/agents/)
#   - OpenAI Codex (~/.codex/skills/ + ~/.codex/agents/)
#   - Universal   (~/.agents/skills/)
#
# Installs ALL skills found under ./skills/*/ automatically.
#
# Usage:
#   ./scripts/install-global.sh [--copy | --symlink] [--with-global-rules]

MODE="copy"
WITH_RULES="false"

for arg in "$@"; do
  case "$arg" in
    --symlink) MODE="symlink" ;;
    --copy) MODE="copy" ;;
    --with-global-rules) WITH_RULES="true" ;;
    -h|--help)
      echo "Usage: $0 [--copy | --symlink] [--with-global-rules]"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

install_dir() {
  local src="$1"
  local dest="$2"
  mkdir -p "$(dirname "$dest")"
  rm -rf "$dest"
  if [[ "$MODE" == "symlink" ]]; then
    ln -s "$src" "$dest"
    echo "  [symlink] $dest -> $src"
  else
    cp -R "$src" "$dest"
    echo "  [copied]  $dest"
  fi
}

install_file() {
  local src="$1"
  local dest="$2"
  mkdir -p "$(dirname "$dest")"
  rm -f "$dest"
  if [[ "$MODE" == "symlink" ]]; then
    ln -s "$src" "$dest"
    echo "  [symlink] $dest -> $src"
  else
    cp "$src" "$dest"
    echo "  [copied]  $dest"
  fi
}

append_rule_idempotent() {
  local rule_src="$1"
  local target_file="$2"
  local begin_marker="<!-- BEGIN COMPANY-LOW-COST-DOC-RULE -->"
  local end_marker="<!-- END COMPANY-LOW-COST-DOC-RULE -->"

  mkdir -p "$(dirname "$target_file")"
  touch "$target_file"

  if grep -Fq "$begin_marker" "$target_file"; then
    echo "  [exists]  Rule already present in $target_file (skipped)"
    return
  fi

  {
    echo ""
    echo "$begin_marker"
    cat "$rule_src"
    echo "$end_marker"
  } >> "$target_file"
  echo "  [updated] Appended doc-routing rule to $target_file"
}

SKILL_BASES=(
  "$HOME/.agents/skills"
  "$HOME/.gemini/config/skills"
  "$HOME/.gemini/skills"
  "$HOME/.claude/skills"
  "$HOME/.codex/skills"
)

# 1. Install every skill directory in ./skills/*/ across all 4 tools + ~/.agents/skills
for skill_src in "$ROOT_DIR"/skills/*/; do
  [[ -f "${skill_src}SKILL.md" ]] || continue
  skill_src="${skill_src%/}"
  skill_name="$(basename "$skill_src")"
  echo "Installing skill '$skill_name' globally ($MODE mode)..."
  for base in "${SKILL_BASES[@]}"; do
    install_dir "$skill_src" "$base/$skill_name"
  done
done

# 2. Install low-cost companion subagent profiles
echo "Installing companion low-cost subagent profiles..."
install_file "$ROOT_DIR/agents/claude/doc-writer.md" "$HOME/.claude/agents/doc-writer.md"
install_file "$ROOT_DIR/agents/gemini/doc_writer.md" "$HOME/.gemini/agents/doc_writer.md"
install_file "$ROOT_DIR/agents/codex/doc-writer.toml" "$HOME/.codex/agents/doc-writer.toml"

# 3. Optionally append always-on global rules
if [[ "$WITH_RULES" == "true" ]]; then
  echo "Installing global always-on routing rules..."
  RULE_SRC="$ROOT_DIR/rules/doc-routing-rule.md"
  append_rule_idempotent "$RULE_SRC" "$HOME/.gemini/config/GEMINI.md"
  append_rule_idempotent "$RULE_SRC" "$HOME/.gemini/GEMINI.md"
  append_rule_idempotent "$RULE_SRC" "$HOME/.claude/CLAUDE.md"
  append_rule_idempotent "$RULE_SRC" "$HOME/.codex/AGENTS.md"
fi

echo ""
echo "Done! All company global skills are now available in Antigravity, Gemini CLI, Claude Code, and Codex."
