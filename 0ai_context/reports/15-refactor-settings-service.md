---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: UPDATE
mode_last_update: UPDATE
generated_at: 2026-12-29T12:55:00Z
evidence_map_version: de07889f817357b864c3ea3d6bbb90670163f5d65051e103e9be4be5b6ce1f4f
parent_report: reports/14-refactor-filter-builders-1a.md
---

# Settings Service Session 1 — Persistence & Scalar Preference Helper Extraction from `settings_service.dart`

## Skills Loaded
- `senior-architect` (mandatory)
- `clean-code` (mandatory)
- `systematic-debugging` (mandatory)
- `senior-qa` (mandatory)
- `ponytail` (mandatory)
- `flutter-expert` (mandatory stack)
- `performance` (mandatory)

## MCP Evidence
- Pre-edit baseline `index_repository(mode=full)`: 2217 nodes / 6582 edges, status `ready`, `indexed_at` `2026-12-29T12:39:50Z`, parse_partial 7, skipped 0, parse_unusable 0; coverage `lib,test` = `no_recorded_issue`, ignored_files 120/120; `detect_changes` pre-edit `changed_total 2` (lock + report 15 setup only); `get_file_outline(lib/core/services/settings_service.dart, limit=200)` = 90 rows; `TargetResolution.scaleFilter` grep = 1 match at `settings_service.dart:81`.
- Post-apply `index_repository(mode=full)` (E-21): **2246 nodes / 6662 edges**, `indexed_at` `2026-12-29T12:52:14Z`, parse_partial 7, skipped 0, parse_unusable 0, not_indexed files_count 125 (ignored by design).
- Post-apply `index_status` (E-22): status `ready`, 2246 nodes / 6662 edges @ `2026-12-29T12:52:14Z`.
- Post-apply `check_index_coverage` (E-01): paths `lib`,`test` -> `status: no_recorded_issue`; `ignored_files 125/125`, `hash_records_complete true`, `generation_matches true`, `coverage_version 9`, generation `2026-12-29T12:52:14Z`.
- Post-apply `get_file_outline(lib/core/services/settings_service.dart, limit=200)` (E-15): **88 rows** (`total 88`, `has_more false`; baseline 90 rows; 2 private helper rows moved to part as top-level Functions; class line range 104-387).
- Post-apply `get_file_outline(lib/core/services/settings_service_persistence.dart, limit=200)` (E-16): **29 rows** (`total 29`, `has_more false`; all top-level `Function` nodes, no static methods).
- Evidence map rebuilt: **new `evidence_map_version` `de07889f817357b864c3ea3d6bbb90670163f5d65051e103e9be4be5b6ce1f4f` (31 entries)**. Old 30-entry hash `37ce4def60c470abded565e969da8346442c56e5046b96da49e27db0d24ad931` validated (`old_matches True`, `old_count 30`). New part outline query sorts in as **E-16** between `settings_service.dart` (E-15) and `user_interest_service.dart`; old **E-16..E-30 -> E-17..E-31**. Active SEED/STATE/report 15/INDEX re-linked; historical reports keep their historical map versions.
- Post-apply active entity search (E-30): 15 entities returned; `SettingsService` 55 in-refs, `TargetResolution` 28, `UpscaleEngine` 26, `FfmpegService` 14, `FilterBuilders` 8; `trace_path(processVideo)` (E-31) 38 callees / 0 callers.

