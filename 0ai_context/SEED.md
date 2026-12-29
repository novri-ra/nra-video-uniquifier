---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: BOOTSTRAP
mode_last_update: UPDATE
generated_at: 2026-12-29T13:25:00Z
evidence_map_version: d7d58fbc30294c3250eb5141d03326d6427e8eec56fcfd3be9f4d5ece5112dfc
parent_report: reports/16-refactor-filter-builders-1b.md
---

# SEED — nra_video_uniquifier

## §0 Reading Guide
<!-- 0AI_CONTEXT:AUTO:id=guide:start -->
- Read SEED.md first. Cite `E-NN` (evidence map §9) or `path:line` for every claim.
- Trust `0ai_context/` artifacts (SEED, STATE, reports) over AI memory.
- Write new work reports to `reports/NN-slug.md` (zero-padded NN, no dates).
- Update `STATE.md` after each session; keep SEED as the stable spine.
- MCP-first evidence: mark anything not backed by a query as unverified.
- Wave 1 re-linked every active `E-NN` to evidence map `7d4f87b7e7ff73c75535291e67387844d859353bc6736a4ceb2c20e4a5351637` (29 entries, sorted `{tool,args}` sha256; adds `manage_adr` read E-22; old E-22..E-28 -> E-23..E-29). Wave 0 map `71fe5623…` (28 entries) retired.
- Filter Builders Session 1A (report 14) rebuilt the map to `37ce4def60c470abded565e969da8346442c56e5046b96da49e27db0d24ad931` (30 entries; adds `get_file_outline` for `lib/core/services/filter_builders_video_pipeline.dart` as E-12, shifting old E-12..E-29 -> E-13..E-30); that map is now retired and kept only by historical report 14.
- Settings Service Session 1 (report 15) rebuilt the map to `de07889f817357b864c3ea3d6bbb90670163f5d65051e103e9be4be5b6ce1f4f` (31 entries; adds `get_file_outline` for `lib/core/services/settings_service_persistence.dart` as E-16, shifting old E-16..E-30 -> E-17..E-31); that map is now retired and kept only by historical report 15.
- Filter Builders Session 1B (report 16) rebuilt the active map to `d7d58fbc30294c3250eb5141d03326d6427e8eec56fcfd3be9f4d5ece5112dfc` (32 entries; adds `get_file_outline` for `lib/core/services/filter_builders_effects_lut.dart` as E-12, shifting old E-12..E-31 -> E-13..E-32); active SEED/STATE/report 16/INDEX re-linked.
- Retired map note: preserved bootstrap docs (`README.md`, `OPENCODE-TEMPLATE.md`, `reports/README.md` frontmatter) and historical `reports/01-bootstrap.md` keep bootstrap `evidence_map_version` `f1f8a7b1…` and its E-01..E-15; historical `reports/02-audit-deep.md` keeps `690187ea…` and its E-01..E-28. Treat those IDs as historical — cite current §9 map only.
<!-- 0AI_CONTEXT:AUTO:id=guide:end -->

## §1 Project Identity
<!-- 0AI_CONTEXT:HYBRID:id=identity:start -->
<!-- 0AI_CONTEXT:auto-line -->- Name: `nra_video_uniquifier` (NRA Video Uniquifier)
<!-- 0AI_CONTEXT:auto-line -->- Purpose: cross-platform, on-device video deduplication, anti-fingerprint evasion, and 1080p/2K/4K upscaling built with Flutter + FFmpegKit.
<!-- 0AI_CONTEXT:auto-line -->- Version: 1.1.1+8 (`pubspec.yaml:19`); Dart SDK >=3.10.0 <4.0.0 (`pubspec.yaml:22`).
<!-- 0AI_CONTEXT:auto-line -->- Platform shells present: android, ios, linux, macos, windows, web, docs (E-05 languages; filesystem check).
<!-- 0AI_CONTEXT:auto-line -->- Core stack: Flutter/Dart 3, Provider (`ChangeNotifier`), `ffmpeg_kit_flutter_new ^3.1.0`, `shared_preferences`, `file_picker`, `flutter_local_notifications`, `storage_space`, `image`, `html`.
<!-- 0AI_CONTEXT:auto-line -->- Architecture: feature-first UI (`lib/features/*`, 8 feature folders) + core provider/service layer (`lib/core/*`) + shared widgets + l10n (en/id).
<!-- 0AI_CONTEXT:auto-line -->- Upscaling reality (audit 02): both engines end in `scale=w=$w:h=$h:flags=lanczos+accurate_rnd,unsharp=5:5:1.2:5:5:0.5` (`lib/core/services/filter_builders.dart:38`); native `android/app/src/main/cpp/ncnn_sr_jni.cpp` is a placeholder stub (`is_vulkan_available` returns true line 42, `process_frame` returns true line 54, CMake links only log lines 13-15); Real-ESRGAN inference is not wired; ADR "Real-ESRGAN NCNN bridge is a stub; upscale is Lanczos3" (E-25); future NCNN performance/memory is unverified.
<!-- 0AI_CONTEXT:auto-line -->- Evidence: E-06 (README outline, 9 sections), E-09 (AI service outline, 7), E-20 (33 schema types, `adr_present: true`), E-23 (index 2264 nodes / 6707 edges, indexed_at 2026-12-29T13:21:37Z), E-25 (ADR 5 sections / 27 lines).
<!-- 0AI_CONTEXT:human-line -->- Owner/maintainer note: add team/ownership details here (preserved on re-runs).
<!-- 0AI_CONTEXT:HYBRID:id=identity:end -->

