---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: MIGRATE-LEGACY
mode_last_update: UPDATE
generated_at: 2026-12-20T12:16:04Z
evidence_map_version: 639e26e176c7206da1894a1b162bcd556789b7914159d8ae1cf23785bba599a4
parent_report: 182-rebuild-release-apk-post-report-181.md
---

# Project Seed — nra_video_uniquifier

## §0 Reading Guide
Read SEED first; cite E-NN or path:line; write `reports/NN-slug.md`; update STATE after session.
MCP project key: `nra_video_uniquifier`. Never trust model memory over `0ai_context/`.

<!-- 0AI_CONTEXT:HYBRID:id=identity:start -->
<!-- 0AI_CONTEXT:human-line -->## §1 Project Identity
<!-- 0AI_CONTEXT:auto-line -->High-performance Flutter video uniquifier and anti-fingerprint suite with advanced FFmpeg integration, software-locked H.264 rendering pipeline (`libx264`), and robust privacy controls.
- Stack: Flutter 3.47.8 / Dart 3.13.7 (pubspec sdk `>=3.10.0 <4.0.0`)
- App Version: 1.1.1+8
- Scale: 99 Dart files under `lib/`, 27 test files under `test/` (242 tests)
<!-- 0AI_CONTEXT:HYBRID:id=identity:end -->

<!-- 0AI_CONTEXT:AUTO:id=cmd:start -->
## §2 Command Cheat Sheet
- Install: `flutter pub get`
- Run: `flutter run`
- Test: `flutter test` (27 files, 242 tests at last green run)
- Lint / static analysis: `flutter analyze` (0 issues at last green run)
- Format: `dart format --output=none --set-exit-if-changed lib test`
- Build (Android): `flutter build apk --release`
- Build (iOS/macOS/Windows/Linux/Web): `flutter build <platform>`
- Gen l10n: `flutter gen-l10n` (config in `l10n.yaml`)
- Codegen icons: `dart run flutter_launcher_icons`
<!-- 0AI_CONTEXT:AUTO:id=cmd:end -->

<!-- 0AI_CONTEXT:AUTO:id=arch:start -->
## §3 High-Level Architecture
Entry point `lib/main.dart` → `VideoUniquifierApp` (E-01, E-02). Feature-first layout: `lib/core/` (models, providers, services, theme, utils), `lib/features/` (batch, dashboard, history, microstock, navigation, process, profile, settings), `lib/shared/widgets/`, `lib/l10n/`.

