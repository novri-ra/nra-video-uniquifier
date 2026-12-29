---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: UPDATE
mode_last_update: UPDATE
generated_at: 2026-12-29T13:25:00Z
evidence_map_version: d7d58fbc30294c3250eb5141d03326d6427e8eec56fcfd3be9f4d5ece5112dfc
parent_report: reports/15-refactor-settings-service.md
---

# Filter Builders Session 1B — Effects & LUT Helper Extraction from `filter_builders.dart`

## Skills Loaded
- `senior-architect` (mandatory)
- `clean-code` (mandatory)
- `systematic-debugging` (mandatory)
- `senior-qa` (mandatory)
- `ponytail` (mandatory)
- `flutter-expert` (mandatory stack)
- `performance` (mandatory)

## MCP Evidence
- Pre-edit baseline full index: 2262 nodes / 6713 edges, status `ready`, `indexed_at` `2026-12-29T13:13:34Z`; coverage `lib,test` -> `no_recorded_issue`; active evidence map 31 entries `de07889f817357b864c3ea3d6bbb90670163f5d65051e103e9be4be5b6ce1f4f`; `filter_builders.dart` baseline outline 21 rows (class + 14 public + 6 private helpers); `filter_builders_video_pipeline.dart` baseline outline 6 rows with 1 `FilterBuilders._applyLut` qualifier at line 274.
- Post-apply `index_repository(mode=full)` (E-22): **2264 nodes / 6707 edges**, `indexed_at` `2026-12-29T13:21:37Z`, parse_partial 7, skipped 0, parse_unusable 0, not_indexed files_count 127 (ignored by design).
- Post-apply `index_status` (E-23): status `ready`, 2264 nodes / 6707 edges @ `2026-12-29T13:21:37Z`.
- Post-apply `check_index_coverage` (E-01): paths `lib`,`test` -> `status: no_recorded_issue`; `ignored_files 127/127`, `hash_records_complete true`, `generation_matches true`, `coverage_version 9`, generation `2026-12-29T13:21:37Z`.
- Post-apply `detect_changes` (E-02): merge_base `eab5df19ea38eedd3049e008fa4d22e1e4db649c`; post-apply pre-doc-sync `changed_total 5` (`0ai_context/.lock`, report 16, `filter_builders.dart`, `filter_builders_effects_lut.dart`, `filter_builders_video_pipeline.dart`), `impacted_total 0`; final post-sync `changed_total 7` verified (SEED, STATE, INDEX, parent, video_pipeline, new part, report 16; lock absent; `impacted_total 0`).
- Post-apply `get_file_outline(lib/core/services/filter_builders.dart, limit=200)` (E-11): **15 rows** (`total 15`, `has_more false`; class `FilterBuilders` 12-467; baseline 21 rows -> 6 private helper rows moved to part).
- Post-apply `get_file_outline(lib/core/services/filter_builders_effects_lut.dart, limit=200)` (E-12): **6 rows** (`total 6`, `has_more false`; all top-level `Function` nodes: `_buildEffectSegments`, `_applyLut`, `_applyAbsoluteLut`, `_applyBlendedLut`, `_stripPixelFormatStage`, `_buildStageSegment`; 0 static methods).
- Post-apply `get_file_outline(lib/core/services/filter_builders_video_pipeline.dart, limit=200)` (E-13): 6 rows unchanged (`total 6`, `has_more false`; 6 top-level Functions, no static methods).
- Post-apply active entity search (E-31): 15 entities returned; `FilterBuilders` `12-467` in=8; `SettingsService` 55, `UniquifierProvider` 38, `TargetResolution` 28, `UpscaleEngine` 26, `UnifiedVisualEffect` 25, `VideoCodec` 20, `BatchQueueProvider` 18, `FfmpegService` 14, `HistoryService` 9, `BatchVideoItem` 7, `VideoExportItem` 5, `RenderDiagnosticInfo` 5, `VariationGenerator` 5, `AiSuperResolutionService` 1.
- Post-apply `trace_path(processVideo, limit=60)` (E-32): 38 callees / 0 resolved callers.
- Evidence map rebuilt: **new `evidence_map_version` `d7d58fbc30294c3250eb5141d03326d6427e8eec56fcfd3be9f4d5ece5112dfc` (32 entries)**. Old 31-entry hash `de07889f817357b864c3ea3d6bbb90670163f5d65051e103e9be4be5b6ce1f4f` validated (`old_matches True`, `old_count 31`). New part outline query sorts in as **E-12** between `filter_builders.dart` (E-11) and `filter_builders_video_pipeline.dart`; old **E-12..E-31 -> E-13..E-32**. Active SEED/STATE/report 16/INDEX re-linked; historical reports keep their historical map versions.