## §2 Command Cheat Sheet
<!-- 0AI_CONTEXT:AUTO:id=cmd:start -->
| Purpose | Command |
|---|---|
| Dependencies | `flutter pub get` |
| Dev run | `flutter run` |
| All tests | `flutter test` |
| Single test | `flutter test test/ffmpeg_service_test.dart` |
| Analyze (gate) | `flutter analyze --fatal-infos` |
| Dart analyze | `dart analyze --fatal-infos` |
| Android release APK | `flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/app/outputs/symbols` |
| Windows build | `flutter build windows` |
| Linux build | `flutter build linux` |
<!-- 0AI_CONTEXT:AUTO:id=cmd:end -->
Source: `pubspec.yaml:19-22`, `AGENTS.md:8-14`, README Development & Verification / Production Build (E-06). Wave 0 runtime baseline (`reports/03-truth-baseline.md`, 2026-12-25T13:36:38Z): `flutter analyze --fatal-infos` 0 issues; `flutter test` 242/242 passed (0 fail/skip; static 242 = 189 `test(` + 53 `testWidgets(` in 27 files); `flutter test test/ffmpeg_service_test.dart` 47/47 passed. Wave 1 runtime (after F7, `2026-12-25T14:53:12Z`): `flutter analyze --fatal-infos` exit 0 / 0 issues; `flutter test` 244/244 passed (242 Wave 0 baseline + 2 F7 regression tests; static 244); `flutter test test/path_redactor_test.dart` 14/14 passed.

