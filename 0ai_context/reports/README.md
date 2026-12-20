---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: MIGRATE-LEGACY
mode_last_update: UPDATE
generated_at: 2026-12-20T12:16:04Z
evidence_map_version: 639e26e176c7206da1894a1b162bcd556789b7914159d8ae1cf23785bba599a4
parent_report: 182-rebuild-release-apk-post-report-181.md
---

# Reports Directory

## Naming Convention
- Format: `NN-slug.md` (zero-padded integer, no dates, e.g., `163-fix-ffmpeg-complex-graphs.md`).
- Next free integer is tracked in `index.json` (`next_report_number`, currently `183`) and `INDEX.md`.
- Each report must end with an "MCP Evidence" appendix.
- Reports over 800 lines split into `NN-slug.md` + `NN-slug-part2.md`, cross-referencing each other.

## Retention Policy
- `0ai_context/reports/` root keeps only the current active window plus `INDEX.md` and `README.md`.
- Active window (as of Report 182): Reports 174–182; all 231 report files are registered in `index.json`. When a phase closes, move its reports into a version/phase subfolder under `archive/` with `git mv` (no content edits to moved files).
- Legacy duplicates are disambiguated only in `index.json` (decimal aliases such as `86.1`); report filenames are never renamed to resolve numbering collisions.
- Every `reports/**/*.md` file (excluding `INDEX.md` and `README.md`) must be registered in `0ai_context/index.json` with a unique `number` and an existing relative `path`; the registry and disk listings must match with zero unregistered or missing files.
- Update `reports/INDEX.md` whenever reports are added, moved, or archived: keep archive phase rows, active relative links, intentional gaps, and `next_report_number` in sync.
