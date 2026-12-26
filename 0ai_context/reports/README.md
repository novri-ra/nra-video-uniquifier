---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: BOOTSTRAP
mode_last_update: BOOTSTRAP
generated_at: 2026-12-25T12:52:36Z
evidence_map_version: f1f8a7b19144cb2712f62335838fe12ffed3239ad467256c1818cbde0891842b
parent_report: reports/01-bootstrap.md
---

# Reports — Rules & Index

## Naming
- Format: `NN-slug.md` where `NN` is a zero-padded integer (e.g. `01-bootstrap.md`), `slug` is lowercase-kebab.
- No dates in filenames. Dates live in the report body (`generated_at`).
- Reserve the next free `NN` immediately after acquiring `0ai_context/.lock` (create a 0-byte file); fill it during the session.
- Never rename or reuse an existing `NN`.

## Content requirement
- Every report ends with an `## MCP Evidence` appendix (tools, queries, counts, `E-NN` IDs, `evidence_map_version`).
- Required sections: `## Skills Loaded`, `## MCP Evidence`, `## Mode & Plan`, `## Phase Results`, `## Merge Diff`, `## Self-Check`, `## MCP Evidence Appendix`.
- Overflow (> 800 lines): split into `NN-slug.md` + `NN-slug-part2.md`; both cite the other via `parent_report`.

## Archive
- Close reports by moving finished/obsolete files into version subfolders (e.g. `reports/archive/v1.1.1/`) and update `reports/INDEX.md`.
- Keep the active report list and `INDEX.md` in sync.

## Index
- See `INDEX.md` for the active report register.
- Active: `01-bootstrap.md` (BOOTSTRAP, schema 3.1).
