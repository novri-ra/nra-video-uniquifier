---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: UPDATE
mode_last_update: UPDATE
generated_at: 2026-12-29T12:30:00Z
evidence_map_version: 37ce4def60c470abded565e969da8346442c56e5046b96da49e27db0d24ad931
parent_report: reports/12-refactor-ffmpeg-recovery.md
---

# Filter Builders Session 1A — Video Pipeline Helpers Extraction from `filter_builders.dart`

## Skills Loaded
- `senior-architect` (mandatory)
- `clean-code` (mandatory)
- `systematic-debugging` (mandatory)
- `senior-qa` (mandatory)
- `ponytail` (mandatory)
- `flutter-expert` (mandatory stack)
- `performance` (mandatory)

## MCP Evidence
- Pre-edit baseline (`index_repository(mode=full)`): 2199 nodes / 6543 edges, status `ready`, `indexed_at` `2026-12-29T11:56:47Z`, parse_partial 7, skipped 0. Prior SS2 snapshot 2183 nodes / 6519 edges -> pre-edit delta +16 nodes / +24 edges (not a blocker).
- `check_index_coverage(paths=[lib,test])` pre-edit: `status: no_recorded_issue`, `ignored_files 118/118`, `hash_records_complete true`, `generation_matches true`.
- `detect_changes(base_branch=HEAD, scope=files, limit=30)` pre-edit: `changed_total 2` (`0ai_context/.lock`, `0ai_context/reports/14-refactor-filter-builders-1a.md` setup files only).
- `get_file_outline(lib/core/services/filter_builders.dart, limit=200)` pre-edit: 27 rows (baseline table below).
- Post-apply `index_repository(mode=full)` (E-20): 2201 nodes / 6543 edges, `indexed_at` `2026-12-29T12:24:19Z`, parse_partial 7, skipped 0, parse_unusable 0.
- Post-apply `index_status` (E-21): status `ready`, 2201 nodes / 6543 edges @ `2026-12-29T12:24:19Z`.
- Post-apply `check_index_coverage` (E-01): paths `lib`,`test` -> `status: no_recorded_issue`, `ignored_files 120/120`, `hash_records_complete true`, `generation_matches true`.
- Post-apply `get_file_outline(lib/core/services/filter_builders.dart, limit=200)` (E-11): 21 rows (`total 21`, `has_more false`; class `FilterBuilders` 11-608).
- Post-apply `get_file_outline(lib/core/services/filter_builders_video_pipeline.dart, limit=200)` (E-12): 6 rows (`total 6`, `has_more false`; 6 top-level `Function` nodes, no static methods).
- Evidence map rebuilt: **new `evidence_map_version` `37ce4def60c470abded565e969da8346442c56e5046b96da49e27db0d24ad931` (30 entries)**. Old 29-entry hash `7d4f87b7e7ff73c75535291e67387844d859353bc6736a4ceb2c20e4a5351637` was reproduced exactly by removing the new part outline query (validation `old_matches True`). New `get_file_outline` for `filter_builders_video_pipeline.dart` sorts in as **E-12** between `filter_builders.dart` (E-11) and `history_service.dart`; old **E-12..E-29 -> E-13..E-30**. Active SEED/STATE references re-linked; historical reports 01/02 and report 12 keep their historical map versions.

## Mode & Plan
- **Mode**: UPDATE (apply confirmed via exact reply `Confirm — apply Filter Builders Session 1A`).
- **Goal**: Session 1A of the two-session split — extract ONE cohesive subset (video pipeline private helpers, 6 functions) from `lib/core/services/filter_builders.dart` into new part file `lib/core/services/filter_builders_video_pipeline.dart` via `part`/`part of`; zero behavior change, zero public API change; parent 880 -> 608 lines.
- **Report 13 pre-check**: `Test-Path 0ai_context/reports/13-refactor-ffmpeg-execution.md` -> `False` before apply (rolled back in SS3; no conflict).
- **Backup branch**: `0ai-context-backup-20261229T122134Z` created at HEAD `772724606bb9af3bc37bd4be813a265165e71e1d` before Phase 4 apply. No commit/push.

## Baseline Section — Video Pipeline Helpers Exact Spans (verified via MCP outline + `path:line`)

