# Changelog — NRA Video Uniquifier

## Post-v1.1.1 (2026-12-12, Reports 174–177)

### Added
- **LUT Intensity slider (0–100%)**: `lutOpacity` persisted as `app_lut_opacity`; FFmpeg blend (`split` + `lut3d` + `blend=all_mode=normal:all_opacity=X`) below 0.999, legacy absolute `lut3d` at ≥ 0.999 (Report 174).
- **Debounced real-time LUT preview strip**: 300 ms debounce while dragging, immediate render on release; preview frame shown under the slider with spinner and `ValueKey(path)` (Report 177).

### Fixed
- Navigation tab indices: Launch Studio, Batch Queue jump-to-studio, and Production Engine card open Studio (tab 1); Microstock News gains an in-app back button (Report 175).
- Inert Settings toggles: Background Processing replaced by a "Coming soon" notice; Hardware Acceleration card permanently disabled (Report 175).
- Export hang at 99%: 0-byte output guard (`MediaScannerService.ensureRenderable`) before export/MediaStore sync, and RAM scoring restored for heavy 1080p chains (Report 175).
- Context mapping files synchronized to `development@40aaa50`; Report 178 registered (`next_report_number: 179`) and resolved findings `AUDIT-20261212-039`–`042` recorded (Report 178).

## Post-v1.1.1 — Deep Audit & Registry Cleanup (2026-12-20, Report 179)

### Changed
- Report registry rebuilt: all 228 `reports/**/*.md` files registered in `index.json` with unique numbers (decimal aliases for legacy duplicate prefixes), `next_report_number: 180`; active root reduced to Reports 174–179 plus `INDEX.md`/`README.md`; 86–94, 96–97 moved to `archive/legacy-pre-103/` and 164–167, 169–173 to `archive/phase9-post-v1.1.1/` via `git mv` (no content edits).
- Added active **P2 privacy** finding `AUDIT-20261220-043`: raw `$e` exception interpolation reintroduced at 93 code sites after Reports 114–116 had closed `AUDIT-20261108-030`; `redactFileSystemPaths` has only 1 call site (`error_screen.dart:202`).
- Report 179 initially stopped before committing because the literal `catch (_)` verification scan returns 4 documented non-empty fallbacks (Report 146; 0 empty catch blocks); it was committed together with the Report 180 gate correction (no code changes were needed).

## Post-v1.1.1 — Silent-Catch Gate Correction & Report 179 Commit (2026-12-20, Report 180)

### Changed
- **Silent-catch gate corrected**: the verification gate now counts empty-body catches in `lib/` matching `catch\s*\([^)]*\)\s*\{\s*\}` → **0** (matches Report 146 and the still-resolved `AUDIT-20261108-020`). The literal `rg -n "catch \(_\)" lib/` scan is retained as an inventory of the 4 documented non-empty fallback handlers (`filter_builders.dart:618`, `uniquifier_provider.dart:368`, `modifiers_card.dart:762`, `success_screen.dart:32`), not a failure gate. Definition recorded in `HANDOFF.md` §14.
- Registered Report 180 (`index.json` 229 entries, `next_report_number: 181`, `reports/INDEX.md` active 174–180) and committed Reports 179–180 on `development` as `chore(context): deep audit and registry cleanup + catch-gate correction (Reports 179-180)` (5 commits ahead of `main`, not pushed).

## Post-v1.1.1 — Fix Raw Exception Interpolation (2026-12-20, Report 181)

### Fixed
- **`AUDIT-20261220-043` (P2 privacy) resolved**: added `redactException(Object error)` in `lib/core/utils/path_redactor.dart` built on `redactFileSystemPaths`; replaced all 93 raw `$e` exception interpolation code sites across 24 files with `${redactException(e)}` (and wrapped 3 accompanying `$stackTrace` sites), leaving the 2 comments and 68 safe `${e.runtimeType}` lines untouched.
- Added 4 unit tests in `test/path_redactor_test.dart` (12 tests in file; full suite 242/242); analyze 0 issues, format clean.

### Changed
- Resolved `AUDIT-20261220-043` in `findings.json` (ledger 24 entries: 23 resolved, 1 invalid, 0 active); registered Report 181 (`index.json` 230 entries, `next_report_number: 182`, `reports/INDEX.md` active 174–181); fixed README drift; refreshed MCP graph (4888 nodes / 11904 edges at 2026-12-20T11:55:12Z). Committed on `development` as `fix(privacy): redact raw exception interpolation at 93 sites (Report 181, AUDIT-20261220-043)` (6 commits ahead of `main`, not pushed).