## Mode & Plan
- **Mode**: UPDATE (apply confirmed via exact reply `Confirm — apply Filter Builders Session 1B.`).
- **Goal**: Session 1B of the filter-builders refactor — extract ONE cohesive subset (6 effects/LUT private helpers, 136 code/doc lines) from `lib/core/services/filter_builders.dart` into new part `lib/core/services/filter_builders_effects_lut.dart` via `part`/`part of`; zero behavior change, zero public API change; parent 608 -> 467 lines, new part 135 lines, `filter_builders_video_pipeline.dart` 275 lines unchanged except cross-part call site.
- **Report slot**: `0ai_context/reports/16-refactor-filter-builders-1b.md` reserved 0 bytes before apply; `0ai_context/.lock` acquired, released only after all Phase 8 checks pass.
- **Backup branch**: `0ai-context-backup-20261229T131850Z` created at HEAD `eab5df19ea38eedd3049e008fa4d22e1e4db649c` after confirm and before any repo source write. No commit/push.
- **Out of scope (untouched)**: `ffmpeg_service*.dart`, `settings_service*.dart`, `modifiers_card.dart`, `render_diagnostic_service.dart`, `variation_generator.dart`, `path_redactor.dart`, `uniquifier_provider.dart`, `history_service.dart`, all tests, `.gitattributes`, `.gitignore`, README/AGENTS/SKILLS, ADR, dependencies; 4 dead-code flags preserved.

## Baseline

### Helper Spans & Subset (verified via MCP outline + `path:line` on HEAD `eab5df1`)

| Helper | Kind (baseline) | Baseline span (incl. docs) | Lines | Static def line | Baseline call sites (`path:line`) | Post-move location | Test coverage (baseline) |
|---|---|---|---:|---:|---|---|---|
| `_buildEffectSegments` | private static method | 211-236 | 26 | 216 | `filter_builders.dart:177,182` (`buildVideoFilter`) | part top-level def line 8; parent calls 178,183 unchanged | indirect `test/ffmpeg_service_test.dart:45-68`, D5 `:1282` |
| `_applyLut` | private static method | 238-252 | 15 | 242 | `filter_builders.dart:187` (`buildVideoFilter`), `:554` (`buildPreviewFilterChain`); `filter_builders_video_pipeline.dart:274` via `FilterBuilders._applyLut` | part def line 34; parent calls 188,413; pipeline call line 274 now unqualified `_applyLut` | indirect F10, D5/D5b |
| `_applyAbsoluteLut` | private static method | 254-265 | 12 | 255 | internal `filter_builders.dart:250` (`_applyLut`), `:287` (`_applyBlendedLut`) | part def line 43; part calls 38,71 | indirect via LUT tests |
| `_applyBlendedLut` | private static method | 267-294 | 28 | 269 | internal `filter_builders.dart:251` (`_applyLut`) | part def line 57; part call 39 | no direct test path (`lutOpacity < 1` untested) |
| `_stripPixelFormatStage` | private static method | 296-302 | 7 | 298 | internal `filter_builders.dart:288` (`_applyBlendedLut`) | part def line 82; part call 72 | no direct test path (blended non-`[vout]` untested) |
| `_buildStageSegment` | private static method | 450-497 | 48 | 450 | internal `filter_builders.dart:225` (`_buildEffectSegments`), `:593` (`buildPreviewFilterChain`) | part def line 88; part call 17; parent call 452 | indirect `test/unified_effect_preview_test.dart:134-155` + effect tests |