| Helper | Kind | Start-End | Lines | Complexity | Callers in parent (`path:line`) | Indirect test coverage |
|---|---|---|---:|---|---|---|
| `_buildCanvasChain` | private static helper | 10-43 | 34 | Low | `buildVideoFilter` `:415` | `test/filter_builders_test.dart` 3/3; canvas cases `test/ffmpeg_service_test.dart:668,696,719,733,749,769,856,1367` |
| `_buildPostCanvasFilters` | private static helper | 45-103 | 59 | High | `buildVideoFilter` `:426` | `buildVideoFilter` indirect (same tests) |
| `_buildSpatialCrop` | private static helper | 158-198 | 41 | Medium | `_buildCanvasChain` `:30`; `_buildFiltersList` `:236` | canvas/standard pipeline tests |
| `_buildFiltersList` | private static helper | 200-276 | 77 | High | `buildVideoFilter` `:388` | `buildVideoFilter`; F10 ordering tests `test/filter_builders_test.dart:7-89` |
| `_resolveNoiseStrength` | private static helper | 278-293 (doc 278-282) | 16 | Low | `_buildPostCanvasFilters` `:87`; `_buildFiltersList` `:254` | noise stage `test/filter_builders_test.dart:27,51` |
| `_fallbackVideoFilter` | private static helper | 295-335 | 41 | Low | `buildVideoFilter` catch `:463` | `buildVideoFilter` fallback + LUT path |

Subset total: **268 code/doc lines**, 6 helpers. Remaining private blocks in parent for Session 1B: `_buildEffectSegments` 483-508, `_applyLut` 510-524, `_applyAbsoluteLut` 526-537, `_applyBlendedLut` 539-566, `_stripPixelFormatStage` 568-574, `_buildStageSegment` 722-769 (136 lines). Untouched helpers remain in class `FilterBuilders`; part calls them via `FilterBuilders._applyLut`.

### Public API Contract (unchanged, 14 public static members)
`canonicalDimensions` (`:13`), `buildScaleFilter` (`:28`), `resolveVideoCodecArgs` (`:44`), `buildVideoFilter` (`:76`), `buildAudioFilter` (`:315`), `buildUnifiedEffectFilter` (`:353`), `buildBlurredCanvasEffect` (`:377`), `buildMotionEchoEffect` (`:385`), `buildRgbSplitEffect` (`:395`), `buildDreamyBloomEffect` (`:405`), `build16mmFilmToneEffect` (`:415`), `buildDynamicGrainEffect` (`:420`), `orderEffectsByStage` (`:429`), `buildPreviewFilterChain` (`:500`). 6 remaining private static helpers untouched for Session 1B (`_buildEffectSegments`, `_applyLut`, `_applyAbsoluteLut`, `_applyBlendedLut`, `_stripPixelFormatStage`, `_buildStageSegment`).

### F10 Assertion List (`test/filter_builders_test.dart`, 3 tests)

| Test | Lines | Assertions (exact order contract) |
|---|---|---|
| `buildVideoFilter includes all canonical stages` | 7-32 | `contains('setpts=')`, `contains('crop=')`, `contains('unsharp=')`, `contains('colorchannelmixer')`, `contains('eq=')`, `contains('noise=')`, `contains('scale=w=')`, `contains('fps=')`, `contains('drawbox=')`, `endsWith('format=yuv420p')` |
| `filter stages appear in deterministic order post-Wave-1` | 34-73 | indices `> -1`; order `unsharpIdx < ccIdx < eqIdx < noiseIdx < scaleIdx < fpsIdx < drawIdx` (`unsharp= -> colorchannelmixer -> eq= -> noise= -> scale=w= -> fps= -> drawbox=`) |
| `format=yuv420p is the very last stage` | 75-89 | `endsWith('format=yuv420p')` |

Moved string literals and ordering are unchanged; only 7 call sites were qualified for members that stay in class `FilterBuilders` (part lines 14, 55, 84, 161, 198, 252, 274): `FilterBuilders.canonicalDimensions(` x3, `FilterBuilders.buildScaleFilter(` x2, `FilterBuilders.buildVideoFilter(` x1, `FilterBuilders._applyLut(` x1.

## Split Decision Calculation
- Parent 880 lines; target <400 (<=399); minimum net reduction `880 - 399 = 481` lines; `part` directive + blank adds 2 lines -> **total extraction estimate = 483 lines minimum**.
- All 12 existing private blocks = 404 code/doc lines (+ separators); moving all of them still leaves parent ~460-463 lines (>400), so Session 1B must also relocate/extract parts of public method bodies.
- 483 > 300 -> **split decision = two-session**; **Session 1A subset = 275-line part file** (1 `part of` header + 1 blank + 268 moved lines + 5 separators). Parent 880 -> 608 lines after removing 274 lines and adding 2 directive lines (net -272).
- Post-apply actual line counts verified: parent **608** lines (within ±5 of target 608), part **275** lines (<400). Split decision math confirmed.

