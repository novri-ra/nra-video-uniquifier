---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: BOOTSTRAP
mode_last_update: BOOTSTRAP
generated_at: 2026-12-25T12:52:36Z
evidence_map_version: f1f8a7b19144cb2712f62335838fe12ffed3239ad467256c1818cbde0891842b
parent_report: reports/01-bootstrap.md
---

# OPENCODE-TEMPLATE — Session Skeleton (v3.1)

## SKILL
- Tier gate first: T1 -> all modes; T2 -> GREENFIELD/BOOTSTRAP only; T3 -> stop.
- Load mandatory skills: `senior-architect`, `clean-code`, `systematic-debugging`, `senior-qa`.
- Add stack skills listed in `SKILLS.md` (Flutter/Dart focus).

## MCP
- Enumerate tools (`tools/list` / namespace search), record exact names.
- Index: `index_repository` -> capture nodes/edges/indexed_at.
- Smoke: symbol/file lookup, outline, schema. Any server-wide failure -> STOP.
- Evidence map: sort successful `{tool,args}` by `(tool, canonical_json(args))`, hash sha256, assign `E-NN` after sort.

## TASK
- State the concrete task and the report slot `reports/NN-slug.md` (zero-padded, no dates).

## CONTEXT
- Read `SEED.md`, `STATE.md`, latest reports, `OPENCODE-TEMPLATE.md`, `SKILLS.md`.
- Respect section markers: AUTO replaced, HUMAN untouched, HYBRID per-line, PRESERVE untouched, APPEND at end.

## OUTPUT
- Core artifacts: `SEED.md` (<=600 lines), `STATE.md`, `OPENCODE-TEMPLATE.md`, `SKILLS.md`, `README.md`, `reports/README.md`, report `reports/NN-slug.md`, optional `reports/NN+1-remap-plan.md`.
- Every written file starts with v3.1 frontmatter.

## PHASE -1 (Preconditions & Mode)
- Detect source files, `0ai_context`, legacy AI context, git, lock.
- Mode: GREENFIELD / BOOTSTRAP / UPDATE / MIGRATE-V2 / MIGRATE-LEGACY.
- Run smoke tests; capture git baseline; acquire `0ai_context/.lock`; reserve 0-byte report slot.

## PHASE -0.5 (Pre-flight Catalog, read-only)
- Classify existing artifacts (v3-native, v3-no-markers, v2/v1 legacy, no-frontmatter, corrupt).
- Block if any core file > 10,000 lines.

## PHASE 0 (MCP Baseline)
- Enumerate tools; index; smoke; build evidence map + version; re-link stale `E-NN` on UPDATE.

## PHASE 1 (Deep Scan)
- Manifests -> commands; directory tree; entry points by symbol/in-degree; pattern from dependency graph; dependencies (aggregate folders if >200 edges); write `_scan.md` in staging.

## PHASE 2 (Hygiene, flag-only)
- Flag junk; create/append `.gitignore`; dead-code candidates = zero refs + zero degree + not entry/config; grep cross-check; no cleanup without confirmation.

## PHASE 3-7 (Draft Artifacts in Staging)
- Write all drafts to `<os.tmpdir()>/0ai_context-<sha8>/` first; never straight to final paths.

## PHASE 7.5 (Merge Diff, read-only, disk-sourced)
- Re-read staged files from disk. Missing target -> CREATE.
- v3-native -> per-section diff. v1/v2/no-frontmatter/v3-no-markers -> PROPOSE (`a` replace, `b` append under markers, `c` abort). Corrupt -> BLOCK.

## PHASE 7.6 (Confirm Gate)
- Print plan table; require explicit confirm (or a/b/c). Non-interactive -> copy plan to `reports/NN+1-remap-plan.md`, remove lock, STOP.

## PHASE 7.9 (Apply)
- Backup: git branch (or tag if detached) `0ai-context-backup-<ts>`; or copy dir if no git.
- Apply per plan; record sha256 per file; on failure restore and stop.
- Cleanup staging/unused empty report; keep lock until Phase 8.

## PHASE 8 (Self-Check)
- Verify files/markers/frontmatter/BOM-CRLF/line limits/evidence count/smoke/lock/staging/git delta; release lock only on pass.

## SELF-CHECK
- [ ] 7+ artifacts (6 core + >=1 report)
- [ ] SEED.md < 600 lines; File Structure Map <= 40 lines
- [ ] frontmatter `schema_version: 3.1` with `mode_created` + `mode_last_update`
- [ ] AUTO/HUMAN/HYBRID/PRESERVE/APPEND marker pairs balanced
- [ ] `.gitignore` action logged; source untouched
- [ ] SEED §9 has >= 3 `E-NN`; no 4-backtick fences
- [ ] report has `## Skills Loaded` and `## MCP Evidence`
- [ ] backup branch/tag/dir logged; lock released only after pass

## MANUAL TEST
- Run `flutter analyze --fatal-infos` and `flutter test` for source changes (118/237 counts are currently unverified).
- Spot-check rendered diffs and report statements against MCP evidence.

## REPORT FORMAT
- `reports/NN-slug.md` with: `## Skills Loaded`, `## MCP Evidence`, `## Mode & Plan`, `## Phase Results`, `## Merge Diff`, `## Self-Check`, `## MCP Evidence Appendix`.

## CHAT OUTPUT
- 12-line block: status, tier, mode, context_packet, files_written, files_preserved, tech_stack, mcp_evidence, skills_loaded, hygiene_status, backup, next.

## CONSTRAINTS
- Allowed writes: `0ai_context/**`, `.gitignore` (source changes only with explicit task/user confirmation).
- No auto-commit. Function <= 40 lines; file <= 400 lines. Evidence-first; cite `E-NN` or `path:line`.
- Staging lives outside project root. Never skip the lock or confirm gate.

## SUCCESS CRITERIA
- All Phase 8 checks pass; lock clean; staging clean; working tree delta limited to allowed paths; report and STATE updated.

## Common Patterns Learned
1. Evidence-first: every claim cites `E-NN` or `path:line`.
2. Diagnose before fixing: root cause investigation precedes patches.
3. `NN-slug.md` naming: zero-padded NN, no dates.
4. Budgets: functions <= 40 lines, files <= 400 lines.
5. Trust `0ai_context/`, never AI memory.
6. MCP-first evidence; mark anything else unverified.