- **Pipeline**: `UniquifierProvider` (+ `uniquifier_media`, `_modifiers`, `_preset`, `_progress` mixins) → `FfmpegService` (E-08) → `ffmpeg/ffmpeg_command_builder.dart`, `filter_builders.dart`, `ffmpeg_file_helper.dart`, `ffmpeg_metadata_builder.dart`, `media_probe_helper.dart` → FFmpegKit (`ffmpeg_kit_flutter_new`).
- **Rendering**: software encoding only (`-hwaccel none`), locked for Android 15+ stability. `FilterBuilders` emits **raw filtergraph strings only**; `FfmpegCommandBuilder` is the single authority that wraps them in one `-filter_complex` graph with explicit `-map "[vout]"` / `-map "[aout]"` (FFmpeg v7 rejects labelled graphs in `-vf`/`-af`). The `fifo` filter was removed upstream and must never be re-added; queue depth is set once by `-max_muxing_queue_size 4096`. Encoder policy (H.264/H.265, 2K/4K) lives in `FilterBuilders.resolveVideoCodecArgs`.
- **Render pipeline (stabilized v1.1.1 + Report 175 guards)**: `FilterBuilders` inserts `setpts=N/FRAME_RATE/TB` after `decimate`, collapses duplicate `noise=` emission, applies the LUT after all effect stages, and emits the `drawbox` watermark in both the linear and blurred-canvas chains. `DeviceCapabilityService.getResolutionWarning` is UI-advisory only. `FfmpegService._memoryGuardMessage()` scores 2K/4K always and 1080p only for heavy chains (blended LUT, Dynamic Zoom, Blurred Canvas, Chroma Shift, visual effects) against `DeviceSpecs.maxComplexityScore` (RAM-based 40/70/100).
- **0-byte export guard**: `MediaScannerService.ensureRenderable()` throws before `scanFile` (and after `_executeFFmpeg` success) when the output is missing/empty, so OOM-killed renders fail fast instead of hanging at 99% in MediaStore.
- **Color grading (LUT)**: `lutName` persists via `SettingsService` (`app_lut_name`) → modifiers mixin → restored at startup → forwarded in single, batch (`BatchQueueProvider`) and live preview (`FilterBuilders.buildPreviewFilterChain`). `lutOpacity` (0.0–1.0, key `app_lut_opacity`) flows provider → `FilterBuilders.buildVideoFilter` / `buildPreviewFilterChain` → `_applyLut`: ≥ 0.999 emits absolute `lut3d`, below emits `split=2` → `lut3d` on one branch → `blend=all_mode=normal:all_opacity=X`, with `format=yuv420p` moved before the split. `FfmpegFileHelper.resolveLutPath()` handles bundled `.cube` assets (extracted via `rootBundle`) and user-imported files (`file_picker` → `<documents>/custom_luts/`), with 5 MB cap and `LUT_3D_SIZE`/`TITLE` header validation.
- **Real-time preview**: `UniquifierProvider.requestFilteredPreviewDebounced()` (300 ms timer, `immediate: true` on `onChangeEnd`) renders `preview_<ts>.jpg`; the LUT slider calls it on `onChanged` and `onChangeEnd`, and `_LutOpacityPreview` shows the frame under the slider (96 px, spinner while rendering, `ValueKey(path)`).
- **Navigation**: 4-tab `IndexedStack` in `root_navigation_screen.dart` — 0 Home, 1 Studio, 2 History, 3 Profile. Launch Studio, Batch Queue jump-to-studio and the Production Engine card target tab 1; `MicrostockNewsScreen` uses `TopAppBar(showBackButton: true)`.
- **Telemetry**: `UserInterestService._dispatchTelemetry` POSTs to a Google Apps Script webhook when `ConnectivityService.instance.isOnline.value` is true (5 s timeout, silent offline fallback). `UniquifierProgressMixin.setLastProcessedResult()` auto-dispatches to the `Video_Metadata_Vault` sheet after export.
- **Privacy redaction**: `lib/core/utils/path_redactor.dart` defines `redactFileSystemPaths` and `redactException(Object error)`; all raw `$e` exception interpolation in `lib/` (93 sites across 24 files) was replaced with `${redactException(e)}` in Report 181, with `$stackTrace` passed through the same helper.
- **AI upscale**: `ai_super_resolution_service.dart` + native `android/app/src/main/cpp/ncnn_sr_jni.cpp` (Real-ESRGAN ncnn/Vulkan).
- **Accessibility**: LUT selector chips carry `Semantics` labels and 48x48dp minimum tap targets.
<!-- 0AI_CONTEXT:AUTO:id=arch:end -->

<!-- 0AI_CONTEXT:AUTO:id=deps:start -->
## §4 Module Dependency Map
Top runtime deps (`pubspec.yaml`): `provider`, `path_provider`, `shared_preferences`, `file_picker`, `ffmpeg_kit_flutter_new`, `flutter_local_notifications`, `connectivity_plus`, `device_info_plus`, `image`, `html`, `share_plus`, `open_filex`, `permission_handler`, `flutter_svg`, `storage_space`, `url_launcher`, `intl`.
Folder-level import edges (count, source → target):
- 16 `lib/features/process` → `lib/core/services`
- 11 `lib/features/microstock` → `lib/core/services`
- 11 `lib/core/providers` → `lib/core/services`
- 9 `lib/features/settings` → `lib/core`
- 7 each: `lib/features/{microstock,dashboard,process}` → `lib/core/theme`; `lib/features/process` → `lib/core/providers`
- 6 `lib/features/process` → `lib/shared/widgets`; 6 `lib/shared/widgets` → `lib/core/theme`
Asset flow: `assets/luts/*.cube` or imported `.cube` → `FfmpegFileHelper.resolveLutPath` → `FilterBuilders.lutPath` → `lut3d` filter.
Findings source of truth: `0ai_context/findings.json` only.
<!-- 0AI_CONTEXT:AUTO:id=deps:end -->

<!-- 0AI_CONTEXT:AUTO:id=entities:start -->
## §5 Core Entities / Data Model
- `UniquifyJob`: queue item tracking input path, modifiers, output destination, progress, status.
- `HistoryItem`: persistent record of processed video tasks.
- `MicrostockNewsItem`: cached news articles for microstock trends.
- `AppSettings` (via `SettingsService`): persisted prefs — LUT name, LUT opacity (`app_lut_opacity`), custom presets JSON, custom export path, locale, toggles.
- `UniquifierProvider` state: `lutOpacity` (default 1.0), `renderedPreviewFramePath`, `isPreviewRendering`; navigation `setTabIndex(int)` (0 Home, 1 Studio, 2 History, 3 Profile).
<!-- 0AI_CONTEXT:AUTO:id=entities:end -->