## Plan Table (executed after confirm)

| Step | Action | Result |
|---|---|---|
| Phase 3 | Backup branch at HEAD `7727246` | PASS (`0ai-context-backup-20261229T122134Z`) |
| Phase 4 | Stage parent+part cleanly (Python, LF), verify counts/qualifiers, apply to disk | PASS |
| Phase 5 | MCP full re-index; query parent+part outlines; rebuild evidence map; re-link E-NN | PASS (`2201/6543`, E-11=21 rows, E-12=6 rows; 30-entry map) |
| Phase 6 | `flutter analyze --fatal-infos`; full + targeted tests | PASS (0 issues; 253/253; 3/3; 47/47; 6/6) |
| Phase 7 | Populate report 14; sync STATE/SEED/INDEX | PASS |
| Phase 8 | Run 17 verbatim checks; release lock; final git status | PASS (lock removed; 6 expected files) |
| Rollback | Not required (no STOP condition hit) | n/a |

## Phase Results
- Phase -1 Baseline: PASS (HEAD `7727246`, branch `development`, clean source tree before lock/report setup; report 13 absent).
- Phase 0 MCP: PASS (baseline full index 2199/6543 @ `2026-12-29T11:56:47Z`; coverage 118/118; outline 27 rows; map hash `7d4f87b7…`).
- Phase 1 Baseline & Spans: PASS (table above; F10 baselined 3/3).
- Phase 3 Backup: PASS (`0ai-context-backup-20261229T122134Z` at `7727246`).
- Phase 4 Apply: PASS (`filter_builders.dart` 880 -> 608 L; `filter_builders_video_pipeline.dart` created 275 L; 2 insertions / 274 deletions in parent).
- Phase 5 MCP Re-index & Map: PASS (2201 nodes / 6543 edges @ `2026-12-29T12:24:19Z`; parent outline 21 rows, part outline 6 rows; map rebuilt 30 entries `37ce4def…`; old E-12..E-29 -> E-13..E-30).
- Phase 6 Quality Gate: PASS (`flutter analyze --fatal-infos` 0 issues; `flutter test` 253/253; `filter_builders_test.dart` 3/3; `ffmpeg_service_test.dart` 47/47; `render_diagnostic_service_test.dart` 6/6).
- Phase 7 Docs Sync: PASS (report 14, STATE.md, SEED.md §6+§9+active E-NN re-link, reports/INDEX.md row 14).
- Phase 8 Lock & Final Check: PASS (`0ai_context/.lock` removed after checks; final git status 6 files; no commit/push).

## Disk Verification (Verbatim Outputs — 17 Post-Apply Checks)

1. `flutter analyze --fatal-infos`:
```text
Analyzing nra_video_uniquifier...                               
No issues found! (ran in 7.8s)
```

2. `flutter test --reporter expanded` (full suite):
```text
00:56 +253: All tests passed!
```

3. `flutter test test/filter_builders_test.dart --reporter expanded`:
```text
00:00 +0: loading C:/Users/Administrator/Saved Games/_Project/nra_video_uniquifier/test/filter_builders_test.dart
00:00 +0: FilterBuilders - Kanonik Filtergraph Ordering (F10) buildVideoFilter includes all canonical stages
00:00 +1: FilterBuilders - Kanonik Filtergraph Ordering (F10) filter stages appear in deterministic order post-Wave-1
00:00 +2: FilterBuilders - Kanonik Filtergraph Ordering (F10) format=yuv420p is the very last stage
00:00 +3: All tests passed!
```

4. `flutter test test/ffmpeg_service_test.dart --reporter expanded`:
```text
00:00 +42: Command string structural diagnostics D5 LUT applied after effects in complex graphs
00:00 +43: Command string structural diagnostics D5b LUT-only export never falls back to -c:v copy
00:00 +44: Command string structural diagnostics D6 drawbox in canvas chain
00:00 +45: Command string structural diagnostics D7 resolution matrix: frame skip emits decimate and normalizer at every resolution
00:00 +46: Command string structural diagnostics D8 resolution matrix: custom targetFps honored at every resolution
00:00 +47: All tests passed!
```

5. `flutter test test/render_diagnostic_service_test.dart --reporter expanded`:
```text
00:00 +1: RenderDiagnosticService Verifikasi dimensi expected vs actual (pass path)
00:00 +2: RenderDiagnosticService Verifikasi dimensi expected vs actual (fail path - truncated)
00:00 +3: RenderDiagnosticService codec mismatch path
00:00 +4: RenderDiagnosticService RenderDiagnosticInfo mendeteksi dimensi truncated portrait
00:00 +5: RenderDiagnosticService RenderIntegrityException kontrak message valid
00:00 +6: All tests passed!
```

