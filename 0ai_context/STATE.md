---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: BOOTSTRAP
mode_last_update: UPDATE
generated_at: 2026-12-29T12:30:00Z
evidence_map_version: 37ce4def60c470abded565e969da8346442c56e5046b96da49e27db0d24ad931
parent_report: reports/14-refactor-filter-builders-1a.md
---

# STATE — nra_video_uniquifier

## Snapshot
<!-- 0AI_CONTEXT:AUTO:id=ts:start -->
- Timestamp (UTC): 2026-12-29T12:30:00Z (Filter Builders Session 1A, mode UPDATE; report 14 refactor filter_builders video pipeline helpers; parent 608 L, part 275 L; 253/253 tests pass, 0 analyze issues)
- Prior Wave 4 Sub-Session 2 snapshot: 2026-12-28T09:15:00Z (report 12 refactor ffmpeg recovery helpers; parent 650 L, preview 188 L, recovery 143 L)
- Prior Wave 4 Sub-Session 1 snapshot: 2026-12-28T10:05:00Z (report 11 refactor preview helpers; parent 777 L, part 188 L)
- Evidence map: 30 entries, `evidence_map_version` `37ce4def60c470abded565e969da8346442c56e5046b96da49e27db0d24ad931` (Session 1A adds E-12 part outline; old E-12..E-29 -> E-13..E-30).
- Wave status: **Filter Builders Session 1A COMPLETE** (`lib/core/services/filter_builders.dart` 880 -> 608 L with `part 'filter_builders_video_pipeline.dart'` 275 L; 6 video pipeline helpers moved; 253/253 tests pass, analyze 0 issues; Session 1B pending to reach <400 L).
<!-- 0AI_CONTEXT:AUTO:id=ts:end -->

### Git
<!-- 0AI_CONTEXT:AUTO:id=git:start -->
- Branch: `development`; remote `origin`
- HEAD: `772724606bb9af3bc37bd4be813a265165e71e1d` (refactor: extract recovery helpers from ffmpeg_service.dart (777 -> 650 lines))
- Working tree (Filter Builders Session 1A, uncommitted): `M 0ai_context/SEED.md`, `M 0ai_context/STATE.md`, `?? 0ai_context/reports/14-refactor-filter-builders-1a.md`, `M 0ai_context/reports/INDEX.md`, `M lib/core/services/filter_builders.dart` (880 -> 608 lines), `?? lib/core/services/filter_builders_video_pipeline.dart` (new part, 275 lines); `0ai_context/.lock` released.
- Wave 4 history: `ffmpeg_service_preview.dart` (188 lines), `ffmpeg_service_recovery.dart` (143 lines).
- `.gitignore`: unchanged. `.gitattributes`: present (LF for `0ai_context/**`, `*.md`, `*.dart`; binary guards for `*.bin`, `*.cube`).
- Backup branches: `0ai-context-backup-20261227T210000Z` at `1aea118`; `0ai-context-backup-20261227T220000Z` at `b1985d9`; `0ai-context-backup-20261228T003709Z` at `8a34c63`; `0ai-context-backup-20261228T090648Z` at `6fe3238`; `0ai-context-backup-20261228T113000Z`; `0ai-context-backup-20261229T122134Z` at `7727246` (Filter Builders Session 1A pre-refactor).
- No auto-commit; no push.
<!-- 0AI_CONTEXT:AUTO:id=git:end -->

### Recent 5 commits
<!-- 0AI_CONTEXT:AUTO:id=commits:start -->
- `7727246` refactor: extract recovery helpers from ffmpeg_service.dart (777 -> 650 lines)
- `6fe3238` refactor: extract preview helpers from ffmpeg_service.dart (943 -> 777 lines)
- `8a34c63` docs: micro-wave C — report 10 cosmetic & MCP sync (2160 nodes / 6471 edges)
- `b1985d9` docs+fix: report 10 micro-wave B (typo report 09 + AS-04 residual; F1-F3 deferred)
- `1aea118` chore: mark .bin and .cube assets as binary in .gitattributes
<!-- 0AI_CONTEXT:AUTO:id=commits:end -->

