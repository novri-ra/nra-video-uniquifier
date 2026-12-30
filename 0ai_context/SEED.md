---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: BOOTSTRAP
mode_last_update: UPDATE
generated_at: 2026-12-30T02:00:00Z
evidence_map_version: 6804b674017e0a24c0f8834e6ac939f9f66a2dad87dbc265181c025efe7e99e1
parent_report: reports/19-refactor-visual-effect-selector-card.md
---

## §0 Reading Guide
<!-- 0AI_CONTEXT:AUTO:id=guide:start -->
- Read SEED.md first. Cite `E-NN` (evidence map §9) or `path:line` for every claim.
- Trust `0ai_context/` artifacts (SEED, STATE, reports) over AI memory.
- Write new work reports to `reports/NN-slug.md` (zero-padded NN, no dates).
- Update `STATE.md` after each session; keep SEED as the stable spine.
- MCP-first evidence: mark anything not backed by a query as unverified.
- Wave 1 re-linked every active `E-NN` to evidence map `7d4f87b7e7ff73c75535291e67387844d859353bc6736a4ceb2c20e4a5351637` (29 entries, sorted `{tool,args}` sha256; adds `manage_adr` read E-22; old E-22..E-28 -> E-23..E-29).
- Wave 0 map `71fe5623…` (28 entries) retired.
- Filter Builders Session 1A (report 14) rebuilt the map to `37ce4def60c470abded565e969da8346442c56e5046b96da49e27db0d24ad931` (30 entries; adds `get_file_outline` for `lib/core/services/filter_builders_video_pipeline.dart` as E-12, shifting old E-12..E-29 -> E-13..E-30); that map is now retired and kept only by historical report 14.
- Settings Service Session 1 (report 15) rebuilt the map to `de07889f817357b864c3ea3d6bbb90670163f5d65051e103e9be4be5b6ce1f4f` (31 entries; adds `get_file_outline` for `lib/core/services/settings_service_persistence.dart` as E-16, shifting old E-16..E-30 -> E-17..E-31); that map is now retired and kept only by historical report 15.
- Filter Builders Session 1B (report 16) rebuilt the active map to `d7d58fbc30294c3250eb5141d03326d6427e8eec56fcfd3be9f4d5ece5112dfc` (32 entries; adds `get_file_outline` for `lib/core/services/filter_builders_effects_lut.dart` as E-12, shifting old E-12..E-31 -> E-13..E-32); active SEED/STATE/report 16/INDEX re-linked.
- Bento Cards Refactor (report 18) rebuilt the active map to `fb8ea53c57aa1611b70a5cd21e8aec8364b69d80a724fe4dda3d5036a0e625c1` (33 entries; adds `get_file_outline` for `lib/features/dashboard/widgets/bento_cards_widgets.dart` as new entry, shifting old entries per sorted insertion point; replaces 32-entry `d7d58fbc30294c3250eb5141d03326d6427e8eec56fcfd3be9f4d5ece5112dfc`).
- Visual Effect Selector Card Refactor (report 19) rebuilt the active map to `6804b674017e0a24c0f8834e6ac939f9f66a2dad87dbc265181c025efe7e99e1` (34 entries; adds `get_file_outline` for `lib/features/process/widgets/visual_effect_selector_card_widgets.dart` as E-34; replaces 33-entry `fb8ea53c57aa1611b70a5cd21e8aec8364b69d80a724fe4dda3d5036a0e625c1`).
- Retired map note: preserved bootstrap docs (`README.md`, `OPENCODE-TEMPLATE.md`, `reports/README.md` frontmatter) and historical `reports/01-bootstrap.md` keeps `f1f8a7b1…` and its E-01..E-15; historical `reports/02-audit-deep.md` keeps `690187ea…` and its E-01..E-28. Treat those IDs as historical — cite current §9 map only.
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
<!-- 0AI_CONTEXT:AUTO:id=cmd:end -->
Source: `pubspec.yaml:19-22`, `AGENTS.md:8-14`, README Development & Verification / Production Build (E-06).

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
  v
RenderDiagnosticService (render_diagnostic_service.dart:59-141) -> RenderDiagnosticInfo (7-49), E-15
  v
