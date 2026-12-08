---
name: notes
description: >
  Note files (roadmaps, specs, reviews, bugs) in note/ and the `note` CLI. Load
  before creating, editing, or archiving anything in note/ or archive/.
---

# Notes

Notes are working markdown files kept in the repo. Paths are relative to `vroot`.

- `note/<topic>/<name>.md` -- a note, grouped by the feature or subject it is
  about. Every note gets a topic dir, so follow-ups (reviews, bugs, later
  specs) land next to it. Notes are two levels deep at most: never nest a dir
  inside a topic. Non-markdown artifacts (scripts, logs, JSON) sit flat in the
  topic dir beside the notes, never in a subdir.
- `note/<name>.md` -- a loose note. Only the user makes these, by hand. Edit
  them as asked, but don't move or rename them.
- `archive/<date>-<name>` -- archived notes and topic dirs, flat.

These rules are required, because they keep notes grouped and archives
traceable: every new note goes through `note new <topic> <name>`, its file name
starts with its topic, follow-ups go in the existing topic dir, and every
archive passes `-m`. The rest of this skill is a default. If the user asks for
something different, do what they ask.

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
fits, skip it when it doesn't. The file name repeats its topic so it stays
unique once archived: `note/undo-flag/undo-flag-spec.md`, not `note/undo-flag/spec.md`.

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

Before creating a note, check `note/` for a topic it belongs to. A review of
`undo-flag-spec` goes in `note/undo-flag/`, not a new topic. Pick a new topic
only for a new feature or subject.

## `note` CLI

- `note new <topic> <name>` -- create `note/<topic>/<name>.md` with the layout
  above, creating the topic dir if needed. The topic is required.
  It warns when the name doesn't start with the topic; fix the name if it does.
- `note archive -m "<blurb>" <path>...` -- move file(s) or topic dir(s) into `archive/`.
  - Sources must be inside `note/`. A topic dir with a subdir is refused.
  - The archived name gets a date prefix: `<date>-<name>`.
  - An "Archived" callout is added at the top of each markdown file.
  - Archiving the last file in a topic dir removes the empty dir.

## Archiving

Archive a whole topic dir when its work is over; archive single files when
only part of a topic is done. Archived notes can be finished or not. Always pass `-m` with a one-line blurb
that says what the note was and where it ended up, so a later reader knows its
state without reading the body. For example:

- `-m "Done: text input redesign shipped in P1-P4."`
- `-m "Partial: P1-P2 done, P3 scroll inertia never started."`
- `-m "Dropped: replaced by font-fallback-spec."`