## §3 High-Level Architecture
<!-- 0AI_CONTEXT:AUTO:id=arch:start -->
```text
lib/main.dart  (entry: nra_video_uniquifier.lib.main.main, E-05)
  |-- Provider wiring: UniquifierProvider, BatchQueueProvider, LocaleProvider, ThemeProvider
  |-- Services: SettingsService, StorageService, ConnectivityService, NotificationService
  |-- Theme + l10n (en/id)
  v
features/* screens & widgets (batch, dashboard, history, microstock, navigation, process, profile, settings)
  v
UniquifierProvider (lib/core/providers/uniquifier_provider.dart:20-389, 19 outline rows, E-08)
  |-- mixins: media / modifiers / preset / progress (lib/core/providers/uniquifier/)
  v
FfmpegService (lib/core/services/ffmpeg_service.dart:36-650, 19 outline rows, E-10)
  |-- FfmpegCommandBuilder / FfmpegMetadataBuilder / FfmpegFileHelper / MediaProbeHelper
  |-- FilterBuilders (filter_builders.dart:12-467, 15 outline rows, E-11 + parts filter_builders_effects_lut.dart:1-135, 6 outline rows, E-12 and filter_builders_video_pipeline.dart:1-275, 6 outline rows, E-13) + VariationGenerator (variation_generator.dart:118-189)
  |-- AiSuperResolutionService (ai_super_resolution_service.dart:34-167, 7 rows, E-09) -> MethodChannel probe only; Lanczos3 is effective upscaler; NCNN bridge stub/not wired (ADR E-25)
  |-- RenderDiagnosticService (render_diagnostic_service.dart:59-141) -> RenderDiagnosticInfo (7-49), E-15
  v
Staged output in app cache (`staged_out_*.mp4`, ffmpeg_service.dart:142/386) -> verify -> export copy (ffmpeg_file_helper.dart:115-145) -> MediaScannerService.scanFile (ffmpeg_service.dart:693-694)
```
- Verified filter order (Session 1A moved pipeline verbatim to `filter_builders_video_pipeline.dart`; Session 1B moved effects/LUT helpers to `filter_builders_effects_lut.dart`; parent `buildVideoFilter` now lines 77-210): canvas `split` + `[bg]scale,crop,boxblur` + `[fg]spatial crop,scale` + `overlay` (part 32-35) -> `zoompan` (72/186) -> `hqdn3d/unsharp` pre-color (73-74/187-188) -> `colorchannelmixer`/`curves`/`eq` (75-78/189-192) -> `noise` (79-80/193-194) -> `decimate` (81/195) -> upscale `scale=...lanczos+accurate_rnd,unsharp` (83-88/197-202, parent 38) -> `fps`/`setpts`/`drawbox` (91-93/207-213) -> `format=yuv420p` (94/214). AGENTS.md §3 aligned in Wave 1 to include pre-color `hqdn3d`+`unsharp` and post-upscale `fps`/`setpts`/`drawbox`; optional `setpts`/`hflip` precede `zoompan` (68-70/174-184). Verified via E-11 outline (15 rows) + E-12 outline (6 rows) + E-13 outline (6 rows) + path:line; F10 test `test/filter_builders_test.dart` 3/3.
- `processVideo` trace (E-32, `ffmpeg_service.dart:156-196`): 38 callees across SettingsService, NotificationService, FfmpegFileHelper, StorageService, WakeLockService, FfmpegService internals, FfmpegCommandBuilder, DeviceCapabilityService, RenderDiagnosticService, FfmpegMetadataBuilder, VariationGenerator, MediaScannerService, MediaProbeHelper, FilterBuilders, PathRedactor, render diagnostic `_parseStreams`, recovery helpers. Resolved callers = 0 (upstream caller unverified in graph).
- Boundary calls (`path=lib` query, E-04): features->core 214; features->shared 27; features->l10n 23; shared->core 17; main->core 9; core->features 4; main->l10n 1; shared->l10n 1. Unscoped E-05 boundaries also list test packages->core (ffmpeg_service_test 8, sprint_65 8, hardware_resilience 7, batch_queue 5, microstock_news 5, settings 4, ai_super_resolution 3).
- Persistence: SettingsService (settings_service.dart:104-387, 88 outline rows E-16 + part settings_service_persistence.dart:1-224, 29 top-level Function rows E-17; 27 public bodies forwarded + 2 private helpers), HistoryService (history_service.dart:49-370, E-14), VideoExportItem (11-47).
- AGENTS.md module map refreshed in Wave 1: core models/providers(+mixins)/services(+ffmpeg helpers)/theme/utils, all 8 feature folders (batch, dashboard, history, microstock, navigation, process, profile, settings), l10n, shared/widgets; 104 Dart files under lib (Session 1A adds `filter_builders_video_pipeline.dart`; Settings Service Session 1 adds `settings_service_persistence.dart`; Filter Builders Session 1B adds `filter_builders_effects_lut.dart`; path:line; E-03/E-04/E-06).
<!-- 0AI_CONTEXT:AUTO:id=arch:end -->

