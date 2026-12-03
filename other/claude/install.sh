#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET="$HOME/.claude"

source "$SCRIPT_DIR/../../util/lib.sh" "$@"

run_safe mkdir -p "$TARGET"

link_if_exists "$SCRIPT_DIR/CLAUDE.md"           "$TARGET/CLAUDE.md"
link_if_exists "$SCRIPT_DIR/settings.json"       "$TARGET/settings.json"
link_if_exists "$SCRIPT_DIR/statusline.sh"       "$TARGET/statusline.sh"
link_if_exists "$SCRIPT_DIR/commands"            "$TARGET/commands"

# Skills are linked one by one into a real ~/.claude/skills dir, because Claude
# writes its own synced skills there and those must not land in this repo.
if [[ -L "$TARGET/skills" ]]; then
  run_safe rm "$TARGET/skills"
fi
run_safe mkdir -p "$TARGET/skills"

# Prune links to skills that were removed from this repo, so deleted skills stop loading.
for link in "$TARGET/skills"/*; do
  if [[ -L "$link" && ! -e "$link" && "$(readlink "$link")" == "$SCRIPT_DIR/skills/"* ]]; then
    run_safe rm "$link"
    echo "[PRUNE] $link"
  fi
done

for skill in "$SCRIPT_DIR/skills"/*/; do
  skill="${skill%/}"
  link_if_exists "$skill" "$TARGET/skills/$(basename "$skill")"
done

if (( ${#trashed_filepath_list[@]} > 0 )); then
  echo
  for f in "${trashed_filepath_list[@]}"; do
    echo "WARNING: TRASHED OLD $f"
  done
fi