## Mode & Plan
- **Mode**: UPDATE (apply confirmed via exact reply `Confirm — apply Settings Service Session 1`).
- **Goal**: Session 1 of settings-service refactor — extract one cohesive persistence/scalar-pref subset from `lib/core/services/settings_service.dart` into new part `lib/core/services/settings_service_persistence.dart` via `part`/`part of`; zero behavior change, zero public API change; parent <400 lines (target ~383-387), part <400 lines.
- **Critical design disclosure**: `SettingsService` contained only **4 lines of true private helpers** (`_getBool` 140-141, `_setBool` 143-144, 18 call sites each). Moving only private helpers would leave parent ~507 lines (>400). To satisfy the hard parent <400 constraint while preserving every public static signature and enum/API outline, **27 public static method bodies** (scalar prefs, custom presets, LUT, output path, temp cache) were moved verbatim into top-level private implementation functions in the part file, leaving **identical public static forwarding wrappers** in class `SettingsService` (same names, parameter lists, return types, async behavior). Plus both original private helper definitions moved to part as top-level functions. Total: **29 top-level functions** in part (27 forwarding-wrapped public bodies + 2 private helpers). This was disclosed at the confirm gate before apply.
- **Backup branch**: `0ai-context-backup-20261229T124630Z` created at HEAD `174a252a80fd230556f68e890ebe715f4de440b9` after confirm and before apply. No commit/push.
- **Out of scope (untouched)**: `ffmpeg_service*.dart`, `filter_builders*.dart`, `modifiers_card.dart`, `render_diagnostic_service.dart`, `variation_generator.dart`, `path_redactor.dart`, `uniquifier_provider.dart`, `history_service.dart`, tests, `.gitattributes`, `.gitignore`, README/AGENTS/SKILLS, ADR, dependencies.

## Baseline Section — Exact Spans & Subset (verified via MCP outline + `path:line`)

| Helper | Kind (baseline) | Complexity | Start-End | Lines | fan_in grep (lib / test) | Test coverage | Session target |
|---|---|---|---:|---:|---|---|---|
| `_getBool` | private static method | Low async | 140-141 | 2 | 19 / 0 (18 calls) | indirect all bool prefs (`settings_service_test` 15) | def moved to part top-level; calls unchanged |
| `_setBool` | private static method | Low async | 143-144 | 2 | 19 / 0 (18 calls) | indirect all bool prefs | def moved to part top-level; calls unchanged |
| `getSharpeningLevel` | public static method | Low async | 240-243 | 4 | 2 / 1 | `sprint_65_engine_optimization_test` | body -> part, wrapper kept |
| `setSharpeningLevel` | public static method | Low async | 245-248 | 4 | 6 / 3 | `sprint_65_engine_optimization_test` | body -> part, wrapper kept |
| `getSaturationLevel` | public static method | Low async | 250-253 | 4 | 2 / 1 | `sprint_65_engine_optimization_test` | body -> part, wrapper kept |
| `setSaturationLevel` | public static method | Low async | 255-258 | 4 | 6 / 3 | `sprint_65_engine_optimization_test` | body -> part, wrapper kept |
| `getRotateAngle` | public static method | Low async | 260-263 | 4 | 2 / 0 | indirect provider suite | body -> part, wrapper kept |
| `setRotateAngle` | public static method | Low async | 265-268 | 4 | 6 / 0 | indirect provider suite | body -> part, wrapper kept |
| `getTargetFps` | public static method | Low async | 270-273 | 4 | 2 / 3 | `settings_service_test` | body -> part, wrapper kept |
| `setTargetFps` | public static method | Low async | 275-278 | 4 | 8 / 3 | `settings_service_test`, `widget_test` | body -> part, wrapper kept |
| `getAppLanguageCode` | public static method | Low async | 280-283 | 4 | 4 / 2 | `locale_provider_test` | body -> part, wrapper kept |
| `setAppLanguageCode` | public static method | Low async | 285-288 | 4 | 2 / 0 | indirect locale suite | body -> part, wrapper kept |
| `getThemeMode` | public static method | Low async | 290-293 | 4 | 2 / 0 | indirect theme suite | body -> part, wrapper kept |
| `setThemeMode` | public static method | Low async | 295-298 | 4 | 6 / 0 | indirect theme suite | body -> part, wrapper kept |
| `getCanvasScalePercent` | public static method | Low async | 342-345 | 4 | 2 / 2 | `settings_service_test` | body -> part, wrapper kept |
| `setCanvasScalePercent` | public static method | Low async | 347-350 | 4 | 8 / 3 | `settings_service_test`, `hardware_resilience_and_persistence_test`, `uniquifier_provider_test` | body -> part, wrapper kept |
| `getDefaultPreset` | public static method | Low async | 365-368 | 4 | 1 / 2 | `settings_service_test` | body -> part, wrapper kept |
| `setDefaultPreset` | public static method | Low async | 370-373 | 4 | 2 / 1 | `settings_service_test` | body -> part, wrapper kept |
| `getCustomPresets` | public static method | Medium (JSON/catch) | 375-393 | 19 | 6 / 0 | indirect provider/preset suite | body -> part, wrapper kept |
| `saveCustomPreset` | public static method | Medium (JSON/catch) | 395-415 | 21 | 3 / 0 | indirect provider/preset suite | body -> part, wrapper kept |
| `deleteCustomPreset` | public static method | Medium (JSON/catch) | 417-428 | 12 | 2 / 0 | indirect provider/preset suite | body -> part, wrapper kept |
| `getLutName` | public static method | Low async | 430-433 | 4 | 2 / 0 | indirect LUT suite | body -> part, wrapper kept |
| `setLutName` | public static method | Low async | 435-438 | 4 | 2 / 0 | indirect LUT suite | body -> part, wrapper kept |
| `getLutOpacity` | public static method | Low async | 440-443 | 4 | 2 / 0 | indirect LUT suite | body -> part, wrapper kept |
| `setLutOpacity` | public static method | Low async | 445-448 | 4 | 4 / 0 | indirect LUT suite | body -> part, wrapper kept |
| `getCustomOutputPath` | public static method | Low async | 450-453 | 4 | 3 / 2 | `settings_service_test` | body -> part, wrapper kept |
| `setCustomOutputPath` | public static method | Low async | 455-458 | 4 | 3 / 1 | `settings_service_test` | body -> part, wrapper kept |
| `getTempCacheSize` | public static method | Medium (fs/catch) | 461-481 | 21 | 3 / 2 | `settings_service_test` | body -> part, wrapper kept |
| `purgeTempCache` | public static method | Medium-High (fs/nested catch) | 484-512 | 29 | 5 / 2 | `settings_service_test` | body -> part, wrapper kept |