### Active TODO / Next item
<!-- 0AI_CONTEXT:PRESERVE:id=todo:start -->
- [x] Review and accept report `0ai_context/reports/01-bootstrap.md` after confirm-gate apply.
- [x] Reconcile test-count discrepancy: README claims 237 tests; AGENTS.md claims 118/118; 27 test files exist — run `flutter test` to confirm.
- [x] Review dead-code flags (flag-only, no deletion yet): `TargetResolution.scaleFilter`, `UserInterestService.flushQueue`, `UserNewsBookmarkService.isBookmarkedSync`, Linux `my_application_init`.
- [x] Refresh `AGENTS.md` module map/test counts (it omits dashboard/microstock/profile/l10n/shared and helper files present in lib/).
- [x] Optional: create ADR via `manage_adr` (index reports `adr_present: false`).
- [x] Re-index with `index_repository` after next source change.
- [x] Wave 2: RenderDiagnosticService test gap (test/render_diagnostic_service_test.dart, 6 cases) and FilterBuilders test gap (test/filter_builders_test.dart, 11 assertions kanonik order); logging audit: 7 print() classified (0 privacy leak; 3 debug-only; 4 method definitions).
- [x] Corrective Wave 3: D1 hprof deleted (1,042,151,714 bytes); D2 16 CMakeOutput.log deleted (311,168 bytes); D4 README.md:43 false line-budget claim removed; D5 README.md:158 broken report 40 reference removed; T1-T3 self-throw tautologies fixed (0 `throw RenderIntegrityException` in test body); MCP counts synced to 2114/6356 at `2026-12-26T13:13:46Z`; `flutter analyze` 0 issues; 253/253 tests pass.
- [x] Feature & Design Map drafted and finalized in report `0ai_context/reports/09-feature-design-map.md` (UPDATE mode, Tahap A mini-fix + Tahap B AS-03 & AS-04 minimal approval applied; `AppTheme.kBottomNavBarClearance` at `app_theme.dart:7` used by `process_screen.dart:128`; `flutter analyze` 0 issues; 253/253 tests pass).
<!-- 0AI_CONTEXT:PRESERVE:id=todo:end -->