## §4 Module Dependency Map
<!-- 0AI_CONTEXT:AUTO:id=deps:start -->
- Evidence: E-26 (`query_graph` IMPORTS = 104 returned/104 total); E-04/E-05 (boundaries/clusters/hotspots); path:line counts for 104 lib Dart files (Session 1A, Settings Service Session 1, and Filter Builders Session 1B each add one part file).
- IMPORTS edge split (E-26, fallback count over rows): 57 lib->lib, 16 lib->noise targets (`android/app/src/main/AndroidManifest.xml` x14, `l10n.yaml` x2), 31 other = tests/platform/build edges (e.g. `test/widget_test.dart -> lib/main.dart`, CMake/runner edges).
- Top-25 lib dependency edges (E-26):
| # | From | To |
|---|---|---|
| 1 | core/providers/batch_queue_provider.dart | core/providers/uniquifier_provider.dart |
| 2 | core/providers/uniquifier_provider.dart | uniquifier/uniquifier_media_mixin.dart |
| 3 | core/providers/uniquifier_provider.dart | uniquifier/uniquifier_modifiers_mixin.dart |
| 4 | core/providers/uniquifier_provider.dart | uniquifier/uniquifier_preset_mixin.dart |
| 5 | core/providers/uniquifier_provider.dart | uniquifier/uniquifier_progress_mixin.dart |
| 6 | core/providers/uniquifier/uniquifier_preset_mixin.dart | uniquifier/uniquifier_modifiers_mixin.dart |
| 7 | core/services/ffmpeg_service.dart | ffmpeg/ffmpeg_command_builder.dart |
| 8 | core/services/ffmpeg_service.dart | ffmpeg/ffmpeg_metadata_builder.dart |
| 9 | core/services/ffmpeg_service.dart | ffmpeg/ffmpeg_file_helper.dart |
| 10 | core/services/ffmpeg_service.dart | ffmpeg/media_probe_helper.dart |
| 11 | core/services/ffmpeg_service.dart | filter_builders.dart |
| 12 | core/services/ffmpeg_service.dart | render_diagnostic_service.dart |
| 13 | core/services/ffmpeg_service.dart | device_capability_service.dart |
| 14 | core/services/ffmpeg_service.dart | media_scanner_service.dart |
| 15 | core/services/ffmpeg_service.dart | notification_service.dart |
| 16 | core/services/ffmpeg_service.dart | settings_service.dart |
| 17 | core/services/ffmpeg_service.dart | storage_service.dart |
| 18 | core/services/ffmpeg_service.dart | wakelock_service.dart |
| 19 | core/services/ffmpeg/ffmpeg_command_builder.dart | ffmpeg_metadata_builder.dart |
| 20 | core/services/filter_builders.dart | settings_service.dart |
| 21 | core/services/ai_super_resolution_service.dart | settings_service.dart |
| 22 | core/services/device_capability_service.dart | settings_service.dart |
| 23 | core/services/history_service.dart | media_scanner_service.dart |
| 24 | core/services/notification_service.dart | settings_service.dart |
| 25 | core/utils/variation_generator.dart | path_redactor.dart |
- Other lib imports (E-26): main -> 11 modules (batch_queue_provider, locale_provider, theme_provider, uniquifier_provider, connectivity_service, notification_service, settings_service, storage_service, app_theme, root_navigation_screen, app_localizations); microstock_news_service <-> microstock_seed_data; microstock_news_service -> connectivity_service; user_interest_service -> connectivity_service, microstock_news_service; 11 features->features UI imports (process_screen -> processing_screen/batch_processing_screen; processing_screen -> error_screen/success_screen; history_screen -> recent_history_screen; microstock widgets; bento grid -> bento cards; modifiers_card -> studio_custom_sliders_card).
- lib cycle analysis (E-26 rows): 2 SCCs — `microstock_news_service.dart` <-> `microstock_seed_data.dart` (real 2-file cycle) and `app_localizations.dart` <-> `app_localizations_en.dart` <-> `app_localizations_id.dart` (generated l10n, expected).
- IMPORTS graph = lower bound (57 lib->lib edges; grep 298 relative imports; 47 orphan lib files per audit 02 F3). 104 Dart files under `lib/` contain 298 non-package relative imports (path:line grep), but E-26 holds only 57 lib->lib edges and yields 47 graph "orphans" (e.g. `lib/features/dashboard/screens/dashboard_screen.dart` has 9 relative imports at lines 3-11 yet 0 IMPORTS edges). Treat orphan/hot-fan-in claims from IMPORTS as unverified; see STATE health.
- Graph noise: 16 IMPORTS rows land on `AndroidManifest.xml` (14) or `l10n.yaml` (2); CMake/runner imports mix Linux/Windows/iOS targets.
- Clusters (E-04/E-05): lib CALLS clusters of 20-182 members, cohesion 0.68-1.0; top nodes include AppColors/AppLocalizations/build, redactException/SettingsService, UpscaleEngine/TargetResolution, UnifiedVisualEffect/FfmpegService, processVideo/NotificationService (E-05).
<!-- 0AI_CONTEXT:AUTO:id=deps:end -->