Staged output in app cache (`staged_out_*.mp4`, ffmpeg_service.dart:142/386) -> verify -> export copy (ffmpeg_file_helper.dart:115-145) -> MediaScannerService.scanFile (ffmpeg_service.dart:693-694)
```
- Verified filter order (Session 1A moved pipeline verbatim to `filter_builders_video_pipeline.dart`; Session 1B moved effects/LUT helpers to `filter_builders_effects_lut.dart`; parent `buildVideoFilter` now lines 77-210): canvas `split` + `[bg]scale,crop,boxblur` + `[fg]spatial crop,scale` + `[fg]overlay` (part 32-35) -> `zoompan` (72/186) -> `hqdn3d/unsharp` pre-color (73-74/187-188) -> `colorchannelmixer`/`curves`/`eq` (75-78/189-192) -> `noise` (79-80/193-194) -> `decimate` (81/195) -> upscale `scale=...lanczos+accurate_rnd,unsharp` (83-88/197-202, parent 38) -> `fps`/`setpts`/`drawbox` (91-93/207-213) -> `format=yuv420p` (94/214). AGENTS.md §3 aligned in Wave 1 to include pre-color `hqdn3d`+`unsharp` and post-upscale `fps`/`setpts`/`drawbox`; optional `setpts`/`hflip` precede `zoompan` (68-70/174-184). Verified via E-11 outline (15 rows) + E-12 outline (6 rows) + E-13 outline (6 rows) + path:line; F10 test `test/filter_builders_test.dart` 3/3.
- `processVideo` trace (E-32, `ffmpeg_service.dart:156-196`): 38 callees across SettingsService, NotificationService, FfmpegFileHelper, StorageService, WakeLockService, FfmpegService internals, FfmpegCommandBuilder, DeviceCapabilityService, RenderDiagnosticService, FfmpegMetadataBuilder, VariationGenerator, MediaScannerService, MediaProbeHelper, FilterBuilders, PathRedactor, render diagnostic `_parseStreams`, recovery helpers. Resolved callers = 0 (upstream caller unverified in graph).
- Boundary calls (`path=lib` query, E-04): features->core 214; features->shared 27; features->l10n 23; shared->core 17; main->core 9; main->l10n 1; shared->l10n 1. Unscoped E-05 boundaries also list test packages->core (ffmpeg_service_test 8, sprint_65 8, hardware_resilience 7, batch_queue 5, microstock_news 5, settings 4, ai_super_resolution 3).
- Persistence: SettingsService (settings_service.dart:104-387, 88 outline rows E-16 + part settings_service_persistence.dart:1-224, 29 top-level Function rows E-17; 27 public bodies forwarded + 2 private helpers), HistoryService (history_service.dart:49-370, E-14), VideoExportItem (11-47).
- AGENTS.md module map refreshed in Wave 1: core models/providers(+mixins)/services(+ffmpeg helpers)/theme/utils, all 8 feature folders (batch, dashboard, history, microstock, navigation, process, profile, settings), l10n, shared/widgets; 105 Dart files under lib (Session 1A adds `filter_builders_video_pipeline.dart`; Settings Service Session 1 adds `settings_service_persistence.dart`; Filter Builders Session 1B adds `filter_builders_effects_lut.dart`; Bento Cards Refactor adds `bento_cards_widgets.dart`; path:line; E-03/E-04/E-06).
<!-- 0AI_CONTEXT:AUTO:id=arch:end -->

## §4 Module Dependency Map
<!-- 0AI_CONTEXT:AUTO:id=deps:start -->
- Evidence: E-26 (`query_graph` IMPORTS = 105 returned/105 total); E-04/E-05 (boundaries/clusters/hotspots); path:line counts for 105 lib Dart files (Session 1A, Settings Service Session 1, and Filter Builders Session 1B each add one part file; Bento Cards Refactor adds `bento_cards_widgets.dart`).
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
| 11 | core/services/ffmpeg_service.dart | ffmpeg/ffmpeg_metadata_builder.dart |
| 12 | core/services/ffmpeg_service.dart | ffmpeg/media_probe_helper.dart |
| 13 | core/services/settings_service.dart | core/providers/uniquifier_provider.dart |
| 14 | core/services/settings_service.dart | core/services/notification_service.dart |
| 15 | core/services/notification_service.dart | core/services/ffmpeg_service.dart |
| 16 | core/providers/uniquifier_provider.dart | uniquifier/uniquifier_media_mixin.dart |
| 17 | core/providers/uniquifier_provider.dart | uniquifier/uniquifier_modifiers_mixin.dart |
| 18 | core/services/ffmpeg_service.dart | core/providers/uniquifier_provider.dart |
| 19 | core/providers/uniquifier_progress_mixin.dart | core/providers/uniquifier_provider.dart |
| 20 | core/services/microstock_news_service.dart | core/providers/uniquifier_provider.dart |
| 21 | core/providers/uniquifier_modifiers_mixin.dart | core/providers/uniquifier_provider.dart |
| 22 | core/services/ai_super_resolution_service.dart | core/providers/uniquifier_provider.dart |
| 23 | core/providers/uniquifier_progress_mixin.dart | core/providers/uniquifier_provider.dart |
| 24 | core/services/user_interest_service.dart | core/providers/uniquifier_provider.dart |
| 25 | core/services/connectivity_service.dart | core/providers/uniquifier_provider.dart |
- fan_out (graph IMPORTS, lower bound): ffmpeg_service 12, main 11, uniquifier_provider 4, microstock_news_service 2, user_interest_service 2, microstock_article_sheet 2, process_screen 2, connectivity_service 2; fan_in: settings_service 6, connectivity_service 3, app_localizations 3, uniquifier_provider 2, uniquifier_modifiers_mixin 2, ffmpeg_metadata_builder 2, media_scanner_service 2, notification_service 2 (E-26).
- Clusters (E-04/E-05): 12 lib CALLS clusters, members 20-182, cohesion 0.68-1.0 (scoped) / incl. windows C++ cluster 26 members cohesion 1.0 (unscoped).
- AI upscaler health: `AiSuperResolutionService` only probes MethodChannel `isVulkanSupported` (ai_super_resolution_service.dart:79-89) and returns plans/descriptions (104-166); `ncnn_sr_jni.cpp` is a stub (`is_vulkan_available` returns true line 42, `process_frame` returns true line 54; CMake links only `log` lines 13-15); ADR "Real-ESRGAN NCNN bridge is a stub; upscale is Lanczos3" present (E-25); effective upscale is always Lanczos3+unsharp (filter_builders.dart:38). No runtime profiling performed (performance/memory unverified).
<!-- 0AI_CONTEXT:AUTO:id=deps:end -->

## §5 Widget Catalogue
<!-- 0AI_CONTEXT:AUTO:id=cat:start -->
- `BentoCards` (lib/features/dashboard/widgets/bento_cards.dart, 378 L, part `bento_cards_widgets.dart`: _BentoGaugeRing) — E-12 original, now shifted
- `_BentoHygieneCard` (lib/features/dashboard/widgets/bento_cards.dart, 53-70 L) — private stateful widget
- `_BentoHygieneCardState` (lib/features/dashboard/widgets/bento_cards.dart, 72-241 L) — state class with _buildTopRow, _buildCenterVisual, _buildFooter, _cardDecoration
- `_BentoStorageCard` (lib/features/dashboard/widgets/bento_cards.dart, 243-376 L) — private stateless widget
- `_BentoGaugeRing` (lib/features/dashboard/widgets/bento_cards_widgets.dart, 3-56 L) — new part file entry E-26
- `_BentoGaugeRing.build` (lib/features/dashboard/widgets/bento_cards_widgets.dart, 19-19 L) — build method
- `BentoEngineCard` (via `bento_engine_card.dart` — separate file, not part of this refactor)
- `BentoHygieneCard` (static factory in `BentoCards.buildHygieneCard`)
- `BentoStorageCard` (static factory in `BentoCards.buildStorageCard`)
<!-- 0AI_CONTEXT:AUTO:id=cat:end -->

## §6 File Structure Map
<!-- 0AI_CONTEXT:AUTO:id=tree:start -->
`lib/` holds 105 Dart files (`path:line` count; Session 1A added `filter_builders_video_pipeline.dart`; Settings Service Session 1 added `settings_service_persistence.dart`; Filter Builders Session 1B added `filter_builders_effects_lut.dart`; Bento Cards Refactor added `bento_cards_widgets.dart`); E-03 `file_tree` for `lib/` returns 78 rows (40 Dart files + 38 dirs, updated):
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
    ffmpeg/         ffmpeg_command_builder.dart, ffmpeg_metadata_builder.dart, ffmpeg_file_helper.dart, media_probe_helper.dart
    theme/          app_colors.dart, app_theme.dart
    utils/          formatters.dart, path_redactor.dart, variation_generator.dart
  features/
    batch/          screens/batch_queue_tab_screen.dart
    dashboard/      helpers/, screens/, widgets/ (bento_cards.dart, bento_cards_widgets.dart, bento_engine_card, bento_metric_grid, live_intel_ticker_card, microstock_inspiration_feed, seasonal_hero_card)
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
android/ ios/ linux/ macos/ web/   platform shells + JNI placeholder (android/app/src/main/cpp/ncnn_sr_jni.cpp)
assets/             luts/ (34 .cube), models/ (realesr-animevideov3 x2/x4 bin+param), icons/svg/png
docs/               Stitch design HTML references
```
<!-- 0AI_CONTEXT:AUTO:id=tree:end -->