### MCP Index Status
<!-- 0AI_CONTEXT:AUTO:id=mcp-index:start -->
- Server: `codebase-memory-mcp`; 17 tools enumerated (check_index_coverage, compare_graphs, delete_project, detect_changes, get_architecture, get_code_snippet, get_file_outline, get_graph_schema, index_repository, index_status, ingest_traces, list_projects, manage_adr, query_graph, search_code, search_graph, trace_path).
- Project: `nra_video_uniquifier`; pre-edit baseline full index 2199 nodes / 6543 edges @ `2026-12-29T11:56:47Z` (prior SS2 snapshot 2183 / 6519: delta +16 / +24); post-apply full re-index (E-20) -> **2201 nodes / 6543 edges**, `indexed_at` `2026-12-29T12:24:19Z`, parse_partial 7, parse_unusable 0, skipped 0, status `ready`.
- `index_status` (E-21): status `ready`, indexed_at `2026-12-29T12:24:19Z`; counts 2201 nodes / 6543 edges.
- Outline (E-11/E-12): `filter_builders.dart` 21 rows (post-refactor; was 27); `filter_builders_video_pipeline.dart` 6 rows (all top-level Functions).
- Labels/edges breakdown: detailed per-label and per-edge counts were not re-queried in Session 1A; prior Wave 1 snapshot (not current totals) listed Method 737, Class 347, Section 308, File 231, Module 224, Folder 104, Variable 103, Function 59, Field 19, Macro 16, Enum 7, Decorator 4, Branch 1, Project 1; schema 33 types (E-19, `adr_present: true`).
- Parse partial (7): `docs/stitch_offline_video_uniquifier_app/advanced_settings_video_uniquifier/code.html`, `linux/flutter/generated_plugin_registrant.cc`, `linux/runner/main.cc`, `linux/runner/my_application.cc`, `windows/runner/main.cpp`, `windows/runner/win32_window.cpp`, `windows/runner/win32_window.h`.
- Not indexed: 11 dirs (`.dart_tool`, `.git`, `.idea`, `Movies`, `android/.gradle`, `android/build`, `build`, `ios/Flutter/ephemeral`, `linux/flutter/ephemeral`, `macos/Flutter/ephemeral`, `windows/flutter/ephemeral`); `not_indexed_files_count` 120 post-apply — ignored by design.
- Coverage (E-01): paths `lib`,`test` -> `status: no_recorded_issue`, `freshness: not_tracked`, `recommended_action: read_source_and_reindex`; ignored_files 120/120; `hash_records_complete true`; `coverage_version 9`; `generation_matches true`; metadata generation `2026-12-29T12:24:19Z`, index_mode full, recording_status complete; best-effort signal only (no recorded issue != proof of completeness).
- `detect_changes` (E-02): base `HEAD`, merge_base `772724606bb9af3bc37bd4be813a265165e71e1d`; pre-edit changed_total 2 (lock + report 14 setup); post-apply pre-doc-sync changed_total 4 (`0ai_context/.lock`, report 14, `filter_builders.dart`, `filter_builders_video_pipeline.dart`); final post-sync changed_total 6 (SEED, STATE, INDEX, parent, report 14, part; lock absent).
- `list_projects` (E-22): prior snapshot 2 projects (own + unrelated `sistem_rekapitulasi_dokumen_usulan_paud_2026`); not re-queried in Session 1A.
- ADR (E-23): `manage_adr(mode=get, format=json)` -> title `Real-ESRGAN NCNN bridge is a stub; upscale is Lanczos3` (slug `real-esrgan-ncnn-bridge-is-a-stub-upscale-is-lanczos3`), 27 lines / 5 sections; E-19 reports `adr_present: true`. No `assets/models/` or `ncnn_sr_jni.cpp` edits.
- Watch: inactive (`not_session_project`); cross_repo: `never_run`; `adr_present: true`.
- Smoke (prior Wave 1 smoke, not re-run in Session 1A): `search_code(pattern=README, mode=files, limit=5)` -> 5 returned / 16 total (E-25); `get_file_outline(README.md)` -> 9 rows (E-06); `get_graph_schema(diagnostics=full)` -> 33 types (E-19); `search_graph(name_pattern=Provider)` -> 26 (E-26).
- Failed calls (Session 1A): 0.
- Evidence map: E-01..E-30, `37ce4def60c470abded565e969da8346442c56e5046b96da49e27db0d24ad931` (30 entries; Session 1A adds E-12 part outline, old E-12..E-29 -> E-13..E-30; replaces Wave 1 `7d4f87b7…` 29 entries; validated old hash match); active SEED/STATE/report 14/INDEX re-linked.
<!-- 0AI_CONTEXT:AUTO:id=mcp-index:end -->