## §5 Core Entities / Data Model
<!-- 0AI_CONTEXT:AUTO:id=entities:start -->
| Entity | Kind / Location | Notes | Evidence |
|---|---|---|---|
| `UniquifierProvider` | Class, `lib/core/providers/uniquifier_provider.dart:20-389` | 19 outline rows; 38 graph in-refs; imports 4 mixins | E-08, E-31, E-28 |
| `BatchQueueProvider` | Class, `lib/core/providers/batch_queue_provider.dart:9-209` | 18 in-refs; imports UniquifierProvider | E-31 |
| `TargetResolution` | Enum, `lib/core/services/settings_service.dart:64-102` | r1080p/r2k/r4k; 28 in-refs; `scaleFilter` at :83 unused (grep hits 1) | E-16, E-31 |
| `VideoCodec` | Enum, `settings_service.dart:10-30` | 20 in-refs | E-16, E-31 |
| `UpscaleEngine` | Enum, `settings_service.dart:32-62` | 26 in-refs | E-16, E-31 |
| `UnifiedVisualEffect` | Enum, `lib/core/models/unified_effect_preset.dart:2-55` | 25 in-refs | E-31 |
| `BatchVideoItem` | model, `lib/core/models/batch_video_item.dart` | Batch queue item model; 7 outline rows | E-07 |
| `FfmpegService` | Class, `lib/core/services/ffmpeg_service.dart:36-650` | 19 outline rows; 14 graph in-refs; 38-callee `processVideo` (156-196) | E-10, E-31, E-32 |
| `FilterBuilders` | Class, `lib/core/services/filter_builders.dart:12-467` + parts `filter_builders_effects_lut.dart:1-135` (6 effects/LUT top-level functions) and `filter_builders_video_pipeline.dart:1-275` (6 video pipeline top-level functions) | 15 parent outline rows (baseline 21) in E-11 + 6 part rows E-12 + 6 part rows E-13; 8 in-refs | E-11, E-12, E-13, E-31 |
| `VariationGenerator` | Class, `variation_generator.dart:118-189` | 5 in-refs | E-31 |
| `AiSuperResolutionService` | Class, `ai_super_resolution_service.dart:34-167` | 7 outline rows; MethodChannel probe only; Lanczos3 effective upscaler; native stub/not wired (ADR E-25) | E-09, E-25, E-31 |
| `SettingsService` | Class, `settings_service.dart:104-387` + part `settings_service_persistence.dart:1-224` | 88 parent outline rows + 29 part Function rows (E-16/E-17); 55 in-refs; `_setBool`/`_getBool` fan_in 18 each (grep) | E-16, E-17, E-31, E-05 |
| `HistoryService` / `VideoExportItem` | Class 49-370 / Class 11-47, `history_service.dart` | 16 outline rows; 9 / 5 in-refs | E-14, E-31 |
| `RenderDiagnosticInfo` / `RenderDiagnosticService` | Class 7-49 / 59-141, `render_diagnostic_service.dart` | 6 outline rows; 5 / 1 in-refs; + `RenderIntegrityException` 51-56 | E-15, E-31 |
- Supporting services (`lib/core/services/`): Storage, Notification, MediaScanner, Wakelock, DeviceCapability, Connectivity, MicrostockNews, MicrostockSeedData, Translation, UserInterest.
- Data flow: UI selection -> UniquifierProvider params/toggles/presets -> FfmpegCommandBuilder/FilterBuilders -> FfmpegService staged render -> RenderDiagnosticService verify -> FfmpegFileHelper export -> MediaScannerService scan (E-32).
- Entity table verified against actual outlines: all 15 regex entities returned with matching line ranges (E-31). `UniquifierProvider` 38 refs / `FfmpegService` 14 / `SettingsService` 55 / `TargetResolution` 28 / `UnifiedVisualEffect` 25 / `UpscaleEngine` 26 / `VideoCodec` 20 / `BatchQueueProvider` 18.
<!-- 0AI_CONTEXT:AUTO:id=entities:end -->