Subset total: **194 original code lines** (190 public method lines + 4 private helper lines) moved to 29 top-level functions (27 public bodies + 2 private helpers). Moved bodies qualify 25 `SettingsService.key*` accesses in part; internal `getCustomPresets()` calls in `saveCustomPreset`/`deleteCustomPreset` now call `_getCustomPresets()`; all `debugPrint`/catch text preserved; 0 new empty catch. Parent also reflows 11 originally one-line bool forwarding wrappers into 2 lines each (signature and behavior unchanged) so helper call sites sit on continuation lines.

### Public API Outline (baseline 90 MCP rows; post-apply 88 parent rows + 29 part Function rows)
- **Enums (parent, untouched, byte-identical block):** `VideoCodec` baseline 8-28 -> post 10-30 (`h264` 11, `h265` 12, `fromString` 19); `UpscaleEngine` baseline 30-60 -> post 32-62 (`lanczos` 33-37, `neuralAi` 38-42, `fromString` 50); `TargetResolution` baseline 62-100 -> post 64-102 (`r1080p` 65, `r2k` 66, `r4k` 67, `scaleFilter` 81 -> post **83**, `fromString` 89). Python comparison: `enum_block_equal True` (original lines 8-100 == new lines 10-102).
- **Class `SettingsService`** baseline 102-513 -> post 104-387. Static keys/notifiers unchanged. Only private rows removed from parent outline: `_getBool` and `_setBool` (now top-level Functions in part, E-16). All **73 public static methods** and 3 enum `fromString` methods preserved: signature extraction `orig_sigs 76`, `new_sigs 76`, `sig_diffs 0`, `orig_names_not_new []`, `new_names_not_orig []`.
- **Public static method contract:** enum prefs `get/setVideoCodec`, `get/setUpscaleResolution`, `get/setUpscaleEngine`; bool pair slots notification/background/removeMetadata/modifyVisuals/modifyAudio/upscale1080p/blurredCanvas/muteOriginalAudio/thermalThrottle/enhanceAndDenoise/deepAntiFingerprint/horizontalFlip/aggressiveAudio/autoTrim/microTrim/dynamicZoom/microOverlay/frameSkip/chromaShift; scalar pairs sharpening/saturation/rotate/targetFps/appLanguageCode/themeMode/canvasScalePercent/hardwareAcceleration/defaultPreset; presets `getCustomPresets`, `saveCustomPreset`, `deleteCustomPreset`; LUT `get/setLutName`, `get/setLutOpacity`; output path `get/setCustomOutputPath`; cache `getTempCacheSize`, `purgeTempCache`. All remain `SettingsService.<name>` with identical signatures via original full bodies (46 methods) or forwarding wrappers (27 methods). Part has 29 MCP top-level `Function` rows.
- **Baseline test counts:** `test/settings_service_test.dart` 15 tests; `test/ffmpeg_service_test.dart` 47; `test/uniquifier_provider_test.dart` 21; `test/hardware_resilience_and_persistence_test.dart` 4; full suite 253.

