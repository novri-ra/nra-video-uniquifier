---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: MIGRATE-LEGACY
mode_last_update: UPDATE
generated_at: 2026-12-20T12:16:04Z
evidence_map_version: 639e26e176c7206da1894a1b162bcd556789b7914159d8ae1cf23785bba599a4
parent_report: 182-rebuild-release-apk-post-report-181.md
---

# Project State — nra_video_uniquifier

<!-- 0AI_CONTEXT:AUTO:id=ts:start -->
## Timestamp
- UTC: 2026-12-20T12:16:04Z
<!-- 0AI_CONTEXT:AUTO:id=ts:end -->

<!-- 0AI_CONTEXT:AUTO:id=git:start -->
## Git Status
- Branch: development (7 commits ahead of main; Report 182 committed)
- HEAD: `release: rebuild APK 1.1.1+8 from aed20d0 (Report 182)` (parent `aed20d0`; code baseline `40aaa50`)
- Version: 1.1.1+8 (`pubspec.yaml`)
- Status: clean working tree; Report 182 committed; release APK 1.1.1+8 rebuilt and installed on Realme 3 Pro; manual checklist pending; work not pushed
- Release artifact: `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (arm64, 124,650,660 B = 118.9 MB, built 2026-12-20 19:12:09 local / 12:12:09Z, SHA-256 `e1b6f94318e1256c1bb229c0d3edc44aa13982413bec9811405d61287488f26f`; installed on Realme 3 Pro device `5e599699`, versionCode 2008, versionName 1.1.1, 2026-12-20 19:12:54)
<!-- 0AI_CONTEXT:AUTO:id=git:end -->

<!-- 0AI_CONTEXT:AUTO:id=commits:start -->
## Recent Commits
- `HEAD` 2026-12-20 release: rebuild APK 1.1.1+8 from aed20d0 (Report 182)
- `aed20d0` 2026-12-20 fix(privacy): redact raw exception interpolation at 93 sites (Report 181, AUDIT-20261220-043)
- `f3970e8` 2026-12-20 chore(context): deep audit and registry cleanup + catch-gate correction (Reports 179-180)
- `4001eb5` 2026-12-20 chore(context): synchronize mapping files and register Report 178
- `40aaa50` 2026-12-12 feat(ui): add real-time LUT opacity preview with debounce
- `20623dd` 2026-12-12 fix(ui): resolve navigation bugs, disable dead settings, and fix 99% render hang (OOM/0-byte)
- `5a4be7c` 2026-12-12 feat(lut): add LUT opacity slider and audit navigation routes
- `6d5ae3b` 2026-12-12 docs: final deployment sync and Report 173
- `e2a5ac8` 2026-12-12 fix(ui): resolve RenderFlex overflow in ModifiersCard and add Report 172
<!-- 0AI_CONTEXT:AUTO:id=commits:end -->

<!-- 0AI_CONTEXT:PRESERVE:id=todo:start -->
## Active TODO / Next Item
- Run the pending manual checklist on Realme 3 Pro (device `5e599699`; installed `1.1.1+8` versionCode 2008, built 2026-12-20 19:12:09): Launch Studio, Batch Queue jump-to-studio, Production Engine card, Microstock News back button, LUT Intensity 0% -> 50% -> 100% preview strip, heavy 1080p export (success or RAM-guard message); record results in Report 183.
- Push `development` (7 commits ahead of `main`) when requested.
<!-- 0AI_CONTEXT:PRESERVE:id=todo:end -->

<!-- 0AI_CONTEXT:AUTO:id=mcp-index:start -->
## MCP Index Status
- Status: ready
- Nodes: 4888, Edges: 11904
- Indexed at: 2026-12-20T11:55:12Z (mode=moderate)
- Coverage note: 5 parse-partial files / 7 ranges (native glue `linux/runner/*.cc`, `windows/runner/*.cpp` plus archived report 169 line 198) — use grep for those ranges.
- Freshness note: refreshed with `index_repository(mode=moderate)` after Report 181 changes; graph facts cover Reports 174–181. Report 182 changed only `pubspec.yaml` version and context docs (no `lib/` changes), so the graph remains current; excluded-by-design files remain listed by `index_status`.
<!-- 0AI_CONTEXT:AUTO:id=mcp-index:end -->

<!-- 0AI_CONTEXT:AUTO:id=health:start -->
## Module Health
- `SettingsService`: hotspot (fan-in 18+) — persisted prefs for LUT name, LUT opacity (`app_lut_opacity`), presets, export path, locale (E-01).
- `FfmpegService` + `ffmpeg/` subsystem: stable — single `-filter_complex` authority; 0-byte output guard (`MediaScannerService.ensureRenderable`) before export and MediaStore sync; `_memoryGuardMessage` scores 2K/4K always and heavy 1080p chains (blend LUT, zoompan, blur, chroma shift, effects) against `DeviceSpecs.maxComplexityScore`.
- `UniquifierProvider` + mixins: stable — `lutOpacity` restore + preview threading; `requestFilteredPreviewDebounced` (300 ms) drives in-place LUT preview.
- Privacy/logging: `AUDIT-20261220-043` resolved in Report 181 — `redactException` wraps `redactFileSystemPaths` for exception and stack trace text; all 93 raw `$e` sites wrapped (3 `$stackTrace` sites too), raw `$e` code sites = 0; comments and 68 `${e.runtimeType}` lines unchanged.
- `FilterBuilders`/`FfmpegCommandBuilder`: stable — `_applyLut` branches to absolute `lut3d` at opacity ≥ 0.999 and `split` + `lut3d` + `blend=all_mode=normal:all_opacity=X` below 0.999 (same helper for export and preview).
- Navigation: Studio tab is index 1, History 2, Home 0 (`floating_capsule_nav_bar.dart`); dashboard/batch/bento route to Studio; `MicrostockNewsScreen` has an in-app back button.
- Settings UI: `Hardware Acceleration` card is permanently disabled; `Background Processing` toggle replaced by a "Coming soon" notice; legacy prefs keys retained.
- Coverage caveat: fan-out unavailable in graph → module health is qualitative + hotspot-based, unverified for runtime coupling.
<!-- 0AI_CONTEXT:AUTO:id=health:end -->

<!-- 0AI_CONTEXT:AUTO:id=hygiene:start -->
## Hygiene Status
- gitignore_action: unchanged (covers build/, .dart_tool/, *.mp4, Movies/, keystores, test artifacts)
- dead_code_candidates: `lib/features/history/screens/history_screen.dart` (7-line typedef alias, unreferenced); `SettingsService.getBackgroundProcessing/setBackgroundProcessing` (UI removed, key retained for compatibility); `lib/features/settings/widgets/hardware_acceleration_card.dart` kept for the disabled informational card.
- junk flagged (not deleted): none new; `build/`, `.dart_tool/`, `Movies/` already ignored
- report registry: 231/231 report files registered in `0ai_context/index.json` (unique numbers; decimal aliases for legacy duplicates), active root window 174–182, `next_report_number: 183`; 86–94, 96–97 moved to `archive/legacy-pre-103/`, 164–167, 169–173 moved to `archive/phase9-post-v1.1.1/`
- release artifact: `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` rebuilt from `aed20d0` at `1.1.1+8` (2026-12-20 19:12:09 local; arm64 124,650,660 B; SHA-256 `e1b6f943...`); installed on Realme 3 Pro device `5e599699` (`versionCode=2008`, `versionName=1.1.1`); manual checklist pending; older APK artifacts retained
- silent-catch gate: empty-body catches in `lib/` = 0 (Report 180 definition); 4 non-empty `catch (_)` fallbacks inventoried in Report 146, permitted (not a gate)
- raw-exception gate: raw `$e` exception interpolation in `lib/` = 0 code sites (Report 181; 93 wrapped with `redactException`, comments and 68 `${e.runtimeType}` untouched)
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
- [2026-12-20] Synchronized all Context Mapping Files (`reports/INDEX.md`, `index.json`, `STATE.md`, `HANDOFF.md`, `SEED.md`, `README.md`, `SKILLS.md`, `OPENCODE-TEMPLATE.md`, `reports/README.md`, `CHANGELOG.md`, `findings.json`, `handoff-diff.json`) to `development@40aaa50`: registered Report 178 (`next_report_number` 178 -> 179), fixed broken archived path for 148, added resolved findings `AUDIT-20261212-039`..`042`, and refreshed frontmatter/health metadata; 238/238 tests, 0 analyze issues.
- [2026-12-20] Deep read-only audit & report registry cleanup (Report 179): moved 86–94, 96–97 to `archive/legacy-pre-103/` and 164–167, 169–173 to `archive/phase9-post-v1.1.1/` (20 `git mv`, no content edits); rebuilt `index.json` to 228 entries / unique numbers (legacy decimal aliases) / `next_report_number: 180`; added active P2 finding `AUDIT-20261220-043` (raw `$e` reintroduced at 93 code sites); updated INDEX/README/STATE/HANDOFF/SEED/CHANGELOG/handoff-diff. Verification blocked on literal `catch (_)` scan = 4 (all non-empty, documented in Report 146; empty catches 0), so Report 179 was stopped without committing.
- [2026-12-20] Silent-catch gate correction & commit (Report 180): defined the gate as empty-body catches `catch\s*\([^)]*\)\s*\{\s*\}` in `lib/` = 0 (matching Report 146 / resolved `AUDIT-20261108-020`), with literal `catch (_)` = 4 documented non-empty fallbacks kept as inventory only (not a gate); documented in `HANDOFF.md` §14; registered Report 180 (229 entries, `next_report_number: 181`), committed Reports 179–180 as `chore(context): deep audit and registry cleanup + catch-gate correction (Reports 179-180)` on `development` (5 commits ahead of `main`, not pushed), clean working tree.
- [2026-12-20] Fixed `AUDIT-20261220-043` (Report 181): added `redactException` over `redactFileSystemPaths` in `lib/core/utils/path_redactor.dart`; replaced 93 raw `$e` code sites across 24 files with `${redactException(e)}` (3 `$stackTrace` sites wrapped too); added 4 tests in `test/path_redactor_test.dart` (242/242 total); resolved finding 043 (23 resolved, 1 invalid, 0 active); registered Report 181 (index 230 entries, next 182, INDEX active 174–181); fixed README drift; synced STATE/HANDOFF/SEED/CHANGELOG/handoff-diff; refreshed MCP index; committed as `fix(privacy): redact raw exception interpolation at 93 sites (Report 181, AUDIT-20261220-043)` on `development` (6 ahead of `main`, not pushed).
- [2026-12-20] Release rebuild 1.1.1+8 (Report 182): bumped `pubspec.yaml` to `1.1.1+8`; rebuilt split-per-abi release APK from `aed20d0` with `flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/app/outputs/symbols` (arm64 `app-arm64-v8a-release.apk` 124,650,660 B, built 2026-12-20 19:12:09 local / 12:12:09Z, SHA-256 `e1b6f94318e1256c1bb229c0d3edc44aa13982413bec9811405d61287488f26f`); installed on Realme 3 Pro device `5e599699` (`versionCode=2008`, `versionName=1.1.1`); matched symbol map `app.android-arm64.symbols` contains `redactException`; registered Report 182 (index 231 entries, `next_report_number: 183`, INDEX active 174–182); synced STATE/HANDOFF/SEED/CHANGELOG/handoff-diff/READMEs; normalized MCP `indexed_at` to 2026-12-20T11:55:12Z; manual device checklist pending; committed as `release: rebuild APK 1.1.1+8 from aed20d0 (Report 182)` on `development` (7 ahead of `main`, not pushed).
<!-- 0AI_CONTEXT:APPEND:id=cleanup-log:end -->

<!-- 0AI_CONTEXT:HUMAN:start -->
## Manual Notes
- Keep FFmpeg hardware acceleration disabled to avoid Android MediaCodec freezes.
- Telemetry data only sent when device is online; silent offline fallback preserves battery and UI responsiveness.
<!-- 0AI_CONTEXT:HUMAN:end -->
