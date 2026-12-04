---
name: notes
description: >
  Note files (roadmaps, specs, reviews, bugs) in note/ and the `note` CLI. Load
  before creating, editing, or archiving anything in note/ or archive/.
---

# Notes

Notes are working markdown files kept in the repo. Paths are relative to `vroot`.

- `note/<name>.md` -- a single note.
- `note/<topic>/` -- a group of related notes, e.g. a spec and its reviews.
- `archive/note/` and `archive/bug/` -- archived notes.

Everything below is a default, not a rule. If the user asks for something
different, do what they ask.

## Common kinds

The last word of a note's name says what kind it is: `<topic>-<kind>.md`, e.g.
`core-roadmap.md`, `undo-flag-spec.md`, `crash-on-save-bug.md`. Use a kind when it
fits, skip it when it doesn't.

- `roadmap` -- a list of lists with checkboxes: features or projects to get to
  eventually. Work often happens outside the roadmap; don't force specs onto it.
- `spec` -- what to build and how: goals, design, and implementation details.
  Split large work into phases (`P1`, `P2`, steps `P1.1`) when it helps.
- `review` -- a review of code or of a spec, following the Agent Reviews format.
- `bug` -- an issue found: symptom, root cause, fix, and how it was confirmed.

Roadmap and spec are the common ones. A spec may relate to a roadmap item or not.

When a spec gets a review, putting both in `note/<topic>/` keeps them together
and archives them as one folder. Moving files into a topic folder by hand is fine.

## `note` CLI

- `note new <name>` -- create `note/<name>.md` with a title and `> created:` date.
- `note new <topic> <name>` -- create `note/<topic>/<name>.md`.
- `note archive -m "<blurb>" <path>...` -- move file(s) or folder(s) into the archive.
  - Names ending in `-bug` go to `archive/bug/`, everything else to `archive/note/`.
  - The archived name gets a date prefix: `<date>-<name>`.
  - An "Archived" callout is added at the top of each markdown file.

## Archiving

Archived notes can be finished or not. Always pass `-m` with a one-line blurb
that says what the note was and where it ended up, so a later reader knows its
state without reading the body. For example:

- `-m "Done: text input redesign shipped in P1-P4."`
- `-m "Partial: P1-P2 done, P3 scroll inertia never started."`
- `-m "Dropped: replaced by font-fallback-spec."`
