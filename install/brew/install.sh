#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

source "$SCRIPT_DIR/../../lib.sh" "$@"

# The Brewfile only lists mac casks.
if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "[SKIP] brew is macos only"
  exit 0
fi

# Installing Homebrew itself is a manual, one time step.
if ! command -v brew >/dev/null 2>&1; then
  echo "[SKIP] brew not on PATH, install Homebrew first" >&2
  exit 0
fi

brewfile="$SCRIPT_DIR/Brewfile"

# Check first so a satisfied run is quiet and never touches the network.
if brew bundle check --file="$brewfile" >/dev/null 2>&1; then
  echo "[OK] Brewfile satisfied"
  exit 0
fi

# Not through run_safe: it hides output, and a failing install should be readable.
# --no-upgrade because this is setup, not an updater.
if $DRY_RUN; then
  echo "[MOCK] brew bundle install --file=$brewfile --no-upgrade"
else
  brew bundle install --file="$brewfile" --no-upgrade
fi