Subset total: **136 code/doc lines** (26+15+12+28+7+48). Removing the 6 helper blocks also removes their 6 trailing separator blank lines (142 total deletions) and adds 1 `part` directive line: parent 608 - 142 + 1 = **467 lines**. The new part is 135 lines (1 `part of` + 1 blank + formatted helpers). No moved helper contains an empty catch, `debugPrint` removal, or `redactException` change.

### Cross-Part Call Site
Only cross-part qualifier change in the whole session (`filter_builders_video_pipeline.dart`, single line at 274):
```diff
-  return FilterBuilders._applyLut(graph, lutPath, lutOpacity: lutOpacity);
+  return _applyLut(graph, lutPath, lutOpacity: lutOpacity);
```
Because both files are `part`/`part of` the same library, private top-level `_applyLut` in `filter_builders_effects_lut.dart` resolves without any `FilterBuilders.` prefix. `Select-String -Path lib/core/services/filter_builders_video_pipeline.dart -Pattern "FilterBuilders\._"` returns **0 matches**. All parent call sites remain unqualified (`_buildEffectSegments` 178/183, `_applyLut` 188/413, `_buildStageSegment` 452); part internal calls use top-level names only (0 `FilterBuilders.` qualifiers in part).

### Public API Outline (unchanged, 14 public static members)
Baseline class `FilterBuilders` at `filter_builders.dart:11-608`; post-apply `12-467`. Baseline MCP outline 21 rows -> post 15 rows (class + 14 public; the 6 moved private helpers are now top-level Functions in E-12). Signature extraction comparison: `orig_sigs 14`, `new_sigs 14`, `sig_diffs 0`, `orig_names_not_new []`, `new_names_not_orig []`.

| Public static member | Baseline signature line | Post signature line | Post MCP outline span | Status |
|---|---:|---:|---|---|
| `canonicalDimensions` | 13 | 14 | 14-17 | identical signature/body |
| `buildScaleFilter` | 28 | 29 | 29-33 | identical signature/body (`scale=...` literal now line 38) |
| `resolveVideoCodecArgs` | 44 | 45 | 45-48 | identical signature/body |
| `buildVideoFilter` | 76 | 77 | 77-105 | identical signature/body (actual body lines 77-210; Session 1C target) |
| `buildAudioFilter` | 315 | 223 | 223-231 | identical signature/body |
| `buildUnifiedEffectFilter` | 353 | 261 | 261-265 | identical signature/body |
| `buildBlurredCanvasEffect` | 377 | 285 | 285-285 | identical signature/body |
| `buildMotionEchoEffect` | 385 | 293 | 293-296 | identical signature/body |
| `buildRgbSplitEffect` | 395 | 303 | 303-306 | identical signature/body |
| `buildDreamyBloomEffect` | 405 | 313 | 313-316 | identical signature/body |
| `build16mmFilmToneEffect` | 415 | 323 | 323-323 | identical signature/body |
| `buildDynamicGrainEffect` | 420 | 328 | 328-328 | identical signature/body |
| `orderEffectsByStage` | 429 | 337 | 337-339 | identical signature/body |
| `buildPreviewFilterChain` | 500 | 359 | 359-372 | identical signature/body (Session 1C target) |

### F10 Assertion List (`test/filter_builders_test.dart`, 3 tests, 3/3 pass)