### Dead-Code Preservation Plan
`TargetResolution.scaleFilter` was at baseline `settings_service.dart:81-85` (pre-apply grep `scaleFilter` = **1 match** at line 81). The entire enum block is excluded from the subset; after adding the `part` directive + blank line at parent lines 7-8 the enum shifts by +2 and `scaleFilter` is at parent **line 83** (`part` has 0 matches). Other 3 dead-code flags (`UserInterestService.flushQueue`, `UserNewsBookmarkService.isBookmarkedSync`, Linux `my_application_init`) are untouched (out-of-scope files unmodified). No dead-code deletion/rename.

### Split Decision Calculation
- Parent baseline 513 lines; target <400 (<=399) requires net reduction >=114. `part 'settings_service_persistence.dart';` + blank line adds 2 lines -> need >=116 lines removed.
- True private helpers alone = 4 lines (insufficient; parent ~507 L). Disclosed design move: 27 public method bodies + 2 private helpers = 194 code lines extracted, leaving forwarding wrappers in parent.
- `194 <= 300` -> **single-session allowed; no split**. Final actual: parent **387** (<400, 16-line margin), part **224** (<400); diff stat: 78 insertions / 204 deletions (net -126 parent lines). `static_subset_defs=0`; helper def/call grep verified for all 29 functions.

## Plan Table (executed after confirm)

| Step | Action | Result |
|---|---|---|
| Phase -1 | Baseline + lock + report 15 slot reserved | PASS (HEAD `174a252`, branch `development`, clean tree before setup; report 15 0 bytes; lock created) |
| Phase 0 | MCP index/coverage/outlines + evidence map validation | PASS (2217/6582 @ `2026-12-29T12:39:50Z`; outline 90; old map hash `37ce4def...` validated) |
| Phase 1 | Baseline table + Public API outline + dead-code plan + split decision | PASS (confirmed via exact user confirm gate before apply) |
| Phase 2 | Hygiene / static checks staged pre-apply | PASS (staged files LF/no BOM; 0 empty catch; scaleFilter retained) |
| Phase 3-7 | Staging + diff verification (then final expanded subset) | PASS (first staged 383/184 then superseded by final 387/224 after splitting wrapper static helper calls) |
| Phase 7.9 | Backup branch at HEAD, apply staged files | PASS (`0ai-context-backup-20261229T124630Z`; applied final staged parent/part) |
| Phase 8 (a) | `flutter analyze --fatal-infos`; full + targeted tests | PASS (0 issues; 253/253; settings 15/15; ffmpeg 47/47; provider 21/21; hardware 4/4) |
| Phase 8 (b) | MCP full re-index, coverage, outlines, detect_changes; rebuild map + re-link E-NN | PASS (2246/6662 @ `2026-12-29T12:52:14Z`; parent 88 rows; part 29 rows; 31-entry map `de07889f...`) |
| Phase 8 (c) | Populate report 15; sync STATE/SEED/INDEX; release lock; final git status | PASS (lock removed after checks; final 6 expected files; no commit/push) |

