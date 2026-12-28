---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: BOOTSTRAP
mode_last_update: UPDATE
generated_at: 2026-12-26T20:20:00Z
evidence_map_version: 7d4f87b7e7ff73c75535291e67387844d859353bc6736a4ceb2c20e4a5351637
parent_report: reports/08-corrective-wave3.md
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
<!-- 0AI_CONTEXT:auto-line -->- Upscaling reality (audit 02): both engines end in `scale=w=$w:h=$h:flags=lanczos+accurate_rnd,unsharp=5:5:1.2:5:5:0.5` (`lib/core/services/filter_builders.dart:130`); native `android/app/src/main/cpp/ncnn_sr_jni.cpp` is a placeholder stub (`is_vulkan_available` returns true line 42, `process_frame` returns true line 54, CMake links only log lines 13-15); Real-ESRGAN inference is not wired; ADR "Real-ESRGAN NCNN bridge is a stub; upscale is Lanczos3" (E-22); future NCNN performance/memory is unverified.
<!-- 0AI_CONTEXT:auto-line -->- Evidence: E-06 (README outline, 9 sections), E-09 (AI service outline, 7), E-18 (33 schema types, `adr_present: true`), E-20 (index 2160 nodes / 6471 edges, indexed_at 2026-12-27T10:52:42Z), E-22 (ADR 5 sections / 27 lines).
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
FfmpegService (lib/core/services/ffmpeg_service.dart:33-943, 24 outline rows, E-10)
  |-- FfmpegCommandBuilder / FfmpegMetadataBuilder / FfmpegFileHelper / MediaProbeHelper
  |-- FilterBuilders (filter_builders.dart:9-880, 27 outline rows, E-11) + VariationGenerator (variation_generator.dart:118-189)
  |-- AiSuperResolutionService (ai_super_resolution_service.dart:34-167, 7 rows, E-09) -> MethodChannel probe only; Lanczos3 is effective upscaler; NCNN bridge stub/not wired (ADR E-22)
  |-- RenderDiagnosticService (render_diagnostic_service.dart:59-141) -> RenderDiagnosticInfo (7-49), E-13
  v