<!-- 0AI_CONTEXT:AUTO:id=tree:start -->
## §6 File Structure Map
```text
lib/
├ main.dart
├ core/
│  ├ models/  providers/ (uniquifier/ mixins)  services/ (ffmpeg/ subsystem)
│  ├ theme/   utils/
├ features/
│  ├ batch/screens
│  ├ dashboard/{helpers,screens,widgets}
│  ├ history/{screens,widgets}
│  ├ microstock/{screens,services,utils,widgets}
│  ├ navigation/screens
│  ├ process/{screens,widgets, widgets/success}
│  ├ profile/screens
│  └ settings/{screens,widgets}
├ shared/widgets/
└ l10n/
test/           27 suites
assets/{models,luts}   android/ ios/ macos/ linux/ windows/ web/
ui/              docs/           0ai_context/
```
<!-- 0AI_CONTEXT:AUTO:id=tree:end -->

<!-- 0AI_CONTEXT:AUTO:id=continuation:start -->
## §7 Continuation Guide
Template: `Acknowledged SEED v3.1. Current STATE: <branch>@<sha>. Next: <task-id>.`

Current: development@Report 182 release commit `release: rebuild APK 1.1.1+8 from aed20d0 (Report 182)` on parent aed20d0 (7 commits ahead of main; code baseline 40aaa50; v1.1.1+8; clean tree; MCP graph 4888 nodes / 11904 edges refreshed 2026-12-20T11:55:12Z). Reports 174–177 added LUT opacity + debounced preview, navigation fixes, and 0-byte/OOM guards. Reports 179–180 (committed together) registered reports (229 entries), moved 86–94, 96–97 and 164–167, 169–173 into archive, filed P2 privacy finding `AUDIT-20261220-043` (raw `$e` at 93 code sites), and corrected the silent-catch gate to empty-body catches `catch\s*\([^)]*\)\s*\{\s*\}` = 0 (matching Report 146 / resolved `AUDIT-20261108-020`; 4 literal `catch (_)` non-empty fallbacks are inventory only). Report 181 resolved `AUDIT-20261220-043`: added `redactException` over `redactFileSystemPaths`, wrapped all 93 raw `$e` sites across 24 files (plus 3 `$stackTrace` sites), kept the 2 comments and 68 `${e.runtimeType}` lines untouched, added 4 tests (242/242 total), ledger now 23 resolved / 1 invalid / 0 active. Report 182 rebuilt the split-per-abi release APK from `aed20d0` at version `1.1.1+8` (arm64 124,650,660 B, built 2026-12-20 19:12:09 local / 12:12:09Z, installed on Realme 3 Pro device `5e599699` with versionCode 2008), registry now 231 entries with `next_report_number: 183`, active window 174–182. Next: run the pending manual device checklist on Realme 3 Pro and record results in Report 183; push development (7 ahead of main) when requested.
<!-- 0AI_CONTEXT:AUTO:id=continuation:end -->

<!-- 0AI_CONTEXT:HYBRID:id=glossary:start -->
<!-- 0AI_CONTEXT:human-line -->## §8 Glossary
<!-- 0AI_CONTEXT:auto-line -->- **Uniquifier**: algorithmic video transformation engine modifying metadata, bitrate, watermarks and frames to defeat platform fingerprint matching.
- **H.264 Software Lock**: forcing `libx264` encoding to prevent hardware encoder crashes.
- **PTS Normalizer**: `setpts=N/FRAME_RATE/TB` inserted immediately after `decimate` so VFR output is monotonic before the `fps` filter consumes it.
- **LUT**: 3D `.cube` colour lookup table applied through the `lut3d` filter.
<!-- 0AI_CONTEXT:HYBRID:id=glossary:end -->

<!-- 0AI_CONTEXT:AUTO:id=evidence-index:start -->
## §9 MCP Evidence Index
- [E-01] `get_architecture(aspects=overview)`: node/edge/language/package/entry-point inventory.
- [E-02] `get_file_outline(lib/main.dart)`: entry point `main`, `VideoUniquifierApp`.
- [E-03] `get_graph_schema`: 14 node labels, 19 edge types.
- [E-04] `index_repository(mode=moderate)`: 4888 nodes / 11904 edges (refreshed after Report 181 on 2026-12-20).
- [E-05] `index_status(diagnostics=summary)`: indexed_at 2026-12-20T11:55:12Z, 5 parse-partial files / 7 ranges (native glue + archived report 169 line 198).
- [E-06] `search_graph(label=Class, max_degree=0)`: zero-degree classes → dead-code candidates.
- [E-07] `search_graph(label=Function, max_degree=0)`: zero-degree functions (build scripts only).
- [E-08] `search_graph(name_pattern=FfmpegService)`: service location anchor.
<!-- 0AI_CONTEXT:AUTO:id=evidence-index:end -->
