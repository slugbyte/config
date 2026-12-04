#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

source "$SCRIPT_DIR/../../lib.sh" "$@"

# defaults and login items are macos only.
if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "[SKIP] macos tweaks are macos only"
  exit 0
fi

#############################################################################
# FUNCTIONS
#############################################################################
# Space padded so membership is a substring test (bash 3.2 has no assoc arrays).
restart_list=" "

# Write a default only when it differs, and queue the process that must
# restart to pick it up. Removing a call does not revert the setting.
# $ set_default <domain> <key> <bool|string> <value> <Finder|Dock|SystemUIServer|none>
set_default(){
  local domain="$1" key="$2" type="$3" value="$4" restart="$5"
  if [[ "$type" != "bool" && "$type" != "string" ]]; then
    echo "[ERROR] set_default: unsupported type: $type" >&2
    exit 1
  fi

  # defaults read prints bools as 1/0.
  local expected="$value"
  if [[ "$type" == "bool" ]]; then
    if [[ "$value" == "true" ]]; then expected="1"; else expected="0"; fi
  fi

  local current
  current="$(defaults read "$domain" "$key" 2>/dev/null || true)"
  if [[ "$current" == "$expected" ]]; then
    echo "[OK] $domain $key = $value"
    return 0
  fi

  run_safe defaults write "$domain" "$key" "-$type" "$value"
  echo "[DEFAULT] $domain $key -> $value"
  if [[ "$restart" != "none" && "$restart_list" != *" $restart "* ]]; then
    restart_list="$restart_list$restart "
  fi
}

#############################################################################
# DEFAULTS
#############################################################################
# This list is the source of truth for which tweaks are applied.

# See real file types instead of guessing from icons.
set_default NSGlobalDomain AppleShowAllExtensions bool true Finder
# Show where a Finder window is and how many items it holds.
set_default com.apple.finder ShowPathbar bool true Finder
set_default com.apple.finder ShowStatusBar bool true Finder
# Keep .DS_Store litter off shared drives and USB sticks.
set_default com.apple.desktopservices DSDontWriteNetworkStores bool true Finder
set_default com.apple.desktopservices DSDontWriteUSBStores bool true Finder

# Screenshots go to Dropbox so they sync and stay off the Desktop. Skip on a
# fresh machine where Dropbox has not been set up, so macOS is not pointed at
# a folder that a later Dropbox sync would shadow.
screenshot_dir="$HOME/Dropbox/data/image/screenshot"
if [[ -d "$HOME/Dropbox" ]]; then
  run_safe mkdir -p "$screenshot_dir"
  set_default com.apple.screencapture location string "$screenshot_dir" SystemUIServer
else
  echo "[SKIP] ~/Dropbox missing, screenshot location left alone"
fi

#############################################################################
# LOGIN ITEMS
#############################################################################
# noTunes only blocks Music while it is running, so it must start at login.
# install/brew runs before this script (glob order), so the app exists by now.
notunes_app="/Applications/noTunes.app"
if [[ ! -d "$notunes_app" ]]; then
  echo "[SKIP] $notunes_app missing, login item not added"
elif $DRY_RUN; then
  # Skipped in dry run because reading login items can trigger an
  # Automation permission prompt.
  echo "[MOCK] add login item noTunes (if missing)"
else
  login_items="$(osascript -e 'tell application "System Events" to get the name of every login item')"
  if [[ ", $login_items, " == *", noTunes, "* ]]; then
    echo "[OK] login item noTunes"
  else
    osascript -e "tell application \"System Events\" to make login item at end with properties {path:\"$notunes_app\", hidden:true}" >/dev/null
    echo "[LOGIN_ITEM] noTunes"
  fi
fi

#############################################################################
# RESTART
#############################################################################
# Only restart what a changed default needs. killall fails when the process
# is not running, which is fine.
for process_name in $restart_list; do
  run_safe killall "$process_name" || true
  echo "[RESTART] $process_name"
done
