---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: MIGRATE-LEGACY
mode_last_update: UPDATE
generated_at: 2026-12-20T07:50:19Z
evidence_map_version: 639e26e176c7206da1894a1b162bcd556789b7914159d8ae1cf23785bba599a4
parent_report: 178-chore-context-mapping-sync.md
---

# OpenCode Template & Workflow

## Pipeline Skeleton
SKILL -> MCP -> TASK -> CONTEXT -> OUTPUT -> PHASE -1 -> -0.5 -> 0..8 -> SELF-CHECK -> MANUAL TEST -> REPORT FORMAT -> CHAT OUTPUT -> CONSTRAINTS -> SUCCESS CRITERIA.

## Common Patterns Learned (6 points)
1. **Evidence-first**: Always verify via MCP codebase memory or grep before asserting facts.
2. **Diagnose before fixing**: Follow systematic debugging (investigate root cause before proposing fixes).
3. **NN-slug.md naming**: Use zero-padded integers without dates (e.g., `164-update-evidence-refresh.md`).
4. **Budgets**: Functions <=40 lines, files <=400 lines where practical (`modifiers_card.dart` and `filter_builders.dart` already exceed 400 — split only when touched).
5. **Trust 0ai_context/**: Rely on context files and MCP indices rather than raw model memory.
6. **MCP-first evidence**: Use MCP tools for mapping, dead code analysis and dependency graphs; mark unverified otherwise.

## Per-Session Checklist
1. Read `SEED.md`, then `STATE.md` (TODO + Manual Notes).
2. Re-index if HEAD moved; compare `index_status.indexed_at` with HEAD commit time.
3. Work from `reports/NN-slug.md`; end with the MCP Evidence appendix.
4. Update `STATE` AUTO blocks + append to Cleanup Log; never touch HUMAN/PRESERVE blocks.