## Phase Results
- Phase -1 Baseline: PASS (HEAD `174a252a80fd230556f68e890ebe715f4de440b9`, branch `development`; pre-setup clean; report 15 absent before setup).
- Phase 0 MCP: PASS (pre-edit 2217 nodes / 6582 edges @ `2026-12-29T12:39:50Z`; coverage 120/120; outline 90 rows; active map 30 entries `37ce4def...`).
- Phase 1 Baseline & Contract: PASS (29-row table, public API contract, dead-code preservation, split decision; confirmed).
- Phase 3-7 Staging: PASS (final staged parent 387 L, part 224 L; LF/no BOM; 0 empty catch; 25 `SettingsService.` qualifiers; 29 top-level functions).
- Phase 7.9 Apply: PASS (backup `0ai-context-backup-20261229T124630Z` at `174a252`; parent 513 -> 387 L; part created 224 L; diff 78 insertions / 204 deletions).
- Phase 8 MCP & Map: PASS (2246 nodes / 6662 edges @ `2026-12-29T12:52:14Z`; coverage 125/125; parent outline 88 rows; part 29 rows; 31-entry map `de07889f817357b864c3ea3d6bbb90670163f5d65051e103e9be4be5b6ce1f4f`; old 30-entry `37ce4def...` validated).
- Phase 8 Quality Gate: PASS (`flutter analyze --fatal-infos` 0 issues; `flutter test` 253/253; settings 15/15; ffmpeg 47/47; provider 21/21; hardware 4/4).
- Phase 8 Docs Sync: PASS (report 15, STATE, SEED, INDEX updated; active E-NN re-linked old E-16..E-30 -> E-17..E-31 with new E-16; lock released; final git status 6 files).
- Rollback: not required (no STOP condition hit).

## Disk Verification (Verbatim Outputs — 19 Post-Apply Checks)

1. **Line counts + non-zero diff stat** (`parent=387`, `part=224`; target parent <400, part <400):
```text
settings_service.dart                                     387
settings_service_persistence.dart                         224
 lib/core/services/settings_service.dart | 282 +++++++++-----------------------
 1 file changed, 78 insertions(+), 204 deletions(-)
```

2. **`part` directive in parent + first line of part**:
```text
part_directive=8:part 'settings_service_persistence.dart';
part_first_line=part of 'settings_service.dart';
```

3. **Dead-code `scaleFilter` grep** (`Select-String -Path lib/core/services/settings_service*.dart -Pattern "scaleFilter"`):
```text
settings_service.dart:83:String scaleFilter({bool isPortrait = false}) {
part matches=0
```
Parent ≥1 match, part 0 matches (preserved dead-code flag; only line shifted 81 -> 83).

4. **Empty catch grep** (`catch\s*\([^)]*\)\s*\{\s*\}` across both files): `0` matches.

5. **`flutter analyze --fatal-infos`**:
```text
Analyzing nra_video_uniquifier...                               
No issues found! (ran in 5.3s)
```

6. **Full suite `flutter test --reporter expanded`**:
```text
00:54 +253: All tests passed!
```

7. **`flutter test test/settings_service_test.dart --reporter expanded`**:
```text
00:00 +14: SettingsService - SharedPreferences persistence UpscaleEngine enum parsing and persistence
00:00 +15: All tests passed!
```

8. **Targeted suites**:
```text
flutter test test/ffmpeg_service_test.dart -> 00:00 +47: All tests passed!
flutter test test/uniquifier_provider_test.dart -> 00:00 +21: All tests passed!
flutter test test/hardware_resilience_and_persistence_test.dart -> 00:00 +4: All tests passed!
```