## §6 File Structure Map
<!-- 0AI_CONTEXT:AUTO:id=tree:start -->
`lib/` holds 104 Dart files (`path:line` count; Session 1A added `filter_builders_video_pipeline.dart`; Settings Service Session 1 added `settings_service_persistence.dart`; Filter Builders Session 1B added `filter_builders_effects_lut.dart`); E-03 `file_tree` for `lib/` returns 76 rows (39 Dart files + 37 dirs, partial):
```text
lib/
  main.dart
  core/
    models/         batch_video_item.dart, unified_effect_preset.dart
    providers/      uniquifier_provider.dart, batch_queue_provider.dart, locale_provider.dart, theme_provider.dart
      uniquifier/   media / modifiers / preset / progress mixins (4 files)
    services/       ffmpeg_service.dart (650 L, parts: ffmpeg_service_preview.dart 188 L, ffmpeg_service_recovery.dart 143 L), filter_builders.dart (467 L, parts filter_builders_effects_lut.dart 135 L, filter_builders_video_pipeline.dart 275 L), ai_super_resolution_service.dart,
                    render_diagnostic_service.dart, settings_service.dart (387 L, part settings_service_persistence.dart 224 L), history_service.dart,
                    device_capability_service.dart, storage_service.dart, notification_service.dart,
                    media_scanner_service.dart, wakelock_service.dart, connectivity_service.dart,
                    microstock_news_service.dart, microstock_seed_data.dart, translation_service.dart,
                    user_interest_service.dart
      ffmpeg/       ffmpeg_command_builder.dart, ffmpeg_metadata_builder.dart, ffmpeg_file_helper.dart, media_probe_helper.dart
    theme/          app_colors.dart, app_theme.dart
    utils/          formatters.dart, path_redactor.dart, variation_generator.dart
  features/
    batch/          screens/batch_queue_tab_screen.dart
    dashboard/      helpers/, screens/, widgets/ (bento_cards, bento_engine_card, bento_metric_grid, live_intel_ticker_card, microstock_inspiration_feed, seasonal_hero_card)
    history/        screens/, widgets/
      history_storage_bar.dart, history_storage_bar_widgets.dart
    microstock/     screens/, services/, utils/, widgets/
    navigation/     screens/root_navigation_screen.dart
    process/        screens/ (process, processing, success, error, batch_processing), widgets/ (+ success/)
    profile/        screens/
    settings/       screens/, widgets/
  l10n/             app_localizations.dart, app_localizations_en.dart, app_localizations_id.dart
  shared/widgets/   8 shared widgets (app_toast, nav bar, preview slider, settings rows, top app bar)
test/               27 *_test.dart files (no integration_test/)
android/ ios/ linux/ macos/ windows/ web/   platform shells + JNI placeholder (android/app/src/main/cpp/ncnn_sr_jni.cpp)
assets/             luts/ (34 .cube), models/ (realesr-animevideov3 x2/x4 bin+param), icons/svg/png
docs/               Stitch design HTML references
```
<!-- 0AI_CONTEXT:AUTO:id=tree:end -->

