#!/usr/bin/env bash
# Link this skill into Claude's skills dir and wire its always-on rule, so it
# loads on every feature implementation. Idempotent.
#
#   bash install.sh            # personal:  ~/.claude/skills + ~/.claude/rules
#   bash install.sh --project  # this repo: ./.claude/skills + ./.claude/rules

set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NAME="$(basename "$SRC")"

if [[ "${1:-}" == "--project" ]]; then
  BASE=".claude"
else
  BASE="$HOME/.claude"
fi
SKILLS_DIR="$BASE/skills"
RULES_DIR="$BASE/rules"

mkdir -p "$SKILLS_DIR" "$RULES_DIR"
TARGET="$SKILLS_DIR/$NAME"

if [[ -e "$TARGET" || -L "$TARGET" ]]; then
  RESOLVED="$(cd "$TARGET" 2>/dev/null && pwd -P || true)"
  if [[ "$RESOLVED" == "$SRC" ]]; then
    echo "skill: already installed at $TARGET"
  else
    echo "skill: $TARGET exists and points elsewhere ($RESOLVED), leaving it alone" >&2
  fi
else
  ln -s "$SRC" "$TARGET"
  echo "skill: linked $TARGET -> $SRC"
fi

RULE="$RULES_DIR/$NAME.md"
if [[ -e "$RULE" || -L "$RULE" ]]; then
  echo "rule: $RULE already there, leaving it alone"
else
  ln -s "$SRC/rules/$NAME.md" "$RULE"
  echo "rule: linked $RULE (loads the skill on every feature)"
fi

chmod +x "$SRC/scripts/"*.sh 2>/dev/null || true
echo
echo "Done. Start a new Claude session, or run /$NAME to load it now."