| Test | Lines | Assertions (exact order contract) |
|---|---|---|
| `buildVideoFilter includes all canonical stages` | 7-32 | `contains('setpts=')`, `contains('crop=')`, `contains('unsharp=')`, `contains('colorchannelmixer')`, `contains('eq=')`, `contains('noise=')`, `contains('scale=w=')`, `contains('fps=')`, `contains('drawbox=')`, `endsWith('format=yuv420p')` |
| `filter stages appear in deterministic order post-Wave-1` | 34-73 | indices `> -1`; order `unsharpIdx < ccIdx < eqIdx < noiseIdx < scaleIdx < fpsIdx < drawIdx` (`unsharp= -> colorchannelmixer -> eq= -> noise= -> scale=w= -> fps= -> drawbox=`) |
| `format=yuv420p is the very last stage` | 75-89 | `endsWith('format=yuv420p')` |

Moved literals and stage ordering are byte-for-byte preserved in the new part; F10 tests pass 3/3 post-apply. `buildVideoFilter`/`buildPreviewFilterChain` bodies remain verbatim in parent for Session 1C; only helper locations changed.

## Refactor Design
- **Cohesive subset**: the six effect/LUT helpers form one self-contained stage-building subsystem (label-isolated effect stages, LUT insertion, absolute/blended LUT paths, pixel-format stripping, per-effect stage segment). Moving them yields the full 141-line parent reduction available without touching public method bodies or the public API; remaining parent (467 lines) still requires **Session 1C** (public API wrapper/body strategy for `buildVideoFilter` and `buildPreviewFilterChain`) to reach <400 lines.
- **Part structure**: `lib/core/services/filter_builders_effects_lut.dart` starts with `part of 'filter_builders.dart';` (line 1), then 6 top-level private functions at lines 8, 34, 43, 57, 82, 88. Parent gains `part 'filter_builders_effects_lut.dart';` at line 9 after the existing `filter_builders_video_pipeline.dart` part directive at line 8. Because Dart `part`/`part of` shares one library scope, private visibility and behavior are unchanged; no new imports, exports, or library boundaries were introduced.
- **Formatting-only signature collapse**: to keep the new part `dart format`-clean, four staged multi-line signatures were collapsed to canonical single-line forms (`_applyLut`, `_applyAbsoluteLut`, `_applyBlendedLut`, `_stripPixelFormatStage`); staged part 143 -> final 135 lines (-8 formatting lines, no logic change). Parent stayed 467 lines; parent and new part are `dart format` diff-check clean (0 changed). `filter_builders_video_pipeline.dart` retains its pre-existing formatter drift in unrelated lines (baseline HEAD also reports changed; left untouched). No new empty catch; existing `debugPrint`/catch text and all `redactException` calls preserved.
- **Behavior contract**: no filter string, label, ordering, LUT path normalization, opacity clamp, or fallback branch changed. `filter_builders_video_pipeline.dart` has exactly one modified line (274). Dead-code flags (including `TargetResolution.scaleFilter` at `settings_service.dart:83`) untouched; no deletions.

