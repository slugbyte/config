---
name: zig-style
description: >
  Zig naming, style, and stdlib reference conventions. Load before writing,
  editing, or reviewing any .zig or build.zig file.
---

# Zig Style

## Naming

| kind                                          | casing                                  |
|-----------------------------------------------|-----------------------------------------|
| types, enum members, tagged-union variants    | PascalCase                              |
| functions                                     | camelCase                               |
| variables                                     | snake_case                              |
| constants                                     | SCREAMING_SNAKE_CASE                    |
| type files (one type per file, name matches)  | PascalCase, e.g. `Color.zig`            |
| namespace files (many exports, no owner)      | snake_case, e.g. `string_util.zig`      |

## Other rules

- Order in structs: fields, then types, then methods.
- Define explicit error sets, use `try` to propagate, reserve panics for unrecoverable states.
- Use `std.debug.assert` liberally to document and enforce invariants.
- Document public APIs with `///`. Comment focus is "why" -- see Engineering Style in `CLAUDE.md`.
- Inline tests: `test "TEST: <description>" { ... }`. Alias `const t = std.testing;` and use `t.expect`, `t.expectEqual`, etc.
- Allocators: always passed as params. Name params `gpa` or `arena` when lifetime is clear, `allocator` when the caller decides.
- Use `zig fmt` for formatting.

## Reference

Zig stdlib browsable at `~/.local/share/mise/installs/zig/latest/lib/std` (read-only). Read it for reference; do not edit it.

Target Zig 0.17.1. Std APIs change between releases, so confirm an API in the std source before using it from memory.
