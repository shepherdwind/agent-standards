#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 /path/to/repo" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
TARGET_REPO="$1"

if [[ ! -d "$TARGET_REPO" ]]; then
  echo "Target repo does not exist: $TARGET_REPO" >&2
  exit 1
fi

mkdir -p "$TARGET_REPO/.claude/skills/dev"
mkdir -p "$TARGET_REPO/.claude/skills/dev-plan"
mkdir -p "$TARGET_REPO/.claude/skills/dev-master"

cp "$ROOT_DIR/templates/.claude/rules.md" "$TARGET_REPO/.claude/rules.md"
cp "$ROOT_DIR/templates/.claude/settings.json" "$TARGET_REPO/.claude/settings.json"
cp "$ROOT_DIR/templates/.claude/skills/dev/SKILL.md" "$TARGET_REPO/.claude/skills/dev/SKILL.md"
cp "$ROOT_DIR/templates/.claude/skills/dev-plan/SKILL.md" "$TARGET_REPO/.claude/skills/dev-plan/SKILL.md"
cp "$ROOT_DIR/templates/.claude/skills/dev-master/SKILL.md" "$TARGET_REPO/.claude/skills/dev-master/SKILL.md"

{
  echo "<!-- GENERATED FILE. DO NOT EDIT DIRECTLY. -->"
  echo "<!-- Source: agent-standards/templates/AGENTS.base.md -->"
  echo
  cat "$ROOT_DIR/templates/AGENTS.base.md"
  if [[ -f "$TARGET_REPO/AGENTS.local.md" ]]; then
    echo
    echo "## Repository Local Overrides"
    echo
    cat "$TARGET_REPO/AGENTS.local.md"
  fi
} > "$TARGET_REPO/AGENTS.md"

echo "Synced templates to $TARGET_REPO"
