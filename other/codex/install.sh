#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET="$HOME/.codex"
CONF_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

source "$SCRIPT_DIR/../../util/lib.sh" "$@"

run_safe mkdir -p "$TARGET"

# config.toml is left alone: the codex app generates it with version pinned paths
link_if_exists "$CONF_ROOT/other/agent/AGENTS.md" "$TARGET/AGENTS.md"

if (( ${#trashed_filepath_list[@]} > 0 )); then
  echo
  for f in "${trashed_filepath_list[@]}"; do
    echo "WARNING: TRASHED OLD $f"
  done
fi