### Module Health (top-5)
<!-- 0AI_CONTEXT:AUTO:id=health:start -->
| Module | Signal (fan_in / fan_out) | Health note |
|---|---|---|
| `lib/core/services` | `redactException` fan_in 62 (E-05); `SettingsService._setBool` 18, `_getBool` 18, `_dispatchTelemetry` 6, `_defaultHttpGet` 5, `_addWeight` 5, `_safeShow` 4, `NotificationService.init` 4 (E-05). IMPORTS: `ffmpeg_service` fan_out 12, `settings_service` fan_in 6 (E-24). | Highest fan-in cluster; graph CALLS hot; IMPORTS partial (57 lib-lib edges vs 298 relative imports, grep) so fan_in/out from graph is lower bound |
| `lib/core/providers` | `UniquifierProvider` 19 members / 38 in-refs (E-08/E-29); `BatchQueueProvider` 18 in-refs; provider fan_out 4 imports (4 mixins) (E-24). | Central state; `UniquifierProvider` 370-line class body (20-389) under 400-line file (390 lines) |
| `lib/features` | Unscoped boundaries: features->core 214, features->shared 27, features->l10n 23 (E-04/E-05); feature files include 11 of the 18 files >400 lines (path:line). | Entry layer; graph IMPORTS omits most feature imports (e.g. dashboard_screen.dart 9 relative imports, 0 graph edges) -> fan stats unverified beyond boundaries |
| `lib/shared` | packages/shared 62 nodes; shared->core 17, shared->l10n 1, features->shared 27 (E-04). | Shared widgets; no call-level hotspot above top-10 |
| `lib/main.dart` | entry `nra_video_uniquifier.lib.main.main`; fan_out 11 lib imports (E-24); boundaries main->core 9, main->l10n 1 (E-04). | Wiring layer; fan_out verified=11 |
- Hotspot list top-10 (E-05): redactException 62, SettingsService._setBool 18, _getBool 18, UserInterestService._dispatchTelemetry 6, MicrostockNewsService._defaultHttpGet 5, _NewsSearchAndFilterBarState._refreshChips 5, UserInterestService._addWeight 5, _MicrostockNewsScreenState._loadNewsFeed 4, NotificationService._safeShow 4, NotificationService.init 4.
- fan_out (graph IMPORTS, lower bound): ffmpeg_service 12, main 11, uniquifier_provider 4, microstock_news_service 2, user_interest_service 2, microstock_article_sheet 2, process_screen 2, processing_screen 2; fan_in: settings_service 6, connectivity_service 3, app_localizations 3, uniquifier_provider 2, uniquifier_modifiers_mixin 2, ffmpeg_metadata_builder 2, media_scanner_service 2, notification_service 2 (E-24).
- Clusters (E-04/E-05): 12 lib CALLS clusters, members 20-182, cohesion 0.68-1.0 (scoped) / incl. windows C++ cluster 26 members cohesion 1.0 (unscoped).
- AI upscaler health: `AiSuperResolutionService` only probes MethodChannel `isVulkanSupported` (ai_super_resolution_service.dart:79-89) and returns plans/descriptions (104-166); `ncnn_sr_jni.cpp` is a stub (`is_vulkan_available` returns true line 42, `process_frame` returns true line 54; CMake links only `log` lines 13-15); ADR `"Real-ESRGAN NCNN bridge is a stub; upscale is Lanczos3"` present (E-23); effective upscale is always Lanczos3+unsharp (filter_builders.dart:37). No runtime profiling performed (performance/memory unverified).
<!-- 0AI_CONTEXT:AUTO:id=health:end -->