## §7 Continuation Guide
<!-- 0AI_CONTEXT:AUTO:id=continuation:start -->
- Fresh-chat template: `Acknowledged SEED v1. Current STATE: development@eab5df1. Next: <task-id>.`
- Read order: `SEED.md` -> `STATE.md` -> newest `reports/NN-*.md` (now `19-refactor-visual-effect-selector-card.md`) -> `OPENCODE-TEMPLATE.md` -> `SKILLS.md`.
- Start every run with tier gate + mandatory skills (`senior-architect`, `clean-code`, `systematic-debugging`, `senior-qa`, `ponytail`) + MCP enumeration/index check.
- MCP: codebase-memory-mcp project `nra_video_uniquifier`, 17 tools, index_status ready (2346 nodes / 6920 edges, indexed_at 2026-12-30T01:45:55Z; re-indexed after Visual Effect Selector Card Refactor; coverage `lib`/`test` no_recorded_issue; ADR present E-25); evidence map 34 entries `6804b674017e0a24c0f8834e6ac939f9f66a2dad87dbc265181c025efe7e99e1` (E-34 = `visual_effect_selector_card_widgets.dart` outline); lock released after checks; no commit/push.
<!-- 0AI_CONTEXT:AUTO:id=continuation:end -->

## §8 Glossary
<!-- 0AI_CONTEXT:HYBRID:id=glossary:start -->
<!-- 0AI_CONTEXT:auto-line -->- **SEED**: durable project spine; read first in every new chat.
<!-- 0AI_CONTEXT:auto-line -->- **STATE**: mutable snapshot (git, MCP index, TODO, hygiene, cleanup log).
<!-- 0AI_CONTEXT:auto-line -->- **E-NN**: deterministic evidence ID from the sorted MCP query map (§9, `evidence_map_version`).
<!-- 0AI_CONTEXT:auto-line -->- **AUTO/HYBRID/HUMAN/PRESERVE/APPEND**: section ownership markers controlling re-run merges.
<!-- 0AI_CONTEXT:auto-line -->- **NN-slug.md**: zero-padded report name (e.g. `01-bootstrap.md`), no dates.
<!-- 0AI_CONTEXT:auto-line -->- **Staged render**: internal cache `staged_*.mp4` verified before export to `Movies/Uniquifier/`.
<!-- 0AI_CONTEXT:auto-line -->- **Canvas Scale/Blur**: background-fill pass; spatial crop/tilt runs on the inner box to avoid black borders.
<!-- 0AI_CONTEXT:human-line -->- Team-specific terms: add here (preserved on re-runs).
<!-- 0AI_CONTEXT:HYBRID:id=glossary:end -->

