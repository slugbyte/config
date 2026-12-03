#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

source "$SCRIPT_DIR/../../util/lib.sh" "$@"

# rex is macos only
if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "[SKIP] rex is macos only"
  exit 0
fi

# link the dir (not the file) so rex's atomic saves land in the repo
TARGET="$HOME/Library/Application Support/com.superlogical.rex"
run_safe mkdir -p "$TARGET"

link_if_exists "$SCRIPT_DIR/Shortcuts" "$TARGET/Shortcuts"

if (( ${#trashed_filepath_list[@]} > 0 )); then
  echo
  for f in "${trashed_filepath_list[@]}"; do
    echo "WARNING: TRASHED OLD $f"
  done
fi
