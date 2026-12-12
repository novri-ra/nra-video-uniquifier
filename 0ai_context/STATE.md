---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: MIGRATE-LEGACY
mode_last_update: UPDATE
generated_at: 2026-12-10T01:36:00Z
evidence_map_version: 639e26e176c7206da1894a1b162bcd556789b7914159d8ae1cf23785bba599a4
parent_report: 164-update-evidence-refresh.md
---

# Project State â€” nra_video_uniquifier

<!-- 0AI_CONTEXT:AUTO:id=ts:start -->
## Timestamp
- UTC: 2026-12-10T01:36:00Z
<!-- 0AI_CONTEXT:AUTO:id=ts:end -->

<!-- 0AI_CONTEXT:AUTO:id=git:start -->
## Git Status
- Branch: main
- HEAD: 6fb1774 (release: v1.1.1 - pipeline fixes and guard removal)
- Version: 1.1.1+7 (`pubspec.yaml`)
- Status: clean; v1.1.1 tagged and merged to main/development
<!-- 0AI_CONTEXT:AUTO:id=git:end -->

<!-- 0AI_CONTEXT:AUTO:id=commits:start -->
## Recent Commits
- `6fb1774` 2026-12-10 release: v1.1.1 - pipeline fixes and guard removal
- `263a3f1` 2026-12-10 test(filter): lock in guard removal with resolution matrix
- `fcc8de8` 2026-12-10 feat(render): remove all resolution-based guards
- `d1bbb77` 2026-12-10 fix(filter): restore drawbox watermark in canvas chain
- `4b0a3b2` 2026-12-10 fix(filter): apply LUT after effects in complex graphs
<!-- 0AI_CONTEXT:AUTO:id=commits:end -->

<!-- 0AI_CONTEXT:PRESERVE:id=todo:start -->
## Active TODO / Next Item
- No open items â€” device validation completed on Realme 3 Pro (Report 171).
<!-- 0AI_CONTEXT:PRESERVE:id=todo:end -->

<!-- 0AI_CONTEXT:AUTO:id=mcp-index:start -->
## MCP Index Status
- Status: ready
- Nodes: 3364, Edges: 8130
- Indexed at: 2026-12-10T01:32:04Z (mode=moderate)
- Coverage note: 5 parse-partial files, all native glue (`linux/runner/*.cc`, `windows/runner/*.cpp`) â€” use grep for those ranges.
<!-- 0AI_CONTEXT:AUTO:id=mcp-index:end -->

<!-- 0AI_CONTEXT:AUTO:id=health:start -->
## Module Health
- `SettingsService`: hotspot (fan-in 18 on `_setBool`/`_getBool`) â€” persisted prefs for LUT, presets, export path, locale (E-01).
- `FfmpegService` + `ffmpeg/` subsystem: stable (single `-filter_complex` authority, 1080p budget bypass, LUT absolute-path resolution) (E-08).
- `UniquifierProvider` + 4 mixins: stable (media/modifiers/preset/progress split; telemetry dispatch hook).
- `FilterBuilders`/`FfmpegCommandBuilder`: stable (raw graphs only; `fifo` removed; no duplicate codec/pix_fmt flags).
- `MicrostockNewsService` + microstock feature: stable, but carries one orphan screen (see Hygiene).
- Coverage caveat: fan-out unavailable in graph â†’ module health is qualitative + hotspot-based, unverified for runtime coupling.
<!-- 0AI_CONTEXT:AUTO:id=health:end -->

<!-- 0AI_CONTEXT:AUTO:id=hygiene:start -->
## Hygiene Status
- gitignore_action: unchanged (covers build/, .dart_tool/, *.mp4, Movies/, keystores, test artifacts)
- dead_code_candidates: none (the removed `microstock_ai_screen.dart` was deleted in `da2665f`)
- junk flagged (not deleted): none new; `build/`, `.dart_tool/`, `Movies/` already ignored
<!-- 0AI_CONTEXT:AUTO:id=hygiene:end -->