### Hygiene Status
<!-- 0AI_CONTEXT:AUTO:id=hygiene:start -->
- Quality gate (Filter Builders Session 1A runtime after apply): `flutter analyze --fatal-infos` -> exit 0 / "No issues found!" (7.8s); `flutter test --reporter expanded` -> exit 0, 253/253 passed ("00:56 +253: All tests passed!"); `test/filter_builders_test.dart` 3/3; `test/ffmpeg_service_test.dart` 47/47; `test/render_diagnostic_service_test.dart` 6/6; `filter_builders.dart` 880 -> 608 L + new part `filter_builders_video_pipeline.dart` 275 L (6 top-level helpers, 7 `FilterBuilders.*` qualifiers); 0 empty catch; backup branch `0ai-context-backup-20261229T122134Z` at `7727246`; evidence map rebuilt to 30 entries `37ce4def…`; lock released after checks; no commit/push.
- Quality gate (Micro-Wave C, docs-only): `flutter analyze --fatal-infos` -> exit 0 / 0 issues; `flutter test --reporter expanded` -> exit 0, 253/253 passed (29 test files); no source/test/dependency edits; report 10 cosmetic + MCP sync (2160 nodes / 6471 edges @ `2026-12-27T10:52:42Z`; evidence map `7d4f87b7…` unchanged); backup branch `0ai-context-backup-20261227T220000Z` at `b1985d9`.
- Quality gate (Micro-Wave B final after reverting F1/F2 to defer all): `flutter analyze --fatal-infos` -> exit 0 / 0 issues; `flutter test --reporter expanded` -> exit 0, 253/253 passed (01:09; 29 test files; static 253 = 200 `test(` + 53 `testWidgets(`); F1/F2/F3 deferred; AS-04 residual `recent_history_screen.dart:475` (`AppTheme.kBottomNavBarClearance`) and report 09 typo line 37 retained; Flutter 3.47.8 / Dart 3.13.7.
- Quality gate (Wave 1 runtime after F7): `flutter analyze --fatal-infos` -> exit 0 / 0 issues (113.8s); `flutter test --reporter expanded` -> exit 0, 244/244 passed, 0 failed/skipped (00:56; 242 Wave 0 baseline + 2 F7 regression tests; static 244 = 191 `test(` + 53 `testWidgets(` in 27 files); `flutter test test/path_redactor_test.dart` -> exit 0, 14/14 passed; `test/ffmpeg_service_test.dart` 47/47 included in full suite (Wave 0 single run 47/47); Flutter 3.47.8 / Dart 3.13.7.
- Quality gate (Wave 2 runtime after test additions): `flutter analyze --fatal-infos` -> exit 0 / 0 issues; `flutter test --reporter expanded` -> exit 0, 252/252 passed (00:55; 244 Wave 0 baseline + 3 render_diagnostic + 3 filter_builders after import fix; static 252 = 199 `test(` + 53 `testWidgets(` in 29 files); `flutter test test/path_redactor_test.dart` -> exit 0, 14/14 passed; `flutter test test/render_diagnostic_service_test.dart` -> exit 0, 5/5 passed; `flutter test test/filter_builders_test.dart` -> exit 0, 3/3 passed; Flutter 3.47.8 / Dart 3.13.7.
- Quality gate (Wave 3 runtime after hygiene decisions/audit): `flutter analyze --fatal-infos` -> exit 0 / 0 issues; `flutter test --reporter expanded` -> exit 0, 252/252 passed (00:55); 29 test files; no source/test edits this wave; backup branch `0ai-context-backup-20261226T193000Z` at `fc65f38`.
- Quality gate (Corrective Wave 3 runtime after fixes): `flutter analyze --fatal-infos` -> exit 0 / 0 issues; `flutter test --reporter expanded` -> exit 0, 253/253 passed (29 test files); `flutter test test/ffmpeg_service_test.dart` and `flutter test test/render_diagnostic_service_test.dart` individually pass; anti-pattern grep 0 hits (no self-throw tautologies, no empty catch, no skip, no conditional expect); test count 253 = 200 `test(` + 53 `testWidgets(` in 29 files (render diagnostics expanded from 5 to 6 cases).
- Quality gate (Tahap B runtime after AS-03/AS-04): `flutter analyze --fatal-infos` -> exit 0 / 0 issues; `flutter test --reporter expanded` -> exit 0, 253/253 passed; AS-03 doc comment `/// Executes FFmpeg with input staging, real-time statistics, & cleanup.` preserved at `ffmpeg_service.dart:320`; AS-04 named constant `AppTheme.kBottomNavBarClearance` applied at `process_screen.dart:128` (was `EdgeInsets.fromLTRB(16,16,16,108)`).
- Wave 3 decision table D1-D8 applied (from `reports/06-hygiene-decisions.md`, corrected in `reports/08-corrective-wave3.md`): D1 hprof DELETED (1,042,151,714 bytes); D2 16 CMakeOutput.log DELETED (311,168 bytes total); D3 4 dead-code flags kept; D4 README:43 false <=400 LOC claim removed; D5 README:158 missing report 40 reference removed; D6 7 print() classification kept (0 privacy leak, 3 debug-only, 4 method shadows); D7 test count reconciled 252/252 (29 files); D8 FilterBuilders test file retained (3 tests/24 assertions pass).
- Corrective Wave 3 test fixes: T1 ffmpeg_service_test.dart:1049 self-throw removed (now exercises RenderDiagnosticInfo.isTruncatedPortrait getter only); T2/T3 render_diagnostic_service_test.dart:93/101 self-throw/self-catch replaced with getter assertion + RenderIntegrityException class contract test; 0 `throw RenderIntegrityException` in test body; MCP counts synced to 2114 nodes / 6356 edges at `2026-12-26T13:13:46Z`.
- `.gitignore`: action `unchanged` this run — bootstrap additions present (`Desktop.ini`, `.pytest_cache/`, `*.pyo`, `*.orig`, `*.rej`, `hs_err_pid*` at `.gitignore:73-80`); `*.hprof` already at `.gitignore:71`; `linux/flutter/ephemeral` + `windows/flutter/ephemeral` ignored via `linux/.gitignore:1` / `windows/.gitignore`.
- Junk flagged (no deletion): `android/java_pid11188.hprof` (1,042,151,714 bytes; exists; ignored via `.gitignore:71:*.hprof`, untracked); 16 `CMakeOutput.log` under symlinked `.plugin_symlinks/jni/.cxx` per audit 02 (not re-walked; symlink dirs skipped by recursive shell).
- Dead-code candidates (re-verified E-26 3 functions + E-27 22 methods): 4 flagged, each `git grep -F` definition-only hits=1 — `lib/core/services/settings_service.dart:81` `TargetResolution.scaleFilter`; `lib/core/services/user_interest_service.dart:329` `UserInterestService.flushQueue` (`static Future<void> flushQueue() async {}`); `lib/features/microstock/services/user_news_bookmark_service.dart:36` `UserNewsBookmarkService.isBookmarkedSync`; `linux/runner/my_application.cc:136` `static void my_application_init(MyApplication* self) {}`.
- Not dead from E-26/E-27 (grep cross-check): `APPLY_STANDARD_SETTINGS` CMake macro x2; `Win32Window` ctor; `~WindowClassRegistrar` (RAII); dashboard `_buildFooter`/`_buildTopRow`/`_cardDecoration`; iOS/macOS AppDelegate callbacks; `DeviceSpecs.canHandleComplexity` called device_capability_service.dart:204; `_AffinityRecord.toJson` used user_interest_service.dart:285; `formatFileSize` 11 hits; `setThemeMode` 6; `AppToast.show`; `~FlutterWindow`; `testExample` x2; `kotlin.Any` equals/toString excluded (builtins).
- Cleanup NOT performed (flag-only; needs explicit user confirmation); cleanup-log unchanged (no cleanup).
- Source duplication/complexity findings (flag-only, not fixed): 18 lib Dart files > 400 lines — `lib/features/process/widgets/modifiers_card.dart` 1065 (after F7 import), `lib/core/services/ffmpeg_service.dart` 650 (was 943), `lib/features/microstock/widgets/microstock_article_sheet.dart` 911, `lib/core/services/filter_builders.dart` 608 (was 880; part `filter_builders_video_pipeline.dart` 275 L, Session 1B pending), `lib/core/services/microstock_news_service.dart` 852, `lib/features/settings/screens/settings_screen.dart` 754, `microstock_news_card.dart` 592, `app_localizations.dart` 578, `uniquifier_modifiers_mixin.dart` 576, `recent_history_screen.dart` 565, `interactive_preview_slider.dart` 560, `settings_service.dart` 513, `processing_screen.dart` 494, `source_file_section.dart` 491, `notification_service.dart` 469, `visual_effect_selector_card.dart` 466, `bento_cards.dart` 431, `history_storage_bar.dart` 409. Methods > 40 lines (E-10 outline spans): 1 — `FfmpegService.processVideo` 321-361 (41 lines, ffmpeg_service.dart).
- 0ai_context hygiene (Micro-Wave C): report 10 fixed in-place (Skills Loaded 5 mandatory + retained stack/antislop; MCP Evidence de-staled; Phase Results +3 rows; Self-Check lock line; Micro-Wave C section before appendix); STATE/SEED synced to 2160/6471 @ `2026-12-27T10:52:42Z`; INDEX row 10 already applied (no edit); cleanup-log unchanged (no cleanup); all md LF-only, no BOM, no four-backtick fences; SEED <600 lines, §6 <=40 lines; markers balanced; PRESERVE/HUMAN untouched.
- 0ai_context hygiene (Micro-Wave B): all md files LF-only, no BOM, no four-backtick fences; SEED <600 lines, §6 <=40 lines; markers balanced (SEED 10/10, STATE 9/9; whole-file docs none). F1/F2/F3 all deferred per confirm gate `Defer all F1/F2/F3` (no `microstock_news_screen.dart` edit; no F1/F2 source/test changes retained); deferral recorded in STATE AUTO hygiene + report 10; PRESERVE TODO block left untouched per marker policy. Only source-level delta is AS-04 residual `recent_history_screen.dart:475`.
- Retired maps: preserved bootstrap docs (`README.md`, `OPENCODE-TEMPLATE.md`, `reports/README.md`) and historical `reports/01-bootstrap.md` keep `f1f8a7b1…`/E-01..E-15; historical `reports/02-audit-deep.md` keeps `690187ea…`/E-01..E-28; Wave 0 map `71fe5623…` (28 entries) and Wave 1 map `7d4f87b7e7ff73c75535291e67387844d859353bc6736a4ceb2c20e4a5351637` (29 entries; kept by historical reports 03/04/12) retired; active map is `37ce4def60c470abded565e969da8346442c56e5046b96da49e27db0d24ad931` (30 entries, E-12 = `filter_builders_video_pipeline.dart` outline; old E-12..E-29 -> E-13..E-30), re-linked in SEED/STATE/report 14/INDEX.
- Wave 1 truth-up applied: F1 `README.md` 244 tests (was 237), `README.md` dev count 244 (was 215+), `AGENTS.md` 244/244 (was 118/118; 242 Wave 0 baseline + 2 regression tests); F2 README/AGENTS Lanczos3 active + Real-ESRGAN NCNN stub/not wired, ADR present; F3 SEED §4 lower-bound note; F6 AGENTS refs/module map refreshed (99 Dart files); F7 `history_service.dart:176` `redactException(innerError)` and `modifiers_card.dart:1017` `redactException(e)` (import at `:7`), 2 regression tests in `test/path_redactor_test.dart`; F10 AGENTS §3 filter sequence aligned with `filter_builders.dart:80-81,98-100` and SEED §3 updated.
- Residual doc drift (flag-only, out of Wave 1 scope): `README.md:43` claims all `lib/` files <=400 LOC (18 files >400, false); `README.md:158` references missing report 40; 4 dead-code flags above; 7 `print(` hits in lib not individually audited per audit 02.
- Privacy residuals: F7 sites fixed; targeted residual raw-output scan now clean for `history_service.dart:176` and `modifiers_card.dart` LUT SnackBar; commit `aed20d0` baseline preserved.
<!-- 0AI_CONTEXT:AUTO:id=hygiene:end -->