## Phase Results
- Phase -1 Baseline: PASS (branch `development`, HEAD `eab5df19ea38eedd3049e008fa4d22e1e4db649c`, clean working tree before setup; report 16 slot reserved 0 bytes; lock created).
- Phase 0 MCP: PASS (preflight index 2262 nodes / 6713 edges @ `2026-12-29T13:13:34Z`; coverage `lib,test` no recorded issue; active map 31 entries `de07889f...`; baseline outlines parent 21 rows, video_pipeline 6 rows).
- Phase 1 Baseline & Contract: PASS (6-helper table, cross-part call site, 14 public API signatures, F10 list; confirm gate accepted exact reply `Confirm — apply Filter Builders Session 1B.`).
- Phase 3-7 Staging: PASS (staged parent 467 L, part 135 L, video_pipeline 275 L; parent + new part dart-format clean, video_pipeline pre-existing formatter drift left untouched; hashes recorded; staged part signature collapse documented).
- Phase 7.9 Backup & Apply: PASS (`0ai-context-backup-20261229T131850Z` at `eab5df1` created after confirm before apply; parent/part/vp applied).
- Phase 8 (a) Quality Gate: PASS (`flutter analyze --fatal-infos` 0 issues; full `flutter test` 253/253; targeted filter_builders 3/3, ffmpeg 47/47, render_diagnostic 6/6).
- Phase 8 (b) MCP Re-index & Map: PASS (2264 nodes / 6707 edges @ `2026-12-29T13:21:37Z`; coverage 127/127; parent outline 15 rows; part outline 6 rows; video_pipeline 6 rows; 32-entry map `d7d58f...`; old hash validated).
- Phase 8 (c) Docs & Lock: PASS (report 16, STATE, SEED, INDEX synced; active E-NN re-linked; lock released only after checks; final 7 expected files; no commit/push).
- Rollback: not required (no STOP condition hit).
- File hashes (sha256):
  - Parent before: `af0729e1f34ca708808bcfe668a6a226226c772ced57943afa8395de1cb027ca` (24703 B, 608 L); after: `babe5c26a743a2b3d0aca74b98113e70037732d2e3867fb28f7421d2501264c1` (18742 B, 467 L).
  - New part after: `7227fae6cce26cde62257cf6b8ee6543b7aefdb4b9ab5aaceaa88e7f78967662` (5703 B, 135 L).
  - Video pipeline before: `afbe20df477b560167667f0bccafe37de0104266a8ab547b345728e6eb40d815` (9723 B, 275 L); after: `510415c10e05f79f3879873e910ea44209030f3647ca971898c87bd4d56defe4` (9708 B, 275 L).

## Disk Verification (Verbatim Outputs — 19 Post-Apply Checks)

1. **Final `git status --porcelain` (lock absent, exactly 7 expected files)**:
```text
 M 0ai_context/SEED.md
 M 0ai_context/STATE.md
 M 0ai_context/reports/INDEX.md
 M lib/core/services/filter_builders.dart
 M lib/core/services/filter_builders_video_pipeline.dart
?? 0ai_context/reports/16-refactor-filter-builders-1b.md
?? lib/core/services/filter_builders_effects_lut.dart
```

2. **Parent `part` directives** (`Select-String -Path lib/core/services/filter_builders.dart -Pattern "^part "`):
```text
8:part 'filter_builders_video_pipeline.dart';
9:part 'filter_builders_effects_lut.dart';
```

3. **New part first line**:
```text
part of 'filter_builders.dart';
```

4. **Line counts**:
```text
filter_builders.dart: 467
filter_builders_effects_lut.dart: 135
filter_builders_video_pipeline.dart: 275
```
Parent 608 -> 467 (<608, target 467; still >400 for Session 1C); new part 135 (<400); video_pipeline 275 unchanged.

5. **`FilterBuilders._` grep in video_pipeline** (`Select-String -Path lib/core/services/filter_builders_video_pipeline.dart -Pattern "FilterBuilders\._"`):
```text
0 matches
```
Single-line diff only at line 274 (`return _applyLut(graph, lutPath, lutOpacity: lutOpacity);`).

6. **`flutter analyze --fatal-infos`**:
```text
Analyzing nra_video_uniquifier...
No issues found! (ran in 6.6s)
```

7. **Full suite `flutter test --reporter expanded`**:
```text
00:59 +253: All tests passed!
```

8. **Targeted suites**:
```text
flutter test test/filter_builders_test.dart -> 00:00 +3: All tests passed!
flutter test test/ffmpeg_service_test.dart -> 00:00 +47: All tests passed!
flutter test test/render_diagnostic_service_test.dart -> 00:00 +6: All tests passed!
```
F10 log (`filter_builders_test.dart`):
```text
00:00 +0: loading C:/Users/Administrator/Saved Games/_Project/nra_video_uniquifier/test/filter_builders_test.dart
00:00 +0: FilterBuilders - Kanonik Filtergraph Ordering (F10) buildVideoFilter includes all canonical stages
00:00 +1: FilterBuilders - Kanonik Filtergraph Ordering (F10) filter stages appear in deterministic order post-Wave-1
00:00 +2: FilterBuilders - Kanonik Filtergraph Ordering (F10) format=yuv420p is the very last stage
00:00 +3: All tests passed!
```