## §9 MCP Evidence Index
<!-- 0AI_CONTEXT:AUTO:id=evidence-index:start -->
- `evidence_map_version`: `6804b674017e0a24c0f8834e6ac939f9f66a2dad87dbc265181c025efe7e99e1` (sha256 over sorted canonical `{tool,args}` JSON array, 34 entries; Visual Effect Selector Card Refactor (report 19) adds `get_file_outline` for `lib/features/process/widgets/visual_effect_selector_card_widgets.dart` as E-34; replaces 33-entry `fb8ea53c57aa1611b70a5cd21e8aec8364b69d80a724fe4dda3d5036a0e625c1`).
- Visual Effect Selector Card Refactor sync: counts refreshed (nodes=2346, edges=6920, indexed_at=2026-12-30T01:45:55Z; parent outline 4 rows; new part outline 2 rows).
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
| E-14 | get_file_outline | file_path=lib/core/services/history_service.dart, limit=200 | 16 | STATE, 04 |
| E-15 | get_file_outline | file_path=lib/core/services/render_diagnostic_service.dart, limit=200 | 6 | §5 |
| E-16 | get_file_outline | file_path=lib/core/services/settings_service.dart, limit=200 | 88 (baseline 90) | STATE, 15 |
| E-17 | get_file_outline | file_path=lib/core/services/settings_service_persistence.dart, limit=200 | 29 | STATE, 15 |
| E-18 | get_file_outline | file_path=lib/core/services/user_interest_service.dart, limit=200 | — |
| E-19 | get_file_outline | file_path=lib/core/utils/path_redactor.dart, limit=200 | 04 |
| E-20 | get_file_outline | file_path=lib/features/microstock/services/user_news_bookmark_service.dart, limit=200 | — |
| E-21 | get_graph_schema | diagnostics=full, format=json | 33 | §1, §3, STATE, 03, 04 |
| E-22 | index_repository | mode=full, repo_path=<repo> | 2303 nodes / 6780 edges | STATE, 03, 04, 15, 16 |
| E-23 | index_status | diagnostics=summary, format=json | 2303 nodes / 6780 edges @ 2026-12-29T17:54:52Z | STATE, 03, 04, 15, 16 |
| E-24 | list_projects | detail=stats | 2 | STATE |
| E-25 | manage_adr | mode=get, format=json | §1, STATE, 03, 04, 15 |
| E-26 | query_graph | MATCH (a)-[r:IMPORTS]->(b) RETURN a.file_path,b.file_path LIMIT 200 | 105 | §4, STATE, 03, 04, 15 |
| E-27 | search_code | pattern=README, mode=files, limit=5 | Phase 0 smoke, 03, 04 |
| E-28 | search_graph | name_pattern=Provider, limit=50, fields=5 | §5, STATE, 03, 04 |
| E-29 | search_graph | label=Function, max_degree=0 | STATE |
| E-30 | search_graph | label=Method, max_degree=0 | STATE |
| E-31 | search_graph | 15 key entity names regex | §5, 15, 16 |
| E-32 | trace_path | function_name=processVideo, limit=60 | §3, §5, STATE, 15, 16 |
| E-33 | get_file_outline | file_path=lib/features/dashboard/widgets/bento_cards_widgets.dart, limit=200 | new entry (Bento Cards Refactor) |
| E-34 | get_file_outline | file_path=lib/features/process/widgets/visual_effect_selector_card_widgets.dart, limit=200 | 2 (Visual Effect Selector Card Refactor) |
<!-- 0AI_CONTEXT:AUTO:id=evidence-index:end -->

