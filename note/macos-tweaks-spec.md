# Macos Tweaks Spec
> created: 2026-12-04

Manage the macOS apps and `defaults` tweaks I want from this repo, so a fresh
Mac gets them from `./link.sh --plz` and the choices are written down.

## Goals

- Pick a small, explicit set of apps and tweaks. Nothing is applied unless it
  is listed in this repo.
- Fit the existing `install/<name>/install.sh` pattern: dry run by default,
  `--plz` to apply, skippable with `SKIP_INSTALL`, skips itself on Linux.
- Safe to run again and again. A second run with nothing to change does
  nothing visible, and Finder/Dock/SystemUIServer only restart when a value changed.

## Non-goals

- No window manager, key remapper, or clipboard manager for now (Rectangle,
  AeroSpace, AltTab, Karabiner, Maccy, and MonitorControl were considered and skipped).
- No Ice: 0.11.12 crashed on launch on macOS 26.7.3 (SIGTRAP in a Combine
  sink), so it was uninstalled and removed from the Brewfile on 2026-12-04.
- No `rcd` (media-key daemon) changes. noTunes covers the Music problem.
- No reverting: the installers don't undo tweaks you remove. See Rollback.

## Selection

Apps (Homebrew casks):

| cask              | app     | why                                   |
|-------------------|---------|---------------------------------------|
| `notunes`         | noTunes | Stop Music from launching (already installed by hand). |
| `stats`           | Stats   | System stats in the menu bar.         |

Defaults:

| domain                         | key                       | type  | value |
|--------------------------------|---------------------------|-------|-------|
| `NSGlobalDomain`               | `AppleShowAllExtensions`  | bool  | true  |
| `com.apple.finder`             | `ShowPathbar`             | bool  | true  |
| `com.apple.finder`             | `ShowStatusBar`           | bool  | true  |
| `com.apple.desktopservices`    | `DSDontWriteNetworkStores`| bool  | true  |
| `com.apple.desktopservices`    | `DSDontWriteUSBStores`    | bool  | true  |
| `com.apple.screencapture`      | `location`                | string| `~/Dropbox/data/image/screenshot` |

Login items:

- noTunes opens at login (it does nothing unless it is running).

## Design

### P1 `install/brew/`

- P1.1 `install/brew/Brewfile` lists the casks above, with one comment
  per line saying why.
- P1.2 `install/brew/install.sh`:
  - Source `lib.sh`, skip if not Darwin (same as `install/rex`).
  - Skip with a warning if `brew` is not on PATH (don't install Homebrew itself).
  - `brew bundle check --file=...` first. If satisfied, print `[OK]` and exit.
  - Otherwise `run_safe brew bundle install --file=... --no-upgrade`.
    `--no-upgrade` because this is setup, not an updater. Stats
    updates itself.
  - Not listed in the Brewfile != uninstalled. No `brew bundle cleanup`, since that
    would remove anything installed by hand.

### P2 `install/macos/`

- P2.1 `install/macos/install.sh`, same header and Darwin guard.
- P2.2 One helper, `set_default <domain> <key> <type> <value>`:
  - Read the current value with `defaults read`. Normalize bools (`1`/`0`).
  - If it already matches, print nothing (or `[OK]` in dry run).
  - If not, `run_safe defaults write ...`, print `[DEFAULT] domain key -> value`,
    and add the process to restart (`Finder`, `Dock`, `SystemUIServer`) to a
    list, without duplicates.
- P2.3 The tweaks are a plain list of `set_default` calls at the top of the
  script, one per row of the Defaults table, each with a comment saying why.
  This list is the source of truth. This spec only records why each was picked.
- P2.4 Screenshot dir:
  - `~/Dropbox/data/image/screenshot` already exists on this machine.
  - Still `run_safe mkdir -p` it before setting `location` (no-op when present).
  - If `~/Dropbox` is missing (fresh machine before Dropbox syncs), print
    `[SKIP]` and leave the setting alone instead of pointing macOS at a
    folder that will be shadowed later.
- P2.5 noTunes login item:
  - Check with `osascript` (`System Events` login item names). Add it only
    if `/Applications/noTunes.app` exists and it is not already listed.
  - The first run may trigger a macOS Automation permission prompt for the
    terminal -> System Events. That's expected; it only happens once.
- P2.6 At the end, `run_safe killall` each process in the restart list.
  Nothing is killed if nothing changed.

### P3 Docs

- P3.1 README: add one line under layout/installers saying `install/brew`
  and `install/macos` are mac-only and can be skipped with
  `SKIP_INSTALL="brew macos"`.

## Ordering

`link.sh` runs installers in glob order: `brew`, `claude`, `macos`, `rex`.
`brew` runs before `macos`, so noTunes is installed before the login item
step looks for it. No change to `link.sh` needed.

## Rollback

Tweaks removed from the list are not reverted. To undo one by hand:

```
defaults delete <domain> <key>
killall Finder Dock SystemUIServer
```

To remove the login item: System Settings -> General -> Login Items.

## Risks / open points

- `run_safe` hides command output when not in dry run. A failing
  `brew bundle` would only show up as the script exiting under
  `set -e`. Is that OK, or should the brew step print its output?
- Screenshot `location` inside Dropbox means every screenshot syncs.
  Intended, but worth knowing.
- `osascript` login item APIs are older but still work on current macOS.
  If they break, fall back to a manual step in the README.

## Checklist

- [x] P1 Brewfile + brew installer
- [x] P2 macos defaults installer
- [x] P3 README line
- [x] Dry run `./link.sh` and read the output
- [x] `./link.sh --plz`, then run it again and confirm the second run is quiet