## §7 Continuation Guide
<!-- 0AI_CONTEXT:AUTO:id=continuation:start -->
- Fresh-chat template: `Acknowledged SEED v1. Current STATE: development@eab5df1. Next: <task-id>.`
- Read order: `SEED.md` -> `STATE.md` -> newest `reports/NN-*.md` (now `16-refactor-filter-builders-1b.md`) -> `OPENCODE-TEMPLATE.md` -> `SKILLS.md`.
- Start every run with tier gate + mandatory skills (`senior-architect`, `clean-code`, `systematic-debugging`, `senior-qa`, `ponytail`) + MCP enumeration/index check.
- MCP: codebase-memory-mcp project `nra_video_uniquifier`, 17 tools, index_status ready (2264 nodes / 6707 edges, indexed_at 2026-12-29T13:21:37Z; re-indexed after Filter Builders Session 1B; coverage `lib`/`test` no_recorded_issue, ignored_files 127/127; ADR present E-25); evidence map 32 entries `d7d58fbc30294c3250eb5141d03326d6427e8eec56fcfd3be9f4d5ece5112dfc` (E-12 = `filter_builders_effects_lut.dart` outline; old E-12..E-31 -> E-13..E-32).
- Rules: evidence-first (`E-NN` or `path:line`); no source edits without verification and explicit per-file confirm gate; `0ai_context/**` auto-allowed, outside files only confirmed Wave 1 set; `.gitignore` unchanged; no auto-commit.
- Reports: `reports/NN-slug.md` (zero-padded, no dates), end with MCP Evidence appendix; update `STATE.md` after the session.
- Open items after Filter Builders Session 1B (report 16): runtime 253/253 tests passed (29 test files; 200 `test(` + 53 `testWidgets(`; filter_builders single 3/3, ffmpeg single 47/47, render_diagnostic single 6/6; settings 15/15 prior); `filter_builders.dart` 608 -> 467 L + parts `filter_builders_effects_lut.dart` 135 L (6 top-level helpers) and `filter_builders_video_pipeline.dart` 275 L (6 top-level helpers; line 274 unqualified `_applyLut` call); Session 1C pending to reach parent <400 L (remaining `buildVideoFilter`/`buildPreviewFilterChain` bodies + public wrappers); `settings_service.dart` 387 L + part 224 L unchanged; backup branch `0ai-context-backup-20261229T131850Z` at `eab5df1`; F1/F2/F3 deferred per Micro-Wave B confirm gate (`Defer all F1/F2/F3`); F6/F7/F10 done; AS-04 residual at `recent_history_screen.dart:475` (`AppTheme.kBottomNavBarClearance`) + report 09 typo line 37 fixed; ADR "Real-ESRGAN NCNN bridge is a stub; upscale is Lanczos3" present; flag-only dead code 4 unchanged (`TargetResolution.scaleFilter`, `UserInterestService.flushQueue`, `UserNewsBookmarkService.isBookmarkedSync`, Linux `my_application_init`); residual doc drift flag-only (`README.md:43` LOC claim, `README.md:158` missing report 40); 17 lib files >400 lines (filter_builders 467 L still pending, settings_service resolved), 1 method >40 lines (`processVideo` 41); IMPORTS graph lower bound (57 lib-lib graph edges vs 298 relative imports, 47 orphan lib files); no auto-commit; working tree uncommitted for review; no cleanup performed in Session 1B.
<!-- 0AI_CONTEXT:AUTO:id=continuation:end -->

## §8 Glossary
<!-- 0AI_CONTEXT:HYBRID:id=glossary:start -->
<!-- 0AI_CONTEXT:auto-line -->- **SEED**: durable project spine; read first in every new chat.
<!-- 0AI_CONTEXT:auto-line -->- **STATE**: mutable snapshot (git, MCP index, TODO, hygiene, cleanup log).
<!-- 0AI_CONTEXT:auto-line -->- **E-NN**: deterministic evidence ID from the sorted MCP query map (§9, `evidence_map_version`).
<!-- 0AI_CONTEXT:auto-line -->- **AUTO/HYBRID/HUMAN/PRESERVE/APPEND**: section ownership markers controlling re-run merges.
<!-- 0AI_CONTEXT:auto-line -->- **NN-slug.md**: zero-padded report name (e.g. `02-audit-deep.md`), no dates.
<!-- 0AI_CONTEXT:auto-line -->- **Staged render**: internal cache `staged_*.mp4` verified before export to `Movies/Uniquifier/`.
<!-- 0AI_CONTEXT:auto-line -->- **Canvas Scale/Blur**: background-fill pass; spatial crop/tilt runs on the inner box to avoid black borders.
<!-- 0AI_CONTEXT:human-line -->- Team-specific terms: add here (preserved on re-runs).
<!-- 0AI_CONTEXT:HYBRID:id=glossary:end -->

