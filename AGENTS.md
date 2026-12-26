# AGENTS.md — Project Context & Rules

Project: `nra_video_uniquifier`
Stack: Flutter 3.47+ / Dart 3.10+ / FFmpegKit (`ffmpeg_kit_flutter_new`)
Target: Cross-platform offline video deduplication, anti-fingerprint evasion, and 4K upscale.

## 1. Quick Commands
- Dev Run: `flutter run`
- Test All: `flutter test`
- Single Test: `flutter test test/ffmpeg_service_test.dart`
- Lint & Analyze: `flutter analyze --fatal-infos`
- Pub Dependencies: `flutter pub get`
- Build Android Release APK: `flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/app/outputs/symbols`
- Build Windows: `flutter build windows`

## 2. Architecture & Data Flow Summary
- Pattern: Feature-First structure + Provider (`ChangeNotifier`) reactivity + Service Layer.
- Data Flow:
  1. UI Layer (`lib/features/process/screens/process_screen.dart`): User selects video via `file_picker` [E1].
  2. State Layer (`lib/core/providers/uniquifier_provider.dart`): Holds 15 modifier toggles, presets, parameters, and live progress [E1, E2].
  3. Service Layer (`lib/core/services/ffmpeg_service.dart`): Constructs FFmpeg filtergraph args and runs pipeline [E3].
  4. Diagnostic Layer (`lib/core/services/render_diagnostic_service.dart`): Post-render verification (true portrait vs landscape scale) [E3].
  5. Persistence & History (`lib/core/services/settings_service.dart`, `history_service.dart`): Stores presets, targets, and exported items [E4].

## 3. Strict Pipeline Standards & Filtergraph Ordering
FFmpeg filter ordering must adhere strictly to this sequence to prevent spatial corruption or black letterbox borders:
```
Canvas Scale/Blur -> Spatial Crop/Tilt (inner-box) -> Dynamic Zoompan -> Pre-Color Denoise/Unsharp (`hqdn3d` + `unsharp`, `filter_builders.dart:80-81`) -> Color/Curves/EQ -> Noise -> Decimate + PTS Reset -> Canonical Upscale + Unsharp -> fps/setpts/drawbox (`filter_builders.dart:98-100`) -> Format=yuv420p
```
Verified order: `lib/core/services/filter_builders.dart:39-42,74-101`; optional `setpts`/`hflip` precede `zoompan` (`:75-79`), pre-color `hqdn3d` + `unsharp` (`:80-81`) and post-upscale `fps`/`setpts`/`drawbox` (`:98-100`) are intentional stages.

### Storage Sandbox Guidelines
- **NEVER** output FFmpeg directly to public external storage.
- Always stage rendering in internal cache directory: `getTemporaryDirectory()` / `staged_*.mp4`.
- On successful render verification via `RenderDiagnosticService`, export atomically to `Movies/VideoUniquifier/` and invoke `MediaScannerService.scanFile()`.

## 4. Module Map (99 Dart files under `lib/`)
- `lib/main.dart`: Root widget setup and multi-provider injection.
- `lib/core/models/`: `batch_video_item.dart`, `unified_effect_preset.dart`.
- `lib/core/providers/`: `uniquifier_provider.dart`, `batch_queue_provider.dart`, `locale_provider.dart`, `theme_provider.dart`; `uniquifier/` mixins (`uniquifier_media_mixin.dart`, `uniquifier_modifiers_mixin.dart`, `uniquifier_preset_mixin.dart`, `uniquifier_progress_mixin.dart`).
- `lib/core/services/`: Engine services:
  - `ffmpeg_service.dart`: CLI filtergraph generation and background execution; `filter_builders.dart`: pure video/audio filter builders; `ffmpeg/` helpers (`ffmpeg_command_builder.dart`, `ffmpeg_file_helper.dart`, `ffmpeg_metadata_builder.dart`, `media_probe_helper.dart`).
  - `ai_super_resolution_service.dart`: MethodChannel Vulkan probe and plan/description only; Lanczos3 is the effective upscaler; Real-ESRGAN NCNN bridge is a stub/not wired (ADR "Real-ESRGAN NCNN bridge is a stub; upscale is Lanczos3").
  - `history_service.dart`: Scans/manages output directory (`VideoExportItem`, `HistoryService`); `settings_service.dart`: persistent configuration via `SharedPreferences`; `render_diagnostic_service.dart`: FFprobe verification; `media_scanner_service.dart`: Android MediaScanner broadcast and gallery opener; `notification_service.dart`: foreground notification and status alert.
  - Other services: `connectivity_service.dart`, `device_capability_service.dart`, `microstock_news_service.dart`, `microstock_seed_data.dart`, `storage_service.dart`, `translation_service.dart`, `user_interest_service.dart`, `wakelock_service.dart`.