6. `git status --porcelain` (final, lock absent):
```text
 M 0ai_context/SEED.md
 M 0ai_context/STATE.md
 M 0ai_context/reports/INDEX.md
 M lib/core/services/filter_builders.dart
?? 0ai_context/reports/14-refactor-filter-builders-1a.md
?? lib/core/services/filter_builders_video_pipeline.dart
```

7. Parent modified `M` verified in check 6 (`M lib/core/services/filter_builders.dart`). Working tree has exactly 6 expected files; no `0ai_context/.lock`.

8. `git diff --stat -- lib/core/services/filter_builders.dart`:
```text
 lib/core/services/filter_builders.dart | 276 +--------------------------------
 1 file changed, 2 insertions(+), 274 deletions(-)
```

9. Line counts (`parent=608`, `part=275`; target parent 608 ±5, part <400):
```text
parent=608
part=275
```

10. `Get-Content lib/core/services/filter_builders_video_pipeline.dart -First 3`:
```text
part of 'filter_builders.dart';

String _buildCanvasChain({
```

11. Directives: `part 'filter_builders_video_pipeline.dart';` in parent (line 8) = 1; `part of 'filter_builders.dart';` first line of part = 1.

12. Empty catch grep (`catch\s*\([^)]*\)\s*\{\s*\}`) across both files = **0**.

13. Static subset definitions (`^\s*static\s+.*(_buildCanvasChain|_buildPostCanvasFilters|_buildSpatialCrop|_buildFiltersList|_resolveNoiseStrength|_fallbackVideoFilter)`) = **0** (all 6 became top-level functions in part).

14. Helper grep def+call:
```text
_buildCanvasChain = 2 matches: filter_builders.dart:143, filter_builders_video_pipeline.dart:3
_buildPostCanvasFilters = 2 matches: filter_builders.dart:154, filter_builders_video_pipeline.dart:38
_buildSpatialCrop = 3 matches: filter_builders_video_pipeline.dart:23, filter_builders_video_pipeline.dart:98, filter_builders_video_pipeline.dart:176
_buildFiltersList = 2 matches: filter_builders.dart:116, filter_builders_video_pipeline.dart:140
_resolveNoiseStrength = 3 matches: filter_builders_video_pipeline.dart:80, filter_builders_video_pipeline.dart:194, filter_builders_video_pipeline.dart:223
_fallbackVideoFilter = 2 matches: filter_builders.dart:191, filter_builders_video_pipeline.dart:235
```

15. Public API signatures unchanged: `Select-String -Path lib/core/services/filter_builders.dart -Pattern '^\s*static\s'` lists the same 14 public members (now lines 13, 28, 44, 76, 315, 353, 377, 385, 395, 405, 415, 420, 429, 500) plus the 6 Session 1B private helpers; no signature text changed; `flutter analyze --fatal-infos` 0 issues.

16. F10 order preserved: checks 3 (3/3, 24 assertions contract) plus `git diff --unified=0 -- lib/core/services/filter_builders.dart` hunk headers:
```text
@@ -7,0 +8,2 @@ import '../utils/path_redactor.dart';
+part 'filter_builders_video_pipeline.dart';
@@ -10,95 +11,0 @@ class FilterBuilders {
@@ -158,179 +64,0 @@ class FilterBuilders {
```
No filter literal/order edits in part beyond the 7 `FilterBuilders.` call qualifiers (part lines 14, 55, 84, 161, 198, 252, 274).

17. Lock release: `Test-Path 0ai_context/.lock` -> `False` (released only after checks 1-16 passed). No commit/push performed.

