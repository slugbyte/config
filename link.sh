#!/usr/bin/env bash
set -euo pipefail

#############################################################################
# VARS
#############################################################################
# conf is wherever this repo is cloned, work is its parent dir
conf="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
work="$(dirname "$conf")"
code="$work/code"
temp="$HOME/Downloads"
tilde="~" # for display only, bash 3.2 (macos) prints a literal \~ otherwise
drop="$HOME/Dropbox"

# which os dir to link next to common/
case "$(uname -s)" in
  Darwin) os="mac" ;;
  Linux)  os="linux" ;;
  *) echo "[ERROR] unsupported os: $(uname -s)"; exit 1 ;;
esac

# installers in other/ to skip, space separated (eg: SKIP_INSTALL="claude pi")
skip_install=" ${SKIP_INSTALL:-} "

# shared helpers: DRY_RUN, run_safe, trash_existing, link_if_exists
source "$conf/util/lib.sh" "$@"

#############################################################################
# FUNCTIONS
#############################################################################
# Override link_if_exists to use $conf-relative display paths.
link_if_exists(){
  if [[ -e "$1" ]];then
    trash_existing "$2"
    run_safe ln -sf "$1" "$2"
    echo "[LINK] ${1/#$conf/\$conf} -> ${2/#$HOME/$tilde}"
  else
    echo "[MISSING] source not found: ${1/#$conf/\$conf}" >&2
  fi
}

# Prune top-level (depth 1) symlinks under $1 that point into $conf but no
# longer resolve. Scope is intentionally narrow: this only cleans up the
# blanket links created by link_config. Deeper installer-managed symlinks
# (e.g. ~/.claude/CLAUDE.md) are reset by their own install.sh on each run.
prune_dangling_links(){
  local search_dir="$1"
  while IFS= read -r -d '' link; do
    local target
    target="$(readlink "$link")"
    [[ "$target" == "$conf"/* ]] || continue
    [[ -e "$link" ]] && continue
    dangling_filepath_list+=("$link -> $target")
    if $DRY_RUN; then
      echo "[DANGLING] ${link/#$HOME/$tilde} -> ${target/#$conf/\$conf}"
    else
      run_safe rm "$link"
      echo "[PRUNED]   ${link/#$HOME/$tilde} -> ${target/#$conf/\$conf}"
    fi
  done < <(find "$search_dir" -maxdepth 1 -type l -print0 2>/dev/null)
}

# list the depth 1 entries of a dir (including dotfiles)
list_entries(){
  local src_path
  for src_path in "$1"/* "$1"/.[!.]*; do
    [[ -e "$src_path" ]] || continue # skip if not exists
    echo "$src_path"
  done
}

# common/ and $os/ get linked into the same place, so the same name in both
# would silently clobber. Fail loudly instead.
# $ check_collisions config
check_collisions(){
  local sub="$1" src_path name failed=false
  while IFS= read -r src_path; do
    name="$(basename "$src_path")"
    if [[ -e "$conf/common/$sub/$name" ]]; then
      echo "[ERROR] $sub/$name exists in both common/ and $os/" >&2
      failed=true
    fi
  done < <(list_entries "$conf/$os/$sub")
  if $failed; then exit 1; fi
}

# link all the config files in a $conf subdirectory
# $ link_config $conf/common/config ~/.config
# $ link_config $conf/mac/home ~/
link_config(){
  local src_dir="$1"
  local dest_dir="$2"
  [[ -d "$src_dir" ]] || return 0
  echo
  echo "[SOURCE_DIR] ${src_dir/#$conf/\$conf}"
  while IFS= read -r src_path; do
    link_if_exists "$src_path" "$dest_dir/$(basename "$src_path")"
  done < <(list_entries "$src_dir")
}

#############################################################################
# PROGRAM
#############################################################################

# guard that dropbox exists
if [[ ! -d "$drop" ]];then
  echo "[ERROR] Dropbox must be setup first"
  exit 1
fi

check_collisions config
check_collisions home

echo "[BLOINGO] lets begin! (os: $os, conf: ${conf/#$HOME/$tilde})"

# flush out $work to have all expected links and dirs
run_safe mkdir -p "$code"
run_safe mkdir -p "$trash"
run_safe mkdir -p ~/.local/bin
run_safe mkdir -p ~/.config

link_config "$conf/common/config" "$HOME/.config"
link_config "$conf/$os/config"    "$HOME/.config"
link_config "$conf/common/home"   "$HOME"
link_config "$conf/$os/home"      "$HOME"

prune_dangling_links "$HOME/.config"
prune_dangling_links "$HOME"

if [[ "$os" == "linux" ]]; then
  # Seed the machine-local display profile if absent (default: 4k on).
  # active.conf is gitignored and swapped by `system-4k`, but monitors.conf
  # sources it, so it must exist before Hyprland starts on a fresh machine.
  monitor_active="$conf/linux/config/hypr/monitor/active.conf"
  if [[ ! -e "$monitor_active" ]]; then
    run_safe cp "$conf/linux/config/hypr/monitor/on.conf" "$monitor_active"
    echo "[SEED] linux/config/hypr/monitor/active.conf <- on.conf"
  fi
fi

# run install scripts for other configs
for install_script in "$conf/other"/*/install.sh; do
  [[ -x "$install_script" ]] || continue
  name="$(basename "$(dirname "$install_script")")"
  if [[ "$skip_install" == *" $name "* ]]; then
    echo
    echo "[SKIP] ${install_script/#$conf/\$conf}"
    continue
  fi
  echo
  echo "[INSTALL] ${install_script/#$conf/\$conf}"
  bash "$install_script" "$@"
done

if $DRY_RUN;then
  echo
  echo "[GLORB]"
  echo "   GLORB will do NO work without magic words."
  echo "   Now wait $(whoami) run | $ link.sh --plz | , ok?"
else
  echo
  echo "[GLORB]"
  echo "    $RANDOM is a lucky number, don't $(whoami) think?"
  echo "    GLORB work is complete."
fi

# at the end of the script
if (( ${#trashed_filepath_list[@]} > 0 )); then
  echo
  for f in "${trashed_filepath_list[@]}"; do
    echo "WARNING: TRASHED OLD $f"
  done
fi

if (( ${#dangling_filepath_list[@]} > 0 )); then
  echo
  for f in "${dangling_filepath_list[@]}"; do
    echo "WARNING: DANGLING SYMLINK $f"
  done
fi
