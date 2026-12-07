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

# Set when a per-host default changed, so the logout reminder prints once.
logout_needed=false

# Write a per-host global integer default only when it differs. Menu bar
# layout keys are only honored in the ByHost domain, which set_default does
# not reach. Removing a call does not revert the setting.
# $ set_current_host_global_int <key> <value>
set_current_host_global_int(){
  local key="$1" value="$2"

  local current
  current="$(defaults -currentHost read -globalDomain "$key" 2>/dev/null || true)"
  if [[ "$current" == "$value" ]]; then
    echo "[OK] currentHost global $key = $value"
    return 0
  fi

  run_safe defaults -currentHost write -globalDomain "$key" -int "$value"
  echo "[DEFAULT] currentHost global $key -> $value"
  logout_needed=true
}

# Set when a symbolic hotkey changed, so the settings are reloaded once.
hotkeys_changed=false

# Bind a system hotkey (com.apple.symbolichotkeys) only when it differs.
# Removing a call does not revert the hotkey.
# $ set_symbolic_hotkey <hotkey_id> <key_code> <modifier_mask>
set_symbolic_hotkey(){
  local hotkey_id="$1" key_code="$2" modifier_mask="$3"
  local entry_path="AppleSymbolicHotKeys.$hotkey_id"

  # Read through defaults export so the values come from cfprefsd, not a
  # plist file that may be stale.
  local current="" field field_value
  for field in enabled value.parameters.1 value.parameters.2; do
    field_value="$(defaults export com.apple.symbolichotkeys - \
      | plutil -extract "$entry_path.$field" raw - 2>/dev/null || true)"
    current="$current$field_value "
  done
  if [[ "$current" == "true $key_code $modifier_mask " ]]; then
    echo "[OK] hotkey $hotkey_id = key $key_code modifiers $modifier_mask"
    return 0
  fi

  # 65535 means the hotkey has no printable character, only a key code.
  local entry="<dict><key>enabled</key><true/><key>value</key><dict>"
  entry="$entry<key>parameters</key><array><integer>65535</integer>"
  entry="$entry<integer>$key_code</integer><integer>$modifier_mask</integer>"
  entry="$entry</array><key>type</key><string>standard</string></dict></dict>"
  run_safe defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys \
    -dict-add "$hotkey_id" "$entry"
  echo "[HOTKEY] $hotkey_id -> key $key_code modifiers $modifier_mask"
  hotkeys_changed=true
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

# Pack menu bar icons tighter. On a notched display, icons that do not fit
# are hidden behind the notch with no overflow menu, so the default spacing
# makes apps like KeepingYouAwake vanish.
set_current_host_global_int NSStatusItemSpacing 8
set_current_host_global_int NSStatusItemSelectionPadding 6

#############################################################################
# HOTKEYS
#############################################################################
# cmd+shift+left/right switch spaces. This shadows select-to-line-start/end
# in every app, and install/rex unbinds the same keys so Rex does not also
# claim them.
# Modifier mask: cmd (1048576) + shift (131072) + arrow-key flag (8388608).
space_switch_modifier_mask=9568256
# 79 = move left a space, key code 123 = left arrow.
set_symbolic_hotkey 79 123 "$space_switch_modifier_mask"
# 81 = move right a space, key code 124 = right arrow.
set_symbolic_hotkey 81 124 "$space_switch_modifier_mask"

# Reload hotkeys now, otherwise they only apply after the next login.
if $hotkeys_changed; then
  run_safe /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
  echo "[RELOAD] symbolic hotkeys"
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

# Menu bar spacing is read at login and no process restart picks it up.
if $logout_needed; then
  echo "[LOGOUT] log out and back in to apply menu bar spacing"
fi