- `lib/core/theme/`: `app_colors.dart`, `app_theme.dart`; `lib/core/utils/`: `formatters.dart`, `path_redactor.dart`, `variation_generator.dart`.
- `lib/features/`: `batch/` (`screens/batch_queue_tab_screen.dart`), `dashboard/` (`helpers/seasonal_event_helper.dart`, `screens/dashboard_screen.dart`, `widgets/` bento/ticker/inspiration/seasonal cards), `history/` (`screens/`, `widgets/`), `microstock/` (`screens/`, `services/` article image/reader/bookmark, `utils/html_sanitizer.dart`, `widgets/`), `navigation/` (`screens/root_navigation_screen.dart`), `process/` (`screens/` process/processing/success/error/batch_processing, `widgets/` + `widgets/success/`), `profile/` (`screens/profile_placeholder_screen.dart`), `settings/` (`screens/settings_screen.dart`, `widgets/` cards/selectors).
- `lib/l10n/`: generated `app_localizations.dart`, `app_localizations_en.dart`, `app_localizations_id.dart`.
- `lib/shared/widgets/`: 8 shared widgets (`app_toast.dart`, `category_accordion_card.dart`, `floating_capsule_nav_bar.dart`, `interactive_preview_slider.dart`, setting rows, `top_app_bar.dart`).

## 5. Core Entities & Data Models
- `UniquifierProvider` (`lib/core/providers/uniquifier_provider.dart:20-389`): Central state notifier [E1].
- `TargetResolution` (`lib/core/services/settings_service.dart:62-100`): Enum `r1080p`, `r2k`, `r4k` [E3].
- `VideoExportItem` (`lib/core/services/history_service.dart:11-47`): File metadata model for exported items; `HistoryService`: `lib/core/services/history_service.dart:49-370`.
- `RenderDiagnosticInfo` (`lib/core/services/render_diagnostic_service.dart:7-49`): Forensic render diagnostic model.

## 6. Development Conventions & Hard Rules
- Code Limits: Functions <= 40 lines; files <= 400 lines (strictly enforced).
- Simplicity (Ponytail): Minimal diffs, no unnecessary abstractions or wrappers.
- Evidence-First: Claims backed by MCP query or `path:line`.
- Quality Gate: Run `flutter analyze --fatal-infos` and `flutter test` before completing tasks.
- No Direct Source Modification without verification; preserve test coverage (244/244 tests passing: 242/242 Wave 0 baseline + 2 Wave 1 F7 privacy regression tests).

## 7. Report Policy
- Location: Active reports in `0ai_context/reports/NN-[task-slug].md`, historical in `archive/`.
- Central Index: Maintained at `0ai_context/reports/INDEX.md`.
- Mandatory Section: Include MCP Evidence appendix with tool name, query, and result counts.

## 8. MCP Evidence Index
- E1: `search_graph` Provider rows 26; `UniquifierProvider` has 38 graph in-refs (E-25, E-28).
- E2: `get_file_outline(file_path="lib/core/providers/uniquifier_provider.dart")` -> 19 outline rows (`:20-389`; E-08).
- E3: `trace_path(function_name="processVideo")` -> 40 callees, 0 resolved callers (E-29).
- E4: `index_status()` -> 2047 nodes, 6166 edges, status ready (indexed_at `2026-12-25T14:44:52Z`; E-20).
