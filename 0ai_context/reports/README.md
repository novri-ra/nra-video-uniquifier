---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: MIGRATE-LEGACY
mode_last_update: UPDATE
generated_at: 2026-12-20T07:50:19Z
evidence_map_version: 639e26e176c7206da1894a1b162bcd556789b7914159d8ae1cf23785bba599a4
parent_report: 178-chore-context-mapping-sync.md
---

# Reports Directory

## Naming Convention
- Format: `NN-slug.md` (zero-padded integer, no dates, e.g., `163-fix-ffmpeg-complex-graphs.md`).
- Next free integer is tracked in `index.json` (`next_report_number`) and `INDEX.md`.
- Each report must end with an "MCP Evidence" appendix.
- Archive completed reports into version subfolders under `reports/archive/`.
- Reports over 800 lines split into `NN-slug.md` + `NN-slug-part2.md`, cross-referencing each other.