9. **Empty catch grep** (`catch\s*(?:\([^)]*\))?\s*\{\s*\}` across parent, part, video_pipeline):
```text
filter_builders.dart: 0
filter_builders_effects_lut.dart: 0
filter_builders_video_pipeline.dart: 0
total_empty_catch=0
```

10. **Static subset definitions** (`static ... (_buildEffectSegments|_applyLut|_applyAbsoluteLut|_applyBlendedLut|_stripPixelFormatStage|_buildStageSegment)` in parent; `static` tokens in part):
```text
part_static_tokens=0
parent_static_subset_defs=0 []
```

11. **Helper grep (definition in new part + call sites)**:
```text
_buildEffectSegments | 3 | filter_builders.dart: 178,183 ; filter_builders_effects_lut.dart: 8
_applyLut | 4 | filter_builders.dart: 188,413 ; filter_builders_effects_lut.dart: 34 ; filter_builders_video_pipeline.dart: 274
_applyAbsoluteLut | 3 | filter_builders_effects_lut.dart: 38,43,71
_applyBlendedLut | 2 | filter_builders_effects_lut.dart: 39,57
_stripPixelFormatStage | 2 | filter_builders_effects_lut.dart: 72,82
_buildStageSegment | 3 | filter_builders.dart: 452 ; filter_builders_effects_lut.dart: 17,88
```

12. **Public API signatures / MCP outlines**:
```text
orig_sigs 14 new_sigs 14
sig_diffs 0
orig_names_not_new []
new_names_not_orig []
MCP parent outline: total 15 (baseline 21; 6 private helper rows moved), has_more false
MCP new part outline: total 6 (all top-level Functions), has_more false
MCP video_pipeline outline: total 6 (unchanged), has_more false
```
All 14 public static members remain byte-identical in signature and body; class span `FilterBuilders` 12-467; only helper rows moved from parent outline.

13. **Cross-part single-line diff (`git diff -- lib/core/services/filter_builders_video_pipeline.dart`)**:
```diff
@@ -271,5 +271,5 @@ String _fallbackVideoFilter({
     saturationLevel: saturationLevel,
     sharpeningLevel: sharpeningLevel,
   );
-  return FilterBuilders._applyLut(graph, lutPath, lutOpacity: lutOpacity);
+  return _applyLut(graph, lutPath, lutOpacity: lutOpacity);
 }
```

14. **Parent diff stat / numstat**:
```text
 lib/core/services/filter_builders.dart | 143 +--------------------------------
 1 file changed, 1 insertion(+), 142 deletions(-)
1	142	lib/core/services/filter_builders.dart
1	1	lib/core/services/filter_builders_video_pipeline.dart
```

15. **MCP post-apply index / coverage / detect_changes**:
```text
index_repository: 2264 nodes / 6707 edges (preflight 2262 / 6713 @ 2026-12-29T13:13:34Z)
index_status: status=ready, indexed_at=2026-12-29T13:21:37Z, nodes=2264, edges=6707, parse_partial=7, skipped=0, parse_unusable=0
check_index_coverage: lib/test -> no_recorded_issue; ignored_files 127/127; hash_records_complete true; generation_matches true; coverage_version 9
detect_changes: changed_total=5 pre-doc-sync (lock, report 16, parent, part, video_pipeline); merge_base=eab5df19ea38eedd3049e008fa4d22e1e4db649c; impacted_total=0
detect_changes final post-sync: changed_total=7 (SEED, STATE, INDEX, parent, video_pipeline, new part, report 16; lock absent); impacted_total=0
```