## Post-v1.1.1 — Rebuild Release APK 1.1.1+8 (2026-12-20, Report 182)

### Changed
- Bumped `pubspec.yaml` version to `1.1.1+8` and rebuilt the split-per-abi release APK from HEAD `aed20d0` (`flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/app/outputs/symbols`); arm64 `app-arm64-v8a-release.apk` is 124,650,660 B (118.9 MB), built 2026-12-20 19:12:09 local / 12:12:09Z, SHA-256 `e1b6f94318e1256c1bb229c0d3edc44aa13982413bec9811405d61287488f26f`.
- Installed `1.1.1+8` on Realme 3 Pro device `5e599699` via `adb install -r` (`Success`; `versionCode=2008`, `versionName=1.1.1`); manual device checklist pending (LUT preview slider 0% -> 50% -> 100%, Launch Studio, Batch Queue jump-to-studio, Production Engine card, Microstock News back button, heavy 1080p export).
- Registered Report 182 (`index.json` 231 entries, `next_report_number: 183`, `reports/INDEX.md` active 174–182); ledger unchanged (24 entries: 23 resolved, 1 invalid, 0 active); MCP graph unchanged at 4888 nodes / 11904 edges (`indexed_at: 2026-12-20T11:55:12Z`); committed on `development` as `release: rebuild APK 1.1.1+8 from aed20d0 (Report 182)` (7 ahead of `main`, not pushed).

## v2.0.0+72 (2026-11-03)

### Major Features (Sprint 64–68)
- **Google Sheets Real-Time Telemetry & Video Metadata Vault Webhook:** Live export of render metrics and video fingerprint metadata to Google Sheets via HTTP webhook integration.
- **Adaptive Keyword Chips Carousel (YouTube-Style Self-Learning):** Context-aware keyword tag suggestions with carousel UI, learning from user selection patterns.
- **Natural Context-Aware Translation Engine with Microstock Glossary:** Intelligent translation pipeline leveraging domain-specific glossary for microstock video metadata fields.
- **High-End Bento Grid Dashboard with Expanded 78dp Gauges & Live Intel Ticker:** Redesigned main dashboard with bento-grid layout, real-time processing gauges, and scrolling intel ticker for engine status.
- **Trashed File Filtering & Graceful Eviction on History Deletion:** History screen filters trashed/deleted files from listings and gracefully evicts stale entries without crash.

### Sprint 68 — Notification & FPS
- Android notification channel registration (`nra_video_processing_channel`) via native `MainActivity.kt` and Flutter plugin.
- Bootstrap 1x self-canceling notification forces OS channel registration in system settings.
- Live rendering progress dispatch (ID 101) with 2% / 1s throttle and Indonesian stage descriptions.
- Completion notification: "Ekspor Berhasil — Video siap di galeri".
- Target framerate control (24 / 30 / 60 FPS) with `SettingFpsSelectorRow` UI widget.
- FFmpeg pipeline injection: `-fps_mode cfr -r $targetFps` and zoompan `fps=$targetFps`.

### Sprint 67 — Responsive Terminal Log
- Dynamic flex-fill terminal log viewer using `Expanded` instead of fixed 120dp height.
- Stateful auto-scroll `ScrollController` jumping to `maxScrollExtent` on new log entries.
- Fallback initialization log when `terminalLogs` is null.

### Sprint 66 — Workspace Cleanup & Deployment
- Archived sprint reports 01–63 into `0ai_context/reports/archive/`.
- Generated comprehensive `INDEX.md` covering all 66 sprints.
- Release APK build with obfuscation and ADB deployment.

### Sprint 65 — Master Engine Optimization
- 100% engine load (`-threads 0`), FastStart (`-movflags +faststart`), even dimension guard.
- CFR mode (`-fps_mode cfr`), studio audio AAC 192k, PopScope back-press guard.
- Batch queue resilience, storage health guard (2 GB minimum), preset chips UI.

### Sprint 64 — Hardware Profiler & Icons
- Dynamic hardware profiling via `DeviceCapabilityService`.
- Background wakelock resilience for long renders.
- App icon branding integration.

### Earlier Sprints (01–63)
See archived reports in `0ai_context/reports/archive/` and `0ai_context/reports/INDEX.md`.