## Merge Diff Summary
- `lib/core/services/filter_builders.dart`: added `part 'filter_builders_video_pipeline.dart';` + blank line after imports (2 insertions); removed lines 10-103 and 158-335 bodies of the 6 video pipeline helpers (274 deletions) -> 608 lines. Public API, effects, LUT, segment, audio, preview code untouched.
- `lib/core/services/filter_builders_video_pipeline.dart`: new 275-line part file (`part of 'filter_builders.dart';`), 6 top-level private functions (`_buildCanvasChain`, `_buildPostCanvasFilters`, `_buildSpatialCrop`, `_buildFiltersList`, `_resolveNoiseStrength`, `_fallbackVideoFilter`), 7 qualified `FilterBuilders.*` call sites, verbatim filter strings/order.
- `0ai_context/SEED.md`: frontmatter hash, §0 map note, active E-NN re-linked (old E-12..E-29 -> E-13..E-30), §3/§5 line refs + FilterBuilders part entry, §6 file tree (101 Dart files, filter_builders 608 L + part 275 L), §7/§9 evidence index (30 entries, E-12 new).
- `0ai_context/STATE.md`: frontmatter hash, snapshot, git (backup branch, HEAD, working tree 6 files), MCP index/coverage/outlines/map, module health E-NN refs, hygiene Session 1A gate, cleanup log append.
- `0ai_context/reports/INDEX.md`: row 14 added; frontmatter hash/date synced.
- Untouched: all other source files (including `ffmpeg_service*.dart`, `settings_service.dart`, `modifiers_card.dart`, `render_diagnostic_service.dart`, `variation_generator.dart`, `path_redactor.dart`), tests, dependencies, `.gitattributes`, `.gitignore`, README/AGENTS/SKILLS/ADR, Session 1B helpers.

## Self-Check
- [x] 7/7 mandatory skills loaded (`senior-architect`, `clean-code`, `systematic-debugging`, `senior-qa`, `ponytail`, `flutter-expert`, `performance`)
- [x] Confirm gate waited for exact `Confirm — apply Filter Builders Session 1A`
- [x] Precondition verified: report 13 absent (`Test-Path` `False`)
- [x] Backup branch created before apply (`0ai-context-backup-20261229T122134Z` at `7727246`)
- [x] MCP full re-index + index_status + coverage + outlines parent/part + evidence map rebuilt
- [x] Evidence map 30 entries `37ce4def…`; old 29-entry hash validated; active E-NN re-linked (old E-12..E-29 -> E-13..E-30)
- [x] Parent `lib/core/services/filter_builders.dart` modified (`M`), 880 -> 608 lines
- [x] New part `lib/core/services/filter_builders_video_pipeline.dart` 275 lines (<400), first line `part of 'filter_builders.dart';`
- [x] Parent has `part 'filter_builders_video_pipeline.dart';`; diff stat non-zero (2 insertions, 274 deletions)
- [x] 6 helpers moved as top-level functions (0 static subset defs); 7 `FilterBuilders.*` qualifiers applied; helper def+call grep verified
- [x] 0 empty catch; F10 canonical order preserved; public API unchanged
- [x] `flutter analyze --fatal-infos` 0 issues
- [x] `flutter test` 253/253; `filter_builders_test.dart` 3/3; `ffmpeg_service_test.dart` 47/47; `render_diagnostic_service_test.dart` 6/6
- [x] Report 14 written with verbatim outputs; STATE/SEED/INDEX synced
- [x] Lock released only after checks (`Test-Path` `False`); final git status exactly 6 expected files
- [x] No commit/push; no out-of-scope file edits

## MCP Evidence Appendix
| Tool | Query (canonical args) | Result count / evidence |
|---|---|---|
| `index_repository` (E-20) | `mode=full, repo_path=<repo>` | 2201 nodes / 6543 edges, `indexed_at` `2026-12-29T12:24:19Z`, parse_partial 7, skipped 0 |
| `index_status` (E-21) | `diagnostics=summary, format=json` | status `ready`, 2201 nodes / 6543 edges |
| `check_index_coverage` (E-01) | `paths=[lib,test], diagnostics=full, format=json` | 2 paths, `no_recorded_issue`, `ignored_files 120/120`, `hash_records_complete true`, `generation_matches true` |
| `detect_changes` (E-02) | `base_branch=HEAD, scope=files, format=json, limit=30` | pre-edit `changed_total 2`; post-apply pre-doc-sync `changed_total 4`; final post-sync `changed_total 6` (SEED, STATE, INDEX, parent, report 14, part; lock absent), merge_base `7727246…` |
| `get_file_outline` (E-11) | `file_path=lib/core/services/filter_builders.dart, limit=200` | pre-edit 27 rows; post-apply **21 rows** (`total 21`, `has_more false`; `FilterBuilders` 11-608) |
| `get_file_outline` (E-12) | `file_path=lib/core/services/filter_builders_video_pipeline.dart, limit=200` | post-apply **6 rows** (`total 6`, `has_more false`; 6 top-level Functions) |
| Evidence map rebuild | sorted canonical `{tool,args}` JSON array sha256 | old hash `7d4f87b7…` validated (`old_count 29`); new hash `37ce4def…` (`new_count 30`); new E-12 = part outline, old E-12..E-29 -> E-13..E-30 |