16. **Evidence map rebuild (32 entries)**:
```text
old_hash de07889f817357b864c3ea3d6bbb90670163f5d65051e103e9be4be5b6ce1f4f
old_matches True
old_count 31
new_hash d7d58fbc30294c3250eb5141d03326d6427e8eec56fcfd3be9f4d5ece5112dfc
new_count 32
```
New E-12 = `get_file_outline(lib/core/services/filter_builders_effects_lut.dart, limit=200)`; old E-12..E-31 -> E-13..E-32; active SEED/STATE/report 16/INDEX re-linked; historical reports untouched.

17. **Backup branch created after confirm before apply**:
```text
backup_branch=0ai-context-backup-20261229T131850Z
backup_head=eab5df19ea38eedd3049e008fa4d22e1e4db649c
```

18. **Encoding and line endings**:
```text
filter_builders.dart: bytes=18742 bom=False lf=467 crlf=0
filter_builders_effects_lut.dart: bytes=5703 bom=False lf=135 crlf=0
filter_builders_video_pipeline.dart: bytes=9708 bom=False lf=275 crlf=0
```
All three source files LF-only, no BOM, no CRLF.

19. **Lock released after checks + docs hygiene + no commit/push**:
```text
Test-Path 0ai_context/.lock -> False
SEED.md lines < 600; §6 <= 40 lines; markers balanced
STATE.md/SEED.md/INDEX.md/report 16 LF-only, no BOM, no four-backtick fences
HEAD remains eab5df19ea38eedd3049e008fa4d22e1e4db649c on development; no commit/push
```

## Merge Diff
- `lib/core/services/filter_builders.dart`: added `part 'filter_builders_effects_lut.dart';` at line 9 (1 insertion); deleted the 6 helper blocks (baseline lines 211-303 + 450-498, including doc comments and separator blanks = 142 deletions); 608 -> 467 lines. Public `buildVideoFilter`/`buildPreviewFilterChain` bodies and all 14 public static signatures untouched.
- `lib/core/services/filter_builders_effects_lut.dart` (new, 135 lines): line 1 `part of 'filter_builders.dart';`; 6 top-level private functions (`_buildEffectSegments` line 8, `_applyLut` 34, `_applyAbsoluteLut` 43, `_applyBlendedLut` 57, `_stripPixelFormatStage` 82, `_buildStageSegment` 88); LF/no BOM; 0 static tokens; logic verbatim with formatting-collapsed LUT signatures only.
- `lib/core/services/filter_builders_video_pipeline.dart`: line 274 `FilterBuilders._applyLut(` -> `_applyLut(` only; 275 lines preserved; 1 insertion / 1 deletion.
- `0ai_context/SEED.md`: frontmatter map/date/parent report; §0 map note; active E-NN re-linked (new E-12, old E-12..E-31 -> E-13..E-32); §1/§3/§4/§5/§6/§7 counts + filter_builders part rows (parent 467 L, effects part 135 L, video_pipeline 275 L, 104 Dart files); §9 32-entry map table.
- `0ai_context/STATE.md`: frontmatter map/date/parent report; snapshot/wave status; git HEAD/working tree/backup branch; MCP index/coverage/outlines/detect_changes/map; module health, hygiene + cleanup log; TODO Session 1B done / 1C pending.
- `0ai_context/reports/INDEX.md`: row 16 added; frontmatter map/date/parent report synced.
- `0ai_context/reports/16-refactor-filter-builders-1b.md`: this report (new).
- Untouched: all out-of-scope source/test/config/docs/deps; `0ai_context/.lock` removed; no commit/push.

