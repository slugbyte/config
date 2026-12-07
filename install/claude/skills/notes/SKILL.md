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

## Layout

Every note, of any kind or size, uses this layout. Notes are read by both
humans and agents: the top is written for a human who has forgotten the area,
and the bottom holds the dense detail agents need. `note new` creates it.

```
# <title>
> created: <date>  status: draft | active | blocked | done

## Overview
## Open Decisions
## Decided
## Agent Details
```

- `Overview` -- opens with a checklist of the work, then at most 6 plain
  sentences: what this is, why it exists, where it stands, what's next. No
  file paths or jargon a returning reader would have to look up.
  - The checklist always comes first: one `- [x]` or `- [ ]` line per chunk
    of work, in plan order, done and open together. Keep it high level, about
    one line per phase, step group, bug fix stage, or review bucket, not every
    step. Name a phase by its ID plus a short name, e.g. `- [x] P1 parse config`.
- `Open Decisions` -- questions waiting on the user, each in the decision
  format from `CLAUDE.md`. Delete the section when it's empty.
- `Decided` -- one line per settled question: `- <decision> -- <why> (<date>)`.
  Move a decision here when it's made, so its reason outlives the chat.
- `Agent Details` -- phases, steps, file paths, edge cases. Written for agents,
  so dense is fine, but humans may still read a step here.

Keep the top honest: whenever the body changes state (a phase lands, a plan
changes, a decision is made), update the checklist, `Overview`, `status`, and
`Decided` in the same edit. A stale overview is worse than none.

## Common kinds

The last word of a note's name says what kind it is: `<topic>-<kind>.md`, e.g.
`core-roadmap.md`, `undo-flag-spec.md`, `crash-on-save-bug.md`. Use a kind when it
fits, skip it when it doesn't.

- `roadmap` -- a list of lists with checkboxes: features or projects to get to
  eventually. Work often happens outside the roadmap; don't force specs onto it.
- `spec` -- what to build and how: goals, design, and implementation details.
  Split large work into phases (`P1`, `P2`, steps `P1.1`) in `Agent Details`
  when it helps.
- `review` -- a review of code or of a spec, following the Agent Reviews
  format. The items go in `Agent Details`; `Overview` sums up what was
  reviewed and the main findings.
- `bug` -- an issue found. `Overview` says the symptom and current state in
  plain words; `Agent Details` holds root cause, fix, and how it was confirmed.

Roadmap and spec are the common ones. A spec may relate to a roadmap item or not.

When a spec gets a review, putting both in `note/<topic>/` keeps them together
and archives them as one folder. Moving files into a topic folder by hand is fine.

## `note` CLI

- `note new <name>` -- create `note/<name>.md` with the layout above.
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