Staged output in app cache (`staged_out_*.mp4`, ffmpeg_service.dart:142/386) -> verify -> export copy (ffmpeg_file_helper.dart:115-145) -> MediaScannerService.scanFile (ffmpeg_service.dart:693-694)
```
- Verified filter order (`filter_builders.dart:39-42, 74-101`): canvas `split` + `[bg]scale,crop,boxblur` + `[fg]spatial crop,scale` + `overlay` -> `zoompan` (79) -> `hqdn3d/unsharp` pre-color (80-81) -> `colorchannelmixer`/`curves`/`eq` (83-85) -> `noise` (86-87) -> `decimate` (88) -> upscale `scale=...lanczos+accurate_rnd,unsharp` (90-95, 130) -> `fps`/`setpts`/`drawbox` (98-100) -> `format=yuv420p` (101). AGENTS.md §3 aligned in Wave 1 to include pre-color `hqdn3d`+`unsharp` (80-81) and post-upscale `fps`/`setpts`/`drawbox` (98-100); optional `setpts`/`hflip` precede `zoompan` (75-79). Verified via E-11 outline (27 rows) + path:line.
- `processVideo` trace (E-29, `ffmpeg_service.dart:321-361`): 40 callees across SettingsService, NotificationService, FfmpegFileHelper, StorageService, WakeLockService, FfmpegService internals, FfmpegCommandBuilder, DeviceCapabilityService, RenderDiagnosticService, FfmpegMetadataBuilder, VariationGenerator, MediaScannerService, MediaProbeHelper, FilterBuilders, PathRedactor, render diagnostic `_parseStreams`, recovery helpers. Resolved callers = 0 (upstream caller unverified in graph).
- Boundary calls (`path=lib` query, E-04): features->core 214; features->shared 27; features->l10n 23; shared->core 17; main->core 9; core->features 4; main->l10n 1; shared->l10n 1. Unscoped E-05 boundaries also list test packages->core (ffmpeg_service_test 8, sprint_65 8, hardware_resilience 7, batch_queue 5, microstock_news 5, settings 4, ai_super_resolution 3).
- Persistence: SettingsService (settings_service.dart:102-513, 90 outline rows E-14), HistoryService (history_service.dart:49-370, E-12), VideoExportItem (11-47).
- AGENTS.md module map refreshed in Wave 1: core models/providers(+mixins)/services(+ffmpeg helpers)/theme/utils, all 8 feature folders (batch, dashboard, history, microstock, navigation, process, profile, settings), l10n, shared/widgets; 99 Dart files (path:line; E-03/E-04/E-06).
<!-- 0AI_CONTEXT:AUTO:id=arch:end -->

## §4 Module Dependency Map
<!-- 0AI_CONTEXT:AUTO:id=deps:start -->
- Evidence: E-23 (`query_graph` IMPORTS = 104 returned/104 total); E-04/E-05 (boundaries/clusters/hotspots); path:line counts for 99 lib Dart files (Wave 1 re-link; counts unchanged).
- IMPORTS edge split (E-23, fallback count over rows): 57 lib->lib, 16 lib->noise targets (`android/app/src/main/AndroidManifest.xml` x14, `l10n.yaml` x2), 31 other = tests/platform/build edges (e.g. `test/widget_test.dart -> lib/main.dart`, CMake/runner edges).
- Top-25 lib dependency edges (E-23):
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
- Other lib imports (E-23): main -> 11 modules (batch_queue_provider, locale_provider, theme_provider, uniquifier_provider, connectivity_service, notification_service, settings_service, storage_service, app_theme, root_navigation_screen, app_localizations); microstock_news_service <-> microstock_seed_data; microstock_news_service -> connectivity_service; user_interest_service -> connectivity_service, microstock_news_service; 11 features->features UI imports (process_screen -> processing_screen/batch_processing_screen; processing_screen -> error_screen/success_screen; history_screen -> recent_history_screen; microstock widgets; bento grid -> bento cards; modifiers_card -> studio_custom_sliders_card).
- lib cycle analysis (E-23 rows): 2 SCCs — `microstock_news_service.dart` <-> `microstock_seed_data.dart` (real 2-file cycle) and `app_localizations.dart` <-> `app_localizations_en.dart` <-> `app_localizations_id.dart` (generated l10n, expected).
- IMPORTS graph = lower bound (57 lib->lib edges; grep 298 relative imports; 47 orphan lib files per audit 02 F3). 99 Dart files under `lib/` contain 298 non-package relative imports (path:line grep), but E-23 holds only 57 lib->lib edges and yields 47 graph "orphans" (e.g. `lib/features/dashboard/screens/dashboard_screen.dart` has 9 relative imports at lines 3-11 yet 0 IMPORTS edges). Treat orphan/hot-fan-in claims from IMPORTS as unverified; see STATE health.
- Graph noise: 16 IMPORTS rows land on `AndroidManifest.xml` (14) or `l10n.yaml` (2); CMake/runner imports mix Linux/Windows/iOS targets.
- Clusters (E-04/E-05): lib CALLS clusters of 20-182 members, cohesion 0.68-1.0; top nodes include AppColors/AppLocalizations/build, redactException/SettingsService, UpscaleEngine/TargetResolution, UnifiedVisualEffect/FfmpegService, processVideo/NotificationService (E-05).
<!-- 0AI_CONTEXT:AUTO:id=deps:end -->

## §5 Core Entities / Data Model
<!-- 0AI_CONTEXT:AUTO:id=entities:start -->
| Entity | Kind / Location | Notes | Evidence |
|---|---|---|---|
| `UniquifierProvider` | Class, `lib/core/providers/uniquifier_provider.dart:20-389` | 19 outline rows; 38 graph in-refs; imports 4 mixins | E-08, E-28, E-25 |
| `BatchQueueProvider` | Class, `lib/core/providers/batch_queue_provider.dart:9-209` | 18 in-refs; imports UniquifierProvider | E-28 |
| `TargetResolution` | Enum, `lib/core/services/settings_service.dart:62-100` | r1080p/r2k/r4k; 27 in-refs; `scaleFilter` at :81 unused (grep hits 1) | E-14, E-28 |
| `VideoCodec` | Enum, `settings_service.dart:8-28` | 20 in-refs | E-14, E-28 |
| `UpscaleEngine` | Enum, `settings_service.dart:30-60` | 25 in-refs | E-14, E-28 |
| `UnifiedVisualEffect` | Enum, `lib/core/models/unified_effect_preset.dart:2-55` | 26 in-refs | E-28 |
| `BatchVideoItem` | model, `lib/core/models/batch_video_item.dart` | Batch queue item model; 7 outline rows | E-07 |
| `FfmpegService` | Class, `lib/core/services/ffmpeg_service.dart:33-943` | 24 outline rows; 12 graph in-refs; 40-callee `processVideo` (321-361) | E-10, E-28, E-29 |
| `FilterBuilders` | Class, `filter_builders.dart:9-880` | 27 outline rows; 3 in-refs | E-11, E-28 |
| `VariationGenerator` | Class, `variation_generator.dart:118-189` | 5 in-refs | E-28 |
| `AiSuperResolutionService` | Class, `ai_super_resolution_service.dart:34-167` | 7 outline rows; MethodChannel probe only; Lanczos3 effective upscaler; native stub/not wired (ADR E-22) | E-09, E-22, E-28 |
| `SettingsService` | Class, `settings_service.dart:102-513` | 90 outline rows; 30 in-refs; `_setBool`/`_getBool` fan_in 18 each | E-14, E-28, E-05 |
| `HistoryService` / `VideoExportItem` | Class 49-370 / Class 11-47, `history_service.dart` | 16 outline rows; 9 / 5 in-refs | E-12, E-28 |
| `RenderDiagnosticInfo` / `RenderDiagnosticService` | Class 7-49 / 59-141, `render_diagnostic_service.dart` | 6 outline rows; 4 / 1 in-refs; + `RenderIntegrityException` 51-56 | E-13, E-28 |
- Supporting services (`lib/core/services/`): Storage, Notification, MediaScanner, Wakelock, DeviceCapability, Connectivity, MicrostockNews, MicrostockSeedData, Translation, UserInterest.
- Data flow: UI selection -> UniquifierProvider params/toggles/presets -> FfmpegCommandBuilder/FilterBuilders -> FfmpegService staged render -> RenderDiagnosticService verify -> FfmpegFileHelper export -> MediaScannerService scan (E-29).
- Entity table verified against actual outlines: all 15 regex entities returned with matching line ranges (E-28). `UniquifierProvider` 38 refs / `FfmpegService` 12 / `SettingsService` 30 / `TargetResolution` 27 / `UnifiedVisualEffect` 26 / `UpscaleEngine` 25 / `VideoCodec` 20 / `BatchQueueProvider` 18.
<!-- 0AI_CONTEXT:AUTO:id=entities:end -->

## §6 File Structure Map
<!-- 0AI_CONTEXT:AUTO:id=tree:start -->
`lib/` holds 100 Dart files (`path:line` count; Wave 4 added `ffmpeg_service_preview.dart` part file); E-03 `file_tree` for `lib/` returns 76 rows (39 Dart files + 37 dirs, partial):
```text
lib/
  main.dart
  core/
    models/         batch_video_item.dart, unified_effect_preset.dart
    providers/      uniquifier_provider.dart, batch_queue_provider.dart, locale_provider.dart, theme_provider.dart
      uniquifier/   media / modifiers / preset / progress mixins (4 files)
    services/       ffmpeg_service.dart (650 L, parts: ffmpeg_service_preview.dart 188 L, ffmpeg_service_recovery.dart 143 L), filter_builders.dart, ai_super_resolution_service.dart,
                    render_diagnostic_service.dart, settings_service.dart, history_service.dart,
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
- Fresh-chat template: `Acknowledged SEED v1. Current STATE: development@b1985d9. Next: <task-id>.`
- Read order: `SEED.md` -> `STATE.md` -> newest `reports/NN-*.md` (now `10-micro-wave-b.md`) -> `OPENCODE-TEMPLATE.md` -> `SKILLS.md`.
- Start every run with tier gate + mandatory skills (`senior-architect`, `clean-code`, `systematic-debugging`, `senior-qa`, `ponytail`) + MCP enumeration/index check.
- MCP: codebase-memory-mcp project `nra_video_uniquifier`, 17 tools, index_status ready (2160 nodes / 6471 edges, indexed_at 2026-12-27T10:52:42Z; re-indexed in Micro-Wave C; coverage `lib`/`test` no_recorded_issue, ignored_files 123/123; ADR present E-22); evidence map 29 entries `7d4f87b7e7ff73c75535291e67387844d859353bc6736a4ceb2c20e4a5351637` (unchanged; args identical to E-01..E-29; counts refreshed).
- Rules: evidence-first (`E-NN` or `path:line`); no source edits without verification and explicit per-file confirm gate; `0ai_context/**` auto-allowed, outside files only confirmed Wave 1 set; `.gitignore` unchanged; no auto-commit.
- Reports: `reports/NN-slug.md` (zero-padded, no dates), end with MCP Evidence appendix; update `STATE.md` after the session.
- Open items after Micro-Wave C (report 10 sync): runtime 253/253 tests passed (29 test files; 200 `test(` + 53 `testWidgets(`; ffmpeg single 47/47, path_redactor 14/14); F1/F2/F3 deferred per Micro-Wave B confirm gate (`Defer all F1/F2/F3`); F6/F7/F10 done; AS-04 residual at `recent_history_screen.dart:475` (`AppTheme.kBottomNavBarClearance`) + report 09 typo line 37 fixed; ADR "Real-ESRGAN NCNN bridge is a stub; upscale is Lanczos3" present; flag-only dead code 4 unchanged (`TargetResolution.scaleFilter`, `UserInterestService.flushQueue`, `UserNewsBookmarkService.isBookmarkedSync`, Linux `my_application_init`); residual doc drift flag-only (`README.md:43` LOC claim, `README.md:158` missing report 40); 18 lib files >400 lines, 1 method >40 lines (`processVideo` 41); IMPORTS graph lower bound (57 lib-lib graph edges vs 298 relative imports, 47 orphan lib files); no auto-commit; working tree uncommitted for review; no cleanup performed in C.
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
- `evidence_map_version`: `7d4f87b7e7ff73c75535291e67387844d859353bc6736a4ceb2c20e4a5351637` (sha256 over sorted canonical `{tool,args}` JSON array, 29 entries; Wave 1 adds `manage_adr` E-22 and shifts old E-22..E-28 -> E-23..E-29; replaces Wave 0 `71fe5623…`).
- Micro-Wave C sync: same canonical args for E-01..E-29 -> hash unchanged; counts refreshed (nodes=2183, edges=6519, indexed_at=2026-12-28T02:05:34Z; re-indexed before Wave 4 Sub-Session 2; coverage ignored_files 128/128; detect_changes changed_total 0).
| ID | Tool | Args (canonical) | Rows | Used in |
|---|---|---|---|---|
| E-01 | check_index_coverage | paths=[lib,test], diagnostics=full, format=json | 2 | STATE, 03, 04 |
| E-02 | detect_changes | base_branch=HEAD, scope=files, format=json, limit=30 | 0 (C; 13 historical) | STATE, 03, 04 |
| E-03 | get_architecture | path=lib, aspects=[file_tree] | 76 | §6, 03 |
| E-04 | get_architecture | path=lib, aspects=[overview,languages,entry_points,boundaries,clusters,file_tree] | 1 | §3, §4, STATE, 03 |
| E-05 | get_architecture | aspects=[overview,languages,entry_points,boundaries,clusters,hotspots] | 1 | §1, §3, §4, STATE, 03 |
| E-06 | get_file_outline | file_path=README.md, format=json, limit=200 | 9 | §1, §2, 03 |
| E-07 | get_file_outline | file_path=lib/core/models/batch_video_item.dart, limit=200 | 7 | §5 |
| E-08 | get_file_outline | file_path=lib/core/providers/uniquifier_provider.dart, limit=200 | 19 | §3, §5, STATE |
| E-09 | get_file_outline | file_path=lib/core/services/ai_super_resolution_service.dart, limit=200 | 7 | §1, §5, STATE, 04 |
| E-10 | get_file_outline | file_path=lib/core/services/ffmpeg_service.dart, limit=200 | 24 | §3, §5, STATE |
| E-11 | get_file_outline | file_path=lib/core/services/filter_builders.dart, limit=200 | 27 | §3, §5, STATE, 04 |
| E-12 | get_file_outline | file_path=lib/core/services/history_service.dart, limit=200 | 16 | §5, STATE, 04 |
| E-13 | get_file_outline | file_path=lib/core/services/render_diagnostic_service.dart, limit=200 | 6 | §5 |
| E-14 | get_file_outline | file_path=lib/core/services/settings_service.dart, limit=200 | 90 | §5, STATE |
| E-15 | get_file_outline | file_path=lib/core/services/user_interest_service.dart, limit=200 | 20 | — |
| E-16 | get_file_outline | file_path=lib/core/utils/path_redactor.dart, limit=200 | 2 | 04 |
| E-17 | get_file_outline | file_path=lib/features/microstock/services/user_news_bookmark_service.dart, limit=200 | 7 | — |
| E-18 | get_graph_schema | diagnostics=full, format=json | 33 | §1, §3, STATE, 03, 04 |
| E-19 | index_repository | mode=full, repo_path=<repo> | 2160 nodes / 6471 edges | STATE, 03, 04 |
| E-20 | index_status | diagnostics=summary, format=json | 2160 nodes / 6471 edges @ 2026-12-27T10:52:42Z | §1, STATE, 03, 04 |
| E-21 | list_projects | detail=stats | 2 | STATE |
| E-22 | manage_adr | mode=get, format=json | 5 sections / 27 lines | §1, STATE, 03, 04 |
| E-23 | query_graph | MATCH (a)-[r:IMPORTS]->(b) RETURN a.file_path,b.file_path LIMIT 200 | 104 | §4, STATE, 03, 04 |
| E-24 | search_code | pattern=README, mode=files, limit=5 | 5/16 | Phase 0 smoke, 03, 04 |
| E-25 | search_graph | name_pattern=Provider, limit=50, fields=5 | 26 | §5, STATE, 03, 04 |
| E-26 | search_graph | label=Function, max_degree=0 | 3 | STATE |
| E-27 | search_graph | label=Method, max_degree=0 | 22 | STATE |
| E-28 | search_graph | 15 key entity names regex | 15 | §5 |
| E-29 | trace_path | function_name=processVideo, limit=60 | 40 | §3, §5, STATE |
<!-- 0AI_CONTEXT:AUTO:id=evidence-index:end -->