<!-- 0AI_CONTEXT:APPEND:id=cleanup-log:start -->
## Cleanup Log
- [2026-11-15] Migrated legacy 0ai_context to schema_version 3.1.
- [2026-11-15] Archived loose reports 123â€“138 into `0ai_context/reports/archive/phase5-v1.0.5-audit/` and generated Report 139 (Deep System Audit).
- [2026-11-15] Fixed FFmpeg buffer queue overflow in filtergraph pipeline: inserted `fifo` drain node, added `-max_muxing_queue_size 20`, enforced CFR (`-fps_mode cfr -r 30`). Cleaned up dead code: removed `MicrostockAiScreen` reference, duplicate `cropZoomScale` parameter, stale `crop` fallback branch.
- [2026-11-15] Audited Popup Preview lifecycle (`UniquifierProvider`): debounce timer disposal verified, `_isDisposed` guards confirmed, `_heavyPreviewEffects` short-circuit logic validated. Stress-tested extreme multi-effect stacking (10 concurrent effects + 4K upscale + audio masking). No buffer overflows or deadlocks observed. Inventoried dead code: `cropZoomScale` parameter identified as dead weight; duplicate `crop` fallback removed. Generated Report 141 (`0ai_context/reports/141-popup-preview-and-effect-stacking-audit.md`).
- [2026-11-15] Fixed FFmpeg exit code 1 / OOM on entry/mid-tier devices: added `_isHighOomRisk()` device-tier guard in `FfmpegService`, OOM-aware error translation in `_executeFFmpeg()`, and preview render guard in `UniquifierProvider`. Users now receive advisory messages instead of generic crashes. Generated Report 142 (`0ai_context/reports/142-fix-ffmpeg-exit-code-1-oom.md`).
- [2026-11-15] Deep System Audit & Context Synchronization (Report 143): Archived reports 123â€“142 into respective phase directories (`archive/phase5-v1.0.5-audit`, `archive/phase6-ffmpeg-fixes`, `archive/phase7-preview-audit`), verified 229/229 tests passing, and synchronized all 8 Context Mapping Files.
- [2026-11-15] LUT wiring (Report 144): shipped `assets/luts/cinematic_warm.cube` (16Ã—16Ã—16 3D LUT), persisted `lutName` in `SettingsService`, exposed it via `UniquifierModifiersMixin`, and added the selector in `ModifiersCard`.
- [2026-11-15] LUT absolute-path fix (Report 145): added `FfmpegFileHelper.resolveLutPath()` to extract bundled `.cube` assets via `rootBundle` into temp cache; renamed `lutName` â†’ `lutPath` through `FfmpegCommandBuilder` and `FilterBuilders`.
- [2026-11-15] Hygiene cleanup (Report 146): re-verified 0 empty catch blocks in `lib/` (finding 020 closed), confirmed `0ai_context/raw/findings.json` is absent from worktree and `HEAD` (deleted in commit `5f385bf`, finding 036 closed), leaving only 027/028 active.
- [2026-11-15] Resolved final two P3 findings (`AUDIT-20261108-027` and `AUDIT-20261108-028`) in Report 151: documented MCP retry risk and video basename log policy in `HANDOFF.md` Â§14, updated `findings.json` status to `resolved`, and achieved **Zero Active Findings**. Synchronized all 8 Context Mapping Files.
- [2026-11-15] UI Polish (Report 152): Added active LUT indicator chip on `ProcessingScreen` and Color Grading LUT manifest entry on `SuccessManifestCard` with clean filename extraction. Verified 229/229 tests passed and synchronized all 8 Context Mapping Files.
- [2026-11-15] Google Sheets Telemetry Integration (Report 153): Implemented HTTP POST telemetry dispatch to Google Sheets Webhook from `UserInterestService._dispatchTelemetry` with online-guard via `ConnectivityService`, offline fallback, safe error handling via `debugPrint`, and test-compatible mockDispatcher path. Verified 229/229 tests passed and synchronized all 8 Context Mapping Files.
- [2026-11-15] Auto-Dispatch Video Metadata Vault Telemetry (Report 154): Implemented automatic dispatch of `UserInterestService.dispatchVideoMetadataVault` in `UniquifierProgressMixin.setLastProcessedResult()` right after diagnostic inspection, forwarding output filename, tech specs (`width`, `height`, `videoCodec`, `durationMs`), and default keywords/platforms. Verified 229/229 tests passed and synchronized all 8 Context Mapping Files.
- [2026-11-15] LUT Selector & Custom Import Accessibility Polish (Report 155): Added Semantics labels (`Pilih LUT:` and `Impor file LUT kustom`) and minimum 48x48dp tap target constraints on `_PresetChip` and `+ Import Custom LUT` ActionChip in `ModifiersCard`. Verified 229/229 tests passed and synchronized all 8 Context Mapping Files.
- [2026-11-15] P1 defect found & partially fixed (Report 147): the LUT pipeline was dead code end-to-end â€” `provider.lutName` was never forwarded to `FfmpegService.processVideo`, so no `lut3d` filter was ever emitted. Fixed `ProcessingScreen._processWithNative` (single export). Batch export (`BatchQueueProvider._executeBatchItem`) and startup restore (`SettingsService.getLutName()` has zero call sites) remain broken; registered as `AUDIT-20261115-038` (P1, active).
- [2026-11-15] Custom Export Directory Feature (Report 156): Activated `SettingsService.getCustomOutputPath()` priority in `FfmpegFileHelper.resolveTargetDir()`; added `_ExportFolderCard` UI in `SettingsScreen` with FilePicker, Reset-to-Default, and AppToast confirmations. Verified 229/229 tests passed and synchronized all 8 Context Mapping Files.
- [2026-11-15] Clean BuildContext Async Warnings & Add Batch LUT Indicator (Report 157): Fixed 4 `use_build_context_synchronously` info warnings with `context.mounted` guards in `ModifiersCard`; added active LUT indicator chip in `BatchProcessingScreen`. Clean 0 analyze issues. Verified 229/229 tests passed and synchronized all 8 Context Mapping Files.
- [2026-11-15] Dynamic Memory Budget & Complexity Scoring System (Report 158): Added `calculateComplexityScore` and dynamic RAM safety thresholds (`canHandleComplexity`) in `DeviceCapabilityService`; replaced static OOM heuristic in `FfmpegService` with score-based budget checks and informative error messages. Clean 0 analyze issues. Verified 229/229 tests passed and synchronized all 8 Context Mapping Files.
- [2026-11-15] Custom User Presets Persistence & UI (Report 159): Added JSON persistence for custom presets in `SettingsService` (`getCustomPresets`, `saveCustomPreset`); implemented snapshot & restore in `UniquifierPresetMixin` (`saveCurrentAsPreset`, `loadCustomPreset`); added dynamic custom preset chips and "+ Save Preset" dialog in `ModifiersCard`. Clean 0 analyze issues. Verified 229/229 tests passed and synchronized all 8 Context Mapping Files.
- [2026-11-15] Release v1.1.0+6 Final Release & Production APK Build (Report 160): Bumped version to `1.1.0+6` in `pubspec.yaml`, updated `CHANGELOG.md` with complete v1.1.0 milestone release notes, executed `flutter clean` & `flutter pub get`, compiled production APK via `flutter build apk --release`, and verified 229/229 tests passing. Synchronized all 8 Context Mapping Files.
- [2026-11-15] Bypass OOM Guard for 1080p Resolution (Report 161): Updated `FfmpegService._isHighOomRisk` to completely bypass complexity scoring budget limits when `targetResolution == TargetResolution.r1080p`, enabling full creative freedom with visual effects while retaining safety checks for 2K/4K. Clean 0 analyze issues. Verified 229/229 tests passed and synchronized all 8 Context Mapping Files.
- [2026-11-15] Dynamic Theme Adaptation for ErrorScreen (Report 162): Refactored `ErrorScreen` to eliminate hardcoded dark palette tokens (`AppColors.*`) in favor of dynamic `Theme.of(context).colorScheme` tokens (`surface`, `onSurface`, `errorContainer`, `onErrorContainer`, `primary`, `onPrimary`, `outlineVariant`), fixing unreadable contrast in Light Mode. Clean 0 analyze issues. Verified 229/229 tests passed and synchronized all 8 Context Mapping Files.
- [2026-11-16] FFmpeg v7 Complex Filter Graphs (Report 163): Removed the deleted `fifo` filter from both video chains; `FilterBuilders` now returns raw graphs only (complex video `[0:v]â€¦[vout]`, complex audio `[0:a]â€¦[aout]`) with multi-stage effects label-isolated via `_buildEffectGraph`; `FfmpegCommandBuilder` is the single `-filter_complex` / `-map` / codec authority (duplicate `-max_muxing_queue_size 20` and trailing `-c:v libx264 -crf 18` removed); LUT paths normalised to `/` for Android and `lutPath` now actually forwarded to exports. Clean 0 analyze issues. Verified 229/229 tests passed and synchronized all 8 Context Mapping Files.
- [2026-12-10] Context re-map under schema 3.1 (Report 164): re-indexed with MCP (3364 nodes / 8130 edges, indexed_at 2026-12-10T01:32:04Z), corrected SEED Â§4/Â§6 to the real feature-first layout (`lib/core|features|shared|l10n`), refreshed dependency and evidence sections, flagged dead-code candidate `lib/features/microstock/screens/microstock_ai_screen.dart`, verified `.gitignore` needs no change, and corrected the MCP tool names in `SKILLS.md` (`file_outline`â†’`get_file_outline`, `search_symbols`â†’`search_graph`, `find_references`â†’`trace_path`/incoming edges, `get_dependency_graph`â†’`get_architecture`).
- [2026-12-10] Release v1.1.1 (final sync): filter chain stabilized with PTS normalization after `decimate`, duplicate `noise` collapse, LUT applied after effect stages, and `drawbox` restored in the blurred-canvas chain; all resolution-based render guards removed and locked by a 1080p/2K/4K resolution matrix. 237/237 tests, 0 analyze issues, format clean; APK 233.4 MB; tag `v1.1.1` at `6fb1774`, merged to `main` and `development`.
- [2026-12-10] Archived reports 143-163 into `0ai_context/reports/archive/phase8-v1.1.1/` (Report 166).
- [2026-12-12] Fixed P0 LUT pipeline (hasVisual logic, fallback LUT, noCompress) and verified 32 .cube assets stored uncompressed (Report 170).
- [2026-12-12] Device validation passed on Realme 3 Pro. v1.1.1 is Production Ready (Report 171).
- [2026-12-12] Fixed RenderFlex overflow in ModifiersCard for small screens; test suite now 238/238 (Report 172).
- [2026-12-12] Synced branches, pushed to origin, rebuilt, and installed v1.1.1 on Realme 3 Pro (Report 173).
- [2026-12-12] Audited navigation/settings (2 P1 tab-index bugs, inert toggles) and added LUT opacity slider with FFmpeg blend (Report 174). 238/238 tests, 0 analyze issues.
- [2026-12-12] Fixed NAV-01..04, disabled inert settings toggles, and added 0-byte + OOM guards for the 99% export hang (Report 175). 238/238 tests, 0 analyze issues.
- [2026-12-12] Added debounced real-time LUT opacity preview with an in-place preview strip under the slider (Report 177). 238/238 tests, 0 analyze issues.
<!-- 0AI_CONTEXT:APPEND:id=cleanup-log:end -->

<!-- 0AI_CONTEXT:HUMAN:start -->
## Manual Notes
- Keep FFmpeg hardware acceleration disabled to avoid Android MediaCodec freezes.
- Telemetry data only sent when device is online; silent offline fallback preserves battery and UI responsiveness.
<!-- 0AI_CONTEXT:HUMAN:end -->