## Self-Check
- [x] 7/7 mandatory skills loaded (`senior-architect`, `clean-code`, `systematic-debugging`, `senior-qa`, `ponytail`, `flutter-expert`, `performance`)
- [x] Confirm gate waited for exact `Confirm — apply Filter Builders Session 1B.` before apply
- [x] Preconditions verified: report 16 slot reserved 0 bytes; baseline HEAD/branch captured; backup branch created after confirm before apply (`0ai-context-backup-20261229T131850Z` at `eab5df1`)
- [x] MCP preflight + post-apply full re-index/index_status/coverage/outlines/entity search/trace
- [x] Evidence map rebuilt to 32 entries `d7d58f...`; old 31-entry `de07889f...` validated; active E-NN re-linked (new E-12, old E-12..E-31 -> E-13..E-32)
- [x] Parent `lib/core/services/filter_builders.dart` modified `M`, 608 -> 467 lines, `part` directive present; 14 public signatures/API intact
- [x] New part `lib/core/services/filter_builders_effects_lut.dart` 135 lines (<400), first line `part of 'filter_builders.dart';`, 6 top-level helpers; `video_pipeline` 275 lines with single-line diff at 274 and 0 `FilterBuilders._` matches
- [x] Helper def+call grep verified; 0 static subset defs; 0 empty catch; no debugPrint/catch/redactException removal; 4 dead-code flags preserved
- [x] `flutter analyze --fatal-infos` 0 issues; `flutter test` 253/253; filter_builders 3/3; ffmpeg 47/47; render_diagnostic 6/6
- [x] Report 16 written with verbatim 19-check outputs; STATE/SEED/INDEX synced; docs LF/no BOM/no four-backtick fences; SEED <600 lines, §6 <=40 lines, markers balanced
- [x] Lock released only after all checks passed (`Test-Path 0ai_context/.lock` -> False); final git status exactly 7 expected files; no commit/push

## MCP Evidence Appendix
| Tool | Query (canonical args) | Result count / evidence |
|---|---|---|
| `check_index_coverage` (E-01) | `paths=[lib,test], diagnostics=full, format=json` | 2 paths `no_recorded_issue`; ignored_files 127/127; hash_records_complete true; generation_matches true; coverage_version 9 |
| `detect_changes` (E-02) | `base_branch=HEAD, scope=files, format=json, limit=30` | post-apply pre-doc-sync changed_total 5 (lock, report 16, parent, part, video_pipeline); final post-sync changed_total 7 (SEED, STATE, INDEX, parent, video_pipeline, new part, report 16; lock absent); merge_base `eab5df1...`; impacted_total 0 |
| `get_file_outline` (E-11) | `file_path=lib/core/services/filter_builders.dart, limit=200` | baseline 21 rows -> post-apply **15 rows** (`total 15`, `has_more false`; class 12-467 + 14 public Methods) |
| `get_file_outline` (E-12) | `file_path=lib/core/services/filter_builders_effects_lut.dart, limit=200` | post-apply **6 rows** (`total 6`, `has_more false`; 6 top-level Functions) |
| `get_file_outline` (E-13) | `file_path=lib/core/services/filter_builders_video_pipeline.dart, limit=200` | 6 rows unchanged (`total 6`, `has_more false`; 6 top-level Functions) |
| `index_repository` (E-22) | `mode=full, repo_path=<repo>` | preflight 2262 nodes / 6713 edges @ `2026-12-29T13:13:34Z`; post-apply **2264 nodes / 6707 edges** @ `2026-12-29T13:21:37Z`; parse_partial 7, skipped 0, parse_unusable 0 |
| `index_status` (E-23) | `diagnostics=summary, format=json` | status `ready`, 2264 nodes / 6707 edges @ `2026-12-29T13:21:37Z` |
| `search_graph` (E-31) | 15 key entity names regex | 15 rows; `FilterBuilders` 12-467 in=8; `SettingsService` 55, `UniquifierProvider` 38, `TargetResolution` 28, `UpscaleEngine` 26, `UnifiedVisualEffect` 25 |
| `trace_path` (E-32) | `function_name=processVideo, limit=60` | 38 callees, 0 callers |
| Evidence map rebuild | sorted canonical `{tool,args}` JSON array sha256 | old hash `de07889f...` validated (`old_matches True`, `old_count 31`); new hash `d7d58fbc30294c3250eb5141d03326d6427e8eec56fcfd3be9f4d5ece5112dfc` (`new_count 32`); new E-12 = effects part outline; old E-12..E-31 -> E-13..E-32 |