9. **Helper grep (def in part + call site in parent wrapper; `_getBool`/`_setBool` 18 callsites preserved)**:
```text
_getBool | 19 | settings_service.dart:163,168,207,212,217,222,227,232,237,278,283,288,293,298,306,311,316,321; settings_service_persistence.dart:3
_setBool | 19 | settings_service.dart:165,170,209,214,219,224,229,234,239,280,285,290,295,300,308,313,318,323; settings_service_persistence.dart:6
_getSharpeningLevel | 2 | settings_service.dart:242, settings_service_persistence.dart:9
_setSharpeningLevel | 2 | settings_service.dart:245, settings_service_persistence.dart:14
_getSaturationLevel | 2 | settings_service.dart:248, settings_service_persistence.dart:19
_setSaturationLevel | 2 | settings_service.dart:251, settings_service_persistence.dart:24
_getRotateAngle | 2 | settings_service.dart:254, settings_service_persistence.dart:29
_setRotateAngle | 2 | settings_service.dart:257, settings_service_persistence.dart:34
_getTargetFps | 2 | settings_service.dart:260, settings_service_persistence.dart:39
_setTargetFps | 2 | settings_service.dart:263, settings_service_persistence.dart:44
_getAppLanguageCode | 2 | settings_service.dart:266, settings_service_persistence.dart:49
_setAppLanguageCode | 2 | settings_service.dart:269, settings_service_persistence.dart:54
_getThemeMode | 2 | settings_service.dart:272, settings_service_persistence.dart:59
_setThemeMode | 2 | settings_service.dart:275, settings_service_persistence.dart:64
_getCanvasScalePercent | 2 | settings_service.dart:326, settings_service_persistence.dart:69
_setCanvasScalePercent | 2 | settings_service.dart:329, settings_service_persistence.dart:74
_getDefaultPreset | 2 | settings_service.dart:345, settings_service_persistence.dart:79
_setDefaultPreset | 2 | settings_service.dart:348, settings_service_persistence.dart:84
_getCustomPresets | 4 | settings_service.dart:351, settings_service_persistence.dart:89,115,134
_saveCustomPreset | 2 | settings_service.dart:357, settings_service_persistence.dart:109
_deleteCustomPreset | 2 | settings_service.dart:360, settings_service_persistence.dart:131
_getLutName | 2 | settings_service.dart:363, settings_service_persistence.dart:144
_setLutName | 2 | settings_service.dart:366, settings_service_persistence.dart:149
_getLutOpacity | 2 | settings_service.dart:369, settings_service_persistence.dart:154
_setLutOpacity | 2 | settings_service.dart:372, settings_service_persistence.dart:159
_getCustomOutputPath | 2 | settings_service.dart:375, settings_service_persistence.dart:164
_setCustomOutputPath | 2 | settings_service.dart:378, settings_service_persistence.dart:169
_getTempCacheSize | 2 | settings_service.dart:382, settings_service_persistence.dart:174
_purgeTempCache | 2 | settings_service.dart:386, settings_service_persistence.dart:196
_getBool_callsites=18
_setBool_callsites=18
```
All 29 functions have 1 definition in part and ≥1 wrapper call in parent; `_getCustomPresets` has 2 additional internal calls in `_saveCustomPreset`/`_deleteCustomPreset` (4 total).

10. **Public API outline / signatures**:
```text
enum_block_equal True
orig_sigs 76 new_sigs 76
sig_diffs 0
orig_names_not_new []
new_names_not_orig []
MCP parent outline: total 88 (baseline 90; 2 private helpers now part Functions), has_more false
MCP part outline: total 29, all Function rows, has_more false
VideoCodec 10-30; UpscaleEngine 32-62; TargetResolution 64-102 (scaleFilter 83); SettingsService 104-387
```
All 73 public static method signatures + 3 enum definitions intact; only spans shifted and the 2 private helper method rows moved to top-level Functions in part.

11. **Evidence map rebuild (31 entries)**:
```text
old_hash 37ce4def60c470abded565e969da8346442c56e5046b96da49e27db0d24ad931
old_matches True
old_count 30
new_hash de07889f817357b864c3ea3d6bbb90670163f5d65051e103e9be4be5b6ce1f4f
new_count 31
```
New E-16 = `get_file_outline(lib/core/services/settings_service_persistence.dart)`; old E-16..E-30 -> E-17..E-31; active SEED/STATE/report 15/INDEX re-linked.

