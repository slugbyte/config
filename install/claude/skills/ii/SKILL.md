---
name: ii
description: >
  The `ii` (install it) CLI: release and install the CLIs and apps listed in a
  repo's ii.zon. Load before running `ii`, making a release, writing a
  changelog entry, or editing ii.zon, ii.re.zon, or a build's `ii-*` options.
---

# ii

`ii` releases and installs the targets listed in `ii.zon` (Zig, Rust, or any
command). It finds `ii.zon` in the current dir or the closest parent, stopping
at the git repo root.

`ii --help` is the source of truth and is written for agents. Read it before
anything beyond the commands below: it has the full `ii.zon` format, the
`.install` templates, and the build setup for zig, rust, and cmd targets.
This skill only covers how to use `ii` safely.

Everything below is a default, not a rule. If the user asks for something
different, do what they ask.

## Files

- `ii.zon` -- the targets: name, lang, release args, test args. Edited by hand.
- `ii.re.zon` -- the last release of each target. Written by `ii`; don't edit.
- `CHANGELOG.md` -- next to `ii.zon`, newest first. `ii` inserts entries; the
  rest can be edited by hand.

## Looking (safe, changes nothing)

- `ii` -- list targets, their last release, and what is installed.
- `ii <target>..` -- the same for the named targets. Builds nothing.
- `ii <target> --history` -- installed versions, newest first.
- `ii --list` -- everything `ii` has installed, from any dir.

`ii` never prompts and never reads stdin. It exits 0 on success, and 1 with
the reason on stderr on any error.

## Releasing

A release commits, tags, and replaces the installed binary. Only release when
the user asks for it; "build it" or "try it" is not a release. For a dev
build, run the build tool directly (`zig build`, `cargo build`).

```
ii <target>.. --release --desc "text" --changelog "text" [--major | --minor | --patch]
```

- The working tree must be clean. Commit the work first; don't stash or
  discard to get there.
- `--desc` is one short line, like a commit subject: what changed.
- `--changelog` is only `- ` bullets, one per change, one per line. Continue a
  long bullet on a line indented by two spaces. No headings, paragraphs, or
  blank lines. Include anything a user has to do differently.
- Pick the bump from the changes: `--patch` for fixes (the default), `--minor`
  for new features, `--major` for breaking changes. If it isn't clear, ask.
- The first release of a target is always 0.1.0.
- With several targets, each gets the same desc, changelog, and bump. Release
  them one at a time when their changes differ.
- `ii` runs the target's tests first. Don't pass `--no-check` unless asked.
- `ii` never pushes. Publishing is `git push --follow-tags`, and only when the
  user asks.

The release commit is `<target> <version>: <desc>` and the tag is
`<target>-v<version>`. `ii` writes both; don't create them by hand, and don't
amend or move them afterwards.

If a release fails, `ii` removes its own commit and tag. Read the error, fix
the cause, and run it again. A failed target stops the run: targets already
released stay released.

## Installing and undoing

- `ii <target>.. --install` -- install the recorded release, built from its
  tag. What is checked out doesn't matter.
- `ii <target>.. --undo` -- put back the previously installed version (the
  store keeps the last 5).

`ii` won't replace a file it did not install. `--trash`, `--backup`, and
`--force` override that: ask before using any of them.

## Adding a target

Read the "ii.zon" and "Setting up a ... build" sections of `ii --help` first.
For a zig target, `build.zig` must declare all six `ii-*` options, have an
`install-<name>` step that installs only that exe, and must not read git, the
clock, or env vars for the version stamp.
