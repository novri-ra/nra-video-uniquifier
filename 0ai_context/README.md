---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: MIGRATE-LEGACY
mode_last_update: UPDATE
generated_at: 2026-12-20T08:26:59Z
evidence_map_version: 639e26e176c7206da1894a1b162bcd556789b7914159d8ae1cf23785bba599a4
parent_report: 179-deep-audit-and-report-registry-cleanup.md
---

# 0ai_context Documentation Suite

## Rationale
The `0ai_context` prefix uses `0` to pin context files to the top of file explorers alphabetically, ensuring immediate visibility and priority over other directories (`_ai_context` sorts inconsistently).

## Workflow
1. Paste `SEED.md` into a new AI chat session first.
2. Follow `OPENCODE-TEMPLATE.md` for the per-session pipeline.
3. Record work in `reports/NN-slug.md` (zero-padded, no dates).
4. Update `STATE.md` AUTO blocks and append to the Cleanup Log before finishing.
5. Every report ends with an "MCP Evidence" appendix.

## File Map
- `SEED.md` — project identity, architecture, dependencies, evidence index.
- `STATE.md` — live git/MCP/health status, TODO, cleanup log, manual notes.
- `HANDOFF.md` — human-facing handoff summary.
- `findings.json` — authoritative finding ledger (status + resolved_by).
- `index.json` — report number → path registry (all 228 report files, unique registry numbers; legacy collisions use decimal aliases) and `next_report_number` (`180`).
- `OPENCODE-TEMPLATE.md` — session pipeline and learned patterns.
- `SKILLS.md` — mandatory skills and MCP usage matrix.
- `reports/` — active window only at root (Reports 174–179 plus `INDEX.md` / `README.md`); archived phases under `archive/`; every report file is registered in `index.json`. See `reports/README.md` for the retention policy.
- `CHANGELOG.md` — release notes mirror for the context suite.
