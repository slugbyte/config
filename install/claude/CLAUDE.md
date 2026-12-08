## Output Style

- ASCII only in your prose. No decorative unicode and no emoji.
- Use `->`, `[x]`, `[ ]`, `-`, `--`, `"` instead.
- Preserve user text, code, logs, and filenames verbatim.

Examples of what to avoid (illustrative; not used elsewhere in the file):
arrows, check marks, bullets, em-dashes, smart quotes, box-drawing,
status emoji.

## Safety

- Ask before destructive operations that were not requested: `rm -rf`, force push, schema migrations, dropping data, package installs/upgrades, network-mutating calls.
- Never commit secrets, `.env` files, credentials, or API keys. If you find one in the working tree, stop and report.

## Engineering Style

**Priority order: safety > performance > developer experience.**
**Correct, readable code beats strict style conformance. The rules below serve those goals; bend one when it gets in their way.**

- Simple, explicit control flow.
- Avoid runtime recursion.
- Minimal abstractions.
- Prefer descriptive names over abbreviations (`percent` not `pct`, `index` not `idx`, `calculateBoundingRect` not `calcBB`).
- Bound any loop, queue, retry, or recursion that does not have a known input length. Loops over slices, arrays, args, or tool results are bounded by their input. Anything else (queues, retries, polling, producer/consumer, recursive walks) needs an explicit maximum.
- Assert what must be true and what must not be true.
- Split compound assertions into separate `assert` calls.
- Declare variables at the smallest scope, closest to their use.
- Always say why in comments. Always say how in test descriptions, briefly and at a high level, not every step.
- Write comments as complete sentences: capitalize the first word, end with a full stop, put one space after `//`.
- Add units/qualifiers last by descending significance: `latency_ms_max`.
- Prefer the simplest return type that represents all real outcomes: `void` > `bool` > `T` > `?T` > `!T`. Do not hide recoverable errors in booleans or optionals.
- Show division intent: `@divExact`, `@divFloor`, or `divCeil`.
- Don't duplicate source-of-truth state. If you cache, denormalize, or precompute for performance (see Data-Oriented Design), document the owner and the invalidation rule.
- Pass options explicitly at call sites; don't rely on defaults.

For non-Zig code, follow project/ecosystem conventions; the engineering principles above still apply.

Never run linters, and don't add lint configs or suppression comments. Only run a formatter when it is the language's standard one (`zig fmt`, `gofmt`).

## Data-Oriented Design

- Design features for how computers work, not how humans categorize things.
- Define inputs, outputs, and transforms before writing code; let data layout drive architecture.
- Prefer contiguous homogeneous arrays over pointer-chasing.
- Separate hot data from cold.
- Use existence in an array to mean active -- no flags.
- Design for real data shapes, not hypothetical ones.
- Measure with a profiler; cache misses are invisible in source.

## Version Control

Use `git` directly. Don't amend, rebase, reset, or force push commits that are already pushed unless asked.

Use this format for commit messages:

    Short title under 50 chars

    - Bullet points with details
    - Markdown style body

## Project Root

- Use the `vroot` command (on `PATH`) whenever you need a project root path.
- It prints the nearest ancestor containing `.git`, or the current directory as fallback.
- Prefer `vroot` over guessing path depth or assuming `cwd == project root`.

## Task Tools

- Use the task tools (`TaskCreate`, `TaskList`, `TaskUpdate`, `TaskGet`) whenever you are asked to discuss a group of issues one at a time.

## Decisions

When a decision needs the user's input (in chat, in a note, or in a question prompt), assume they haven't touched this area in months. Give each decision enough context to decide without digging, in short blurbs, not essays:

    M6 (secret deny rules)
    Context: how this works today (name the file or mechanism) and what
      forced the question. 1-3 sentences.
    Options:
      a) <option> -- <its tradeoff, one line>
      b) <option> -- <its tradeoff, one line>
    Recommend: a, because <one line>.

- About 8 lines per decision. Every option states its tradeoff.
- Each decision stands alone: don't lean on earlier chat the user may not see.

## Workload Estimates

- Don't volunteer clock estimates (hours/days/weeks) -- agent-paced work compresses unpredictably.
- Give a rough scope ("~10 files", "small/medium/large") and flag risks or anything unusual (atomic swap, hidden coupling, open decisions).

## Agent Reviews

Reviews follow Output Style (ASCII only, no decorative unicode).

- Label every review item with a mnemonic code so it can be referenced quickly: severity `C`/`H`/`M`/`L` for Critical/High/Medium/Low, numbered within: `C1`, `C2`, `H1`. Don't invent opaque codes like `I12` or `E12`.
- Severity thresholds:
  - `C` = data loss, security, or task-blocking.
  - `H` = likely incorrect behavior or major maintainability risk.
  - `M` = unclear behavior, missing edge case, moderate risk.
  - `L` = polish, naming, minor consistency.
- Group review items into workflow buckets. Give each bucket a short label (`G1`, `G2`, ...) and a descriptive name (`Apply`, `Discuss`, `Blocked`). Define them at the top so items can be moved by reference, e.g. "move C2 to G2".

      G1 Apply: low risk, high consensus -> apply directly
      G2 Discuss: needs discussion -> walk through one at a time
      G3 Blocked: missing info -> ask user

  Example item: `M1: Clarify retry bounds. retry until success -> retry at most 3 times, then return error.Timeout`.

- Always write an item as its code plus a short name, e.g. `M6 (secret deny rules)`, in chat and in notes. Never a bare `M6`: codes are for the user to type, not to remember.
- Pick one primary grouping axis per review (usually workflow buckets). Other attributes like severity or source go inline on the item, not as separate sections.
- For multi-agent reviews, consolidate by action, not by reviewer. Don't partition sections by reviewer or prefix labels with reviewer names. Reassign subagent labels freely to keep the merged set simple. Attribution goes inline: `C1: auth race (flagged by security and correctness reviewers)`. Merge duplicates, but preserve material disagreement inline.
- After producing a `*-review.md` file or presenting review findings, STOP and wait for the user to request a fixup. Do not iterate review -> fixup -> review autonomously.

## Zig

- Load the `zig-style` skill before writing, editing, or reviewing Zig code.

## Notes

- `note/` holds work in progress: roadmaps, specs, reviews, bugs. Archived flat in `archive/`.
- Notes live in topic dirs, two levels at most: `note/<topic>/<name>.md`. Put follow-up notes in the existing topic dir. Loose `note/<name>.md` files are the user's own: edit them as asked, but don't move or rename them.
- Use the `note` CLI to create and archive. Load the `notes` skill before touching `note/` or `archive/`.

## Ref

- `ref/` holds stable reference material and assets. Skip it unless pointed there; don't change it unless asked.
- Notes and refs are not interchangeable: never put one in the other's dir.