### Cleanup Log
<!-- 0AI_CONTEXT:APPEND:id=cleanup-log:start -->
- 2026-12-25T12:52:36Z — no files deleted; flag-only pass (junk + dead code recorded above).
- 2026-12-25T13:09:45Z — audit deep: no deletions, no dead-code removal, no source edits; junk (hprof + 16 CMakeOutput.log), 4 dead-code flags, doc drift and complexity findings recorded above.
- 2026-12-25T13:36:38Z — Wave 0 truth baseline: no deletions, no source or outside-context doc edits; runtime gates green (242/242 tests, 0 analyze issues); evidence map re-linked to `71fe5623091d0d0c9575c8b10b9e67159c1eb618fdbc00c4a469bb5e1513f1c1`; staging removed before Phase 8 pass.
- 2026-12-26T19:30:00Z — Wave 3 hygiene decisions D1-D8 + test integrity audit: D1 `android/java_pid11188.hprof` deleted (1,042,151,714 bytes); 16 `CMakeOutput.log` deleted (total 311,168 bytes); D4 README.md:43 false line-budget claim removed; D5 README.md:158 broken report 40 reference removed; T1/T2/T3 test tautologies rewritten to exercise RenderDiagnosticInfo getters + RenderIntegrityException class contract without self-throw; reports 06/07 created; test count 252/252 (29 files); backup branch `0ai-context-backup-20261226T193000Z`; index test-gap report 05 moved from accidental root `reports/` to `0ai_context/reports/05-test-gap.md`.
- 2026-12-29T12:30:00Z — Filter Builders Session 1A: no deletions; 6 video pipeline helpers moved from `filter_builders.dart` (880 -> 608 L) to new part `filter_builders_video_pipeline.dart` (275 L); backup branch `0ai-context-backup-20261229T122134Z`; MCP re-index 2201 nodes / 6543 edges @ `2026-12-29T12:24:19Z`; evidence map rebuilt 30 entries `37ce4def…`; `0ai_context/.lock` removed after Phase 8 checks.
<!-- 0AI_CONTEXT:APPEND:id=cleanup-log:end -->

### Manual Notes
<!-- 0AI_CONTEXT:HUMAN:start -->
- (human notes go here; preserved across automated runs)
<!-- 0AI_CONTEXT:HUMAN:end -->