12. **Backup branch created after confirm**:
```text
backup_branch=0ai-context-backup-20261229T124630Z
backup_head=174a252a80fd230556f68e890ebe715f4de440b9
```

13. **Lock released + final `git status --porcelain`**:
```text
Test-Path 0ai_context/.lock -> False
 M 0ai_context/SEED.md
 M 0ai_context/STATE.md
 M 0ai_context/reports/INDEX.md
 M lib/core/services/settings_service.dart
?? 0ai_context/reports/15-refactor-settings-service.md
?? lib/core/services/settings_service_persistence.dart
```
Exactly 6 expected files; no `.lock`.

14. **Self-check**: all items `[x]` below only after checks passed.

15. **No commit/push performed**; HEAD remains `174a252a80fd230556f68e890ebe715f4de440b9` on `development`.

16. **Parent diff stat exact**:
```text
 lib/core/services/settings_service.dart | 282 +++++++++-----------------------
 1 file changed, 78 insertions(+), 204 deletions(-)
```

17. **Part file function definitions / static subset check**:
```text
static_subset_defs=0 (no moved implementation left as `static` in parent; all 29 top-level Functions in part per E-16)
```

18. **Encoding and line endings**:
```text
settings_service.dart: bytes=13232 bom=False lf=387 crlf=0
settings_service_persistence.dart: bytes=7335 bom=False lf=224 crlf=0
```

19. **Docs hygiene / scope**: SEED <600 lines, §6 <=40 lines, markers balanced; STATE/report 15/INDEX synced; all touched md LF/no BOM/no four-backtick fences; final status contains only parent, new part, SEED, STATE, INDEX, report 15 (no out-of-scope files); no `.lock`.

## Merge Diff Summary
- `lib/core/services/settings_service.dart`: added blank line + `part 'settings_service_persistence.dart';` after relative import (2 lines at 7-8); removed 2 private helper methods (`_getBool`/`_setBool` lines 140-145 block) and replaced bodies of 27 public static methods with identical-signature forwarding wrappers calling top-level private implementations in part; reflowed 11 one-line bool wrappers to 2 lines. Net 513 -> 387 lines (78 insertions / 204 deletions). Enums/keys/notifiers/other public methods untouched.
- `lib/core/services/settings_service_persistence.dart` (new, 224 lines): first line `part of 'settings_service.dart';`; 29 top-level private functions (27 moved public method bodies + `_getBool`/`_setBool`); 25 `SettingsService.key*` qualifiers; internal preset calls `_getCustomPresets()`; verbatim logic, `debugPrint`/catch text preserved, 0 empty catch; LF/no BOM.
- `0ai_context/SEED.md`: frontmatter map/date/parent report; §0 map note; active E-NN shift E-16..E-30 -> E-17..E-31 + new E-16; §1/§3/§5/§6/§7 line refs + settings part row + counts; §9 31-entry map table.
- `0ai_context/STATE.md`: frontmatter map/date/parent report; snapshot/wave status; git backup branch + working tree; MCP index/coverage/outlines/map/detect_changes; module health + hygiene + cleanup log.
- `0ai_context/reports/INDEX.md`: row 15 added; frontmatter map/date/parent report synced.
- `0ai_context/reports/15-refactor-settings-service.md`: this report (new).
- Untouched: all out-of-scope source/test/config/docs/deps; no commit/push.