## §0 Map Note (updated)
- Evidence map version updated from `d7d58fbc30294c3250eb5141d03326d6427e8eec56fcfd3be9f4d5ece5112dfc` (32 entries, Filter Builders Session 1B) to `fb8ea53c57aa1611b70a5cd21e8aec8364b69d80a724fe4dda3d5036a0e625c1` (33 entries, Bento Cards Refactor adds `bento_cards_widgets.dart` as E-26; sorted insertion point after E-25 `path_redactor`, before E-27 `user_news_bookmark_service`).
- Old 32-entry map `d7d58fbc…` validated by removing new entry and recomputing → matches expected hash; new 33-entry map reflects sorted canonical addition of bento part outline.

## §10 Bento Cards Refactor Micro-Task
<!-- 0AI_CONTEXT:AUTO:id=bento-micro:start -->
- Micro-task: Evidence Map Fix for Bento Cards Refactor (docs-only)
- Status: Applied; all 19 verbatim checks passed; SEED/STATE/INDEX/report 18 synchronized
- Source refactor already committed separately (bento_cards.dart 378 L + bento_cards_widgets.dart 56 L)
- Evidence map: old hash `d7d58fbc30294c3250eb5141d03326d6427e8eec56fcfd3be9f4d5ece5112dfc` (32 entries) → new hash `fb8ea53c57aa1611b70a5cd21e8aec8364b69d80a724fe4dda3d5036a0e625c1` (33 entries); re-linked in SEED §9, STATE, INDEX, report 18
- Verification: `flutter analyze --fatal-infos` 0 issues; `flutter test test/widget_test.dart` 17/17 pass; `git status --porcelain` shows 4 docs changes only (no dart diff in micro-task)
- Not: `NEW_33ENTRIES` placeholder removed; actual SHA256 hash used throughout
<!-- 0AI_CONTEXT:AUTO:id=bento-micro:end -->

## §11 Bento Cards Refactor Design
- Extraction of `_BentoGaugeRing` class (56 lines) from `bento_cards.dart` (431 → 378 lines) into new part `bento_cards_widgets.dart`
- Parent < 400 lines target achieved (378, margin 22)
- Zero behavior change; zero public API change
- All 253 tests pass, 0 analyze issues
- Evidence map rebuilt with actual SHA256 hash (was placeholder `NEW_33ENTRIES`)