## §9 MCP Evidence Index
<!-- 0AI_CONTEXT:AUTO:id=evidence-index:start -->
- `evidence_map_version`: `d7d58fbc30294c3250eb5141d03326d6427e8eec56fcfd3be9f4d5ece5112dfc` (sha256 over sorted canonical `{tool,args}` JSON array, 32 entries; Filter Builders Session 1B adds `get_file_outline` for `lib/core/services/filter_builders_effects_lut.dart` as E-12 and shifts old E-12..E-31 -> E-13..E-32; replaces Settings Service Session 1 `de07889f817357b864c3ea3d6bbb90670163f5d65051e103e9be4be5b6ce1f4f` 31 entries).
- Filter Builders Session 1B sync: counts refreshed (nodes=2264, edges=6707, indexed_at=2026-12-29T13:21:37Z; coverage ignored_files 127/127; parent outline 15 rows; effects part outline 6 rows; video_pipeline outline 6 rows; detect_changes changed_total 5 post-apply pre-doc-sync, final 7).
| ID | Tool | Args (canonical) | Rows | Used in |
|---|---|---|---|---|
| E-01 | check_index_coverage | paths=[lib,test], diagnostics=full, format=json | 2 | STATE, 03, 04, 16 |
| E-02 | detect_changes | base_branch=HEAD, scope=files, format=json, limit=30 | 7 final (C; 13 historical) | STATE, 03, 04, 15, 16 |
| E-03 | get_architecture | path=lib, aspects=[file_tree] | 76 | §6, 03 |
| E-04 | get_architecture | path=lib, aspects=[overview,languages,entry_points,boundaries,clusters,file_tree] | 1 | §3, §4, STATE, 03 |
| E-05 | get_architecture | aspects=[overview,languages,entry_points,boundaries,clusters,hotspots] | 1 | §1, §3, §4, STATE, 03 |
| E-06 | get_file_outline | file_path=README.md, format=json, limit=200 | 9 | §1, §2, 03 |
| E-07 | get_file_outline | file_path=lib/core/models/batch_video_item.dart, limit=200 | 7 | §5 |
| E-08 | get_file_outline | file_path=lib/core/providers/uniquifier_provider.dart, limit=200 | 19 | §3, §5, STATE |
| E-09 | get_file_outline | file_path=lib/core/services/ai_super_resolution_service.dart, limit=200 | 7 | §1, §5, STATE, 04 |
| E-10 | get_file_outline | file_path=lib/core/services/ffmpeg_service.dart, limit=200 | 24 | §3, §5, STATE |
| E-11 | get_file_outline | file_path=lib/core/services/filter_builders.dart, limit=200 | 15 (baseline 21) | §3, §5, STATE, 14, 16 |
| E-12 | get_file_outline | file_path=lib/core/services/filter_builders_effects_lut.dart, limit=200 | 6 | §3, §5, STATE, 16 |
| E-13 | get_file_outline | file_path=lib/core/services/filter_builders_video_pipeline.dart, limit=200 | 6 | §3, §5, STATE, 14, 16 |
| E-14 | get_file_outline | file_path=lib/core/services/history_service.dart, limit=200 | 16 | §5, STATE, 04 |
| E-15 | get_file_outline | file_path=lib/core/services/render_diagnostic_service.dart, limit=200 | 6 | §5 |
| E-16 | get_file_outline | file_path=lib/core/services/settings_service.dart, limit=200 | 88 (baseline 90) | §5, STATE, 15 |
| E-17 | get_file_outline | file_path=lib/core/services/settings_service_persistence.dart, limit=200 | 29 | §3, §5, STATE, 15 |
| E-18 | get_file_outline | file_path=lib/core/services/user_interest_service.dart, limit=200 | 20 | — |
| E-19 | get_file_outline | file_path=lib/core/utils/path_redactor.dart, limit=200 | 2 | 04 |
| E-20 | get_file_outline | file_path=lib/features/microstock/services/user_news_bookmark_service.dart, limit=200 | 7 | — |
| E-21 | get_graph_schema | diagnostics=full, format=json | 33 | §1, §3, STATE, 03, 04 |
| E-22 | index_repository | mode=full, repo_path=<repo> | 2264 nodes / 6707 edges | STATE, 03, 04, 15, 16 |
| E-23 | index_status | diagnostics=summary, format=json | 2264 nodes / 6707 edges @ 2026-12-29T13:21:37Z | §1, STATE, 03, 04, 15, 16 |
| E-24 | list_projects | detail=stats | 2 | STATE |
| E-25 | manage_adr | mode=get, format=json | 5 sections / 27 lines | §1, STATE, 03, 04, 15 |
| E-26 | query_graph | MATCH (a)-[r:IMPORTS]->(b) RETURN a.file_path,b.file_path LIMIT 200 | 104 | §4, STATE, 03, 04, 15 |
| E-27 | search_code | pattern=README, mode=files, limit=5 | 5/16 | Phase 0 smoke, 03, 04 |
| E-28 | search_graph | name_pattern=Provider, limit=50, fields=5 | 26 | §5, STATE, 03, 04 |
| E-29 | search_graph | label=Function, max_degree=0 | 3 | STATE |
| E-30 | search_graph | label=Method, max_degree=0 | 22 | STATE |
| E-31 | search_graph | 15 key entity names regex | 15 | §5, 15, 16 |
| E-32 | trace_path | function_name=processVideo, limit=60 | 38 | §3, §5, STATE, 15, 16 |
<!-- 0AI_CONTEXT:AUTO:id=evidence-index:end -->