## Self-Check
- [x] 7/7 mandatory skills loaded (`senior-architect`, `clean-code`, `systematic-debugging`, `senior-qa`, `ponytail`, `flutter-expert`, `performance`)
- [x] Confirm gate waited for exact `Confirm — apply Settings Service Session 1` before apply
- [x] Preconditions verified: report 15 slot reserved 0 bytes; baseline HEAD/branch captured
- [x] Backup branch created after confirm before apply (`0ai-context-backup-20261229T124630Z` at `174a252`)
- [x] MCP pre-edit index/coverage/outline + post-apply full re-index/index_status/coverage/outlines/entity search/trace
- [x] Evidence map rebuilt to 31 entries `de07889f...`; old 30-entry `37ce4def...` validated; active E-NN re-linked (old E-16..E-30 -> E-17..E-31, new E-16)
- [x] Parent `lib/core/services/settings_service.dart` modified (`M`), 513 -> 387 lines (<400); `part` directive present
- [x] New part `lib/core/services/settings_service_persistence.dart` 224 lines (<400), first line `part of 'settings_service.dart';`
- [x] 29 top-level functions moved (27 public bodies + 2 private helpers); forwarding signatures/API intact; 25 qualifiers; 0 static subset defs; helper grep verified
- [x] `TargetResolution.scaleFilter` preserved at parent line 83 (1 parent match, 0 part); enum block byte-identical; 0 empty catch; 0 new debugPrint/catch removal
- [x] `flutter analyze --fatal-infos` 0 issues
- [x] `flutter test` 253/253; `settings_service_test.dart` 15/15; `ffmpeg_service_test.dart` 47/47; `uniquifier_provider_test.dart` 21/21; `hardware_resilience_and_persistence_test.dart` 4/4
- [x] Public API signatures identical (76/76, 0 diffs); parent outline 88 rows + part 29 Function rows
- [x] Report 15 written with verbatim outputs; STATE/SEED/INDEX synced; docs LF/no BOM/markers balanced
- [x] Lock released only after checks (`Test-Path 0ai_context/.lock` -> False); final git status exactly 6 expected files
- [x] No commit/push; no out-of-scope files touched

## MCP Evidence Appendix
| Tool | Query (canonical args) | Result count / evidence |
|---|---|---|
| `index_repository` (E-21) | `mode=full, repo_path=<repo>` | pre-edit 2217 nodes / 6582 edges @ `2026-12-29T12:39:50Z`; post-apply **2246 nodes / 6662 edges** @ `2026-12-29T12:52:14Z`; parse_partial 7, skipped 0, parse_unusable 0 |
| `index_status` (E-22) | `diagnostics=summary, format=json` | status `ready`, 2246 nodes / 6662 edges @ `2026-12-29T12:52:14Z` |
| `check_index_coverage` (E-01) | `paths=[lib,test], diagnostics=full, format=json` | 2 paths `no_recorded_issue`; ignored_files 125/125; hash_records_complete true; generation_matches true; coverage_version 9 |
| `detect_changes` (E-02) | `base_branch=HEAD, scope=files, format=json, limit=30` | pre-edit `changed_total 2`; post-apply pre-doc-sync `changed_total 4` (lock, report15, parent, part); final post-sync expected `changed_total 6` (SEED, STATE, INDEX, parent, report15, part; lock absent); merge_base `174a252...` |
| `get_file_outline` (E-15) | `file_path=lib/core/services/settings_service.dart, limit=200` | baseline 90 rows; post-apply **88 rows** (`total 88`, `has_more false`; enums 10-30/32-62/64-102; class 104-387) |
| `get_file_outline` (E-16) | `file_path=lib/core/services/settings_service_persistence.dart, limit=200` | post-apply **29 rows** (`total 29`, `has_more false`; 29 top-level Functions) |
| `search_graph` (E-30) | 15 key entity names regex | 15 rows; SettingsService 104-387 in=55; TargetResolution 64-102 in=28; UpscaleEngine 32-62 in=26; FfmpegService 36-650 in=14; FilterBuilders 11-608 in=8 |
| `trace_path` (E-31) | `function_name=processVideo, limit=60` | 38 callees, 0 callers |
| Evidence map rebuild | sorted canonical `{tool,args}` JSON array sha256 | old hash `37ce4def...` validated (`old_matches True`, `old_count 30`); new hash `de07889f817357b864c3ea3d6bbb90670163f5d65051e103e9be4be5b6ce1f4f` (`new_count 31`); new E-16 = part outline; old E-16..E-30 -> E-17..E-31 |
