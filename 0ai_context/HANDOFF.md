# Project Handoff — nra_video_uniquifier

## 1. Project DNA & Executive Summary
- Name: `nra_video_uniquifier`
- Version: `1.1.1+7`
- Current Commit: Reports 179–180 sync commit `chore(context): deep audit and registry cleanup + catch-gate correction (Reports 179-180)` on `development` (parent `4001eb5`; code baseline `40aaa50`; 5 commits ahead of `main`; MCP graph 3364 nodes / 8130 edges).
- Branch: `development`
- Health Status: Analyze 0 issues, Test 238/238 passed, format clean; silent-catch gate = 0 empty catches (4 documented non-empty `catch (_)` fallbacks inventoried in Report 146, permitted).
- Executive Summary: Reports 123–163 delivered 3D LUT Color Grading, Custom LUT Import, telemetry, custom export, presets, theme fixes, and the FFmpeg v7 pipeline hardening. Reports 174–177 added the **LUT Intensity slider (0–100%)** with FFmpeg `split` + `lut3d` + `blend=all_mode=normal:all_opacity=X` when opacity < 1.0, a **debounced real-time preview** rendered in place under the slider, a **navigation/settings audit** with fixes (Studio = tab index 1 for Launch Studio / Batch Queue jump / Production Engine card; back button on Microstock News; inert toggles disabled), and **render-stability guards**: 0-byte output detection before export/MediaStore sync (fixes the 99% export hang) and RAM scoring re-enabled for heavy 1080p/2K/4K chains. Reports 179–180 (committed together): read-only deep audit + registry cleanup (all 228 then 229 report files registered, legacy duplicates disambiguated, active root reduced to Reports 174–180, new active finding `AUDIT-20261220-043` P2 privacy: raw `$e` reintroduced at 93 code sites) and the silent-catch gate correction (gate = empty-body catches = 0; 4 non-empty `catch (_)` fallbacks documented in Report 146). Ledger: 22 resolved, 1 invalid, 1 active.

## 2. Architecture & Core Systems
- Built on Flutter 3.47.8 / Dart 3.13.7.
- Core pipeline: UniquifierProvider -> FfmpegService + FilterBuilders -> FFmpegKit.
- Supporting services: StorageService, SettingsService, HistoryService, NotificationService, MicrostockNewsService, TranslationService, UserInterestService, ConnectivityService.

## 3. Tech Stack & Version Pinning
- Flutter SDK: 3.47.8
- Dart SDK: 3.13.7
- Packages: provider, shared_preferences, path_provider, ffmpeg_kit_flutter_new, http (dart:io), connectivity_plus, etc.
- Video engine: software encoding only (`-hwaccel none`); encoder policy is owned by `FilterBuilders.resolveVideoCodecArgs` (H.264 default `preset fast` / `crf 22` at 1080p, `preset faster` / `crf 17` at 2K/4K; H.265 opt-in with `-tag:v hvc1`). Hardware acceleration stays disabled.
- Filtergraph: every processed stream is emitted through a single `-filter_complex` graph with explicit `-map "[vout]"` / `-map "[aout]"`; `-vf` / `-af` are no longer used for rendering.
- Filtergraph stability (v1.1.1): `setpts=N/FRAME_RATE/TB` follows `decimate` before `fps`; duplicate `noise` emission is collapsed; the LUT runs after all effect stages; and the `drawbox` watermark is emitted by both the linear and blurred-canvas chains. No resolution-based render guards remain.
- Android build enforces `noCompress` for `.cube` assets to guarantee FFmpeg readability.
- LUT opacity: `lutOpacity` (0.0–1.0, persisted as `app_lut_opacity`) ≥ 0.999 keeps the legacy absolute `lut3d`; below that, `FilterBuilders._applyLut` emits `split=2` → `lut3d` on one branch → `blend=all_mode=normal:all_opacity=X` (shared by export and preview chains).
- Preview: `requestFilteredPreviewDebounced` (300 ms) renders a single frame into `preview_<ts>.jpg`; provider passes `lutOpacity` into `buildPreviewFilterChain`; `_LutOpacityPreview` renders it under the LUT slider with `ValueKey(path)`.

## 4. Current Environment & Health
- Git status: clean on `development` after the Reports 179–180 sync commit (parent `4001eb5`; code baseline `40aaa50`), 5 commits ahead of `main` (not pushed). `main` is still at `6fb1774` (v1.1.1 tag).
- Analysis: 0 issues (`dart analyze --fatal-infos`).
- Tests: 238/238 passing (`flutter test`).
- Format: clean (`dart format --output=none --set-exit-if-changed lib test`).
- MCP index: 3364 nodes / 8130 edges, indexed at 2026-12-10T01:32:04Z — predates Reports 174–180 (103 files not indexed); re-run `index_repository` for graph queries on the new code.
- Silent-catch gate (Report 180): gate counts empty-body catches `catch\s*\([^)]*\)\s*\{\s*\}` in `lib/` → 0; the 4 non-empty `catch (_)` fallbacks documented in Report 146 are inventoried and permitted, not a failure.

## 5. Directory Structure & Key Paths
- `lib/core/services/`: core business logic, FFmpeg rendering, storage, network.
- `lib/features/`: UI screens and widgets (Dashboard, Studio/Process, History, Microstock News, Profile, Settings, Navigation).
- `assets/luts/`: 32 bundled `.cube` LUT presets plus the drop-in directory for the `lut3d` filter.
- `test/`: unit and widget test suite (27 files, 238 tests).
- `0ai_context/`: context mapping files, reports (174–180 active; 86–173 plus earlier phases archived), raw evidence. Every report file is registered in `index.json`.

## 6. Build, Test & Verification Commands
- `dart analyze --fatal-infos`
- `flutter test`
- `dart format --set-exit-if-changed .`

## 7. Active Milestones & Roadmap
- **Latest (Reports 174–177)**: LUT Intensity slider + FFmpeg blend; debounced real-time preview strip; navigation bug fixes (NAV-01…04); inert settings toggles disabled (SET-01/02); 0-byte export guard and heavy-chain RAM scoring.
- **Report 179**: Read-only deep audit + registry cleanup (committed with Report 180): moved 86–94, 96–97 to `archive/legacy-pre-103/` and 164–167, 169–173 to `archive/phase9-post-v1.1.1/`; registered all 228 then 229 report files in `index.json` (now `next_report_number: 181`, 0 missing/unregistered/dupes); added active P2 finding `AUDIT-20261220-043` (raw `$e` privacy regression).
- **Report 180**: Corrected the silent-catch verification gate to the empty-catch definition (`catch\s*\([^)]*\)\s*\{\s*\}` = 0, matching Report 146 / still-resolved `AUDIT-20261108-020`); the literal `catch (_)` scan is retained as an inventory (4 non-empty fallbacks, not a gate). Documented in §14, registered Report 180 (229 entries, next 181), committed Reports 179–180, clean tree, 5 commits ahead of `main` (not pushed).
- v1.1.1 released at `6fb1774`: pipeline fixes (decimate PTS normalization, duplicate noise collapse, LUT ordering, canvas drawbox) and removal of resolution-based guards (now re-scored for heavy chains per Report 175). 1 active finding (`AUDIT-20261220-043`).
- Rendering pipeline hardened for FFmpeg v7.1.1 (complex graph conversion, `fifo` removal).

## 8. In-Flight Work & Open Threads
- None in code. Pending: install the 2026-12-12 11:03:17 `arm64-v8a` APK on the Realme 3 Pro and device-test the LUT preview slider, navigation buttons, and a heavy export (LUT opacity < 100%).
- Reports 179–180 are committed (`chore(context): deep audit and registry cleanup + catch-gate correction (Reports 179-180)`), tree clean. Next code prompt: address `AUDIT-20261220-043` (P2 privacy raw `$e`).
- `development` is 5 commits ahead of `main` and not yet pushed.

## 9. Blockers, Risks & Technical Debt
- Active findings: 1 (`AUDIT-20261220-043`, P2 privacy; ledger: 22 resolved, 1 invalid, 1 active).
- Verification gate history (resolved by Report 180): the literal `catch (_)` scan (4) is an inventory of documented non-empty fallbacks (Report 146), not a failure; the authoritative silent-catch gate is empty-body catches = 0. No code fixes were needed or made for the gate.
- Heavy-chain RAM scoring: on low-RAM devices (available RAM < 4 GB → limit 40) 1080p with blur + multiple effects + blended LUT can be blocked with an actionable Indonesian error; intended per Report 175.
- News/Intel is not in the bottom navigation bar; reachable via `LiveIntelTickerCard` on the Dashboard (`MicrostockNewsScreen` now has an in-app back button).
- Dead/legacy code kept intentionally: `history_screen.dart` (unreferenced alias), `SettingsService` background-processing getter/setter (prefs key retained after UI removal), `HardwareAccelerationCard` (renders permanently disabled switch).
- 18 Dart files exceed the 400-line guideline, including `modifiers_card.dart` (1064), `ffmpeg_service.dart` (936), `microstock_article_sheet.dart` (911), `filter_builders.dart` (879), `microstock_news_service.dart` (840), and `settings_screen.dart` (754) (pre-existing debt).

## 10. Findings Inventory (Active)
- `AUDIT-20261220-043` (P2, privacy, active): raw `$e` exception interpolation reintroduced across `lib/` after Reports 114–116 closed `AUDIT-20261108-030` — 93 code sites (12 `debugPrint` in `lib/features`, 81 in `lib/core`/other); `redactFileSystemPaths` has 1 call site (`lib/features/process/screens/error_screen.dart:202`). Latest closed resolved findings: `AUDIT-20261212-039`…`042`.

## 11. Code Snippets & Key Patterns
- `FfmpegService`: manages video rendering pipeline and multi-pass evasion filters.
- `UniquifierProvider`: centralized state container coordinating modifiers, preview, and execution.
- `lib/core/utils/path_redactor.dart`: `redactFileSystemPaths` redacts absolute filesystem paths before they reach user-visible error text.
- `lib/core/services/filter_builders.dart`: emits raw filtergraph strings only. Complex video graphs start at `[0:v]` and end at `[vout]`; complex audio graphs start at `[0:a]` and end at `[aout]`.
- `lib/core/services/ffmpeg/ffmpeg_command_builder.dart`: sole owner of `-filter_complex`, `-map`, codec, pixel format, CFR, and muxing-queue flags.
- `lib/core/services/user_interest_service.dart`: `_dispatchTelemetry` now performs HTTP POST to Google Sheets Webhook when online, with ConnectivityService guard and debugPrint error handling.

```dart
// UserInterestService._dispatchTelemetry - Google Sheets webhook dispatch
static Future<void> _dispatchTelemetry(Map<String, dynamic> payload) async {
  if (mockDispatcher != null) {
    await mockDispatcher!(payload);
    return;
  }

  if (!ConnectivityService.instance.isOnline.value) {
    return;
  }

  try {
    final urlStr = await getWebhookUrl();
    final url = Uri.parse(urlStr);
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 5);

    try {
      final request = await client.postUrl(url);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.add(utf8.encode(jsonEncode(payload)));
      final response = await request.close();
      await response.drain();
    } finally {
      client.close();
    }
  } catch (e) {
    debugPrint('[UserInterestService] telemetry dispatch failed: $e');
  }
}
```

## 12. Coding Standards & Policy Checklist
- English-only comments and docs.
- Strict privacy constraints on user paths and video identifiers.
- Zero tolerance for fatal analysis warnings or test failures.

## 13. Collaboration & Communication Guidelines
- Terse, structured reporting.
- Exact file paths and code references.

## 14. Troubleshooting & Known Gotchas
- FFmpeg native method channel requires mock handling in unit tests.
- SharedPreferences plugin binding in tests.
- Export hangs (`100 buffers queued`) on Android 15+ if hardware encoding is allowed; use software `libx264` only.
- **FFmpeg v7 gotcha**: the `fifo` filter no longer exists — never re-add it to a chain; use `-max_muxing_queue_size 4096` (declared exactly once) for queue depth.
- **FFmpeg v7 gotcha**: labelled graphs (`[outv]`, `[aout]`, `[bg]`, ...) must be passed via `-filter_complex` + `-map`, never `-vf` / `-af`.
- **LUT paths**: always normalise to forward slashes and wrap in single quotes (`lut3d='<path>'`) so Android accepts paths containing spaces.
- Telemetry data only sent when device is online; silent offline fallback preserves battery and UI responsiveness.
- **Policy Clarification (`AUDIT-20261108-028`)**: Video basenames (e.g., `video.mp4`) are explicitly permitted in `debugPrint` for diagnostic tracing, but absolute filesystem paths must strictly be redacted via `redactFileSystemPaths`.
- **Silent-catch verification gate (Report 180)**: the gate is empty-body catches in `lib/` matching `catch\s*\([^)]*\)\s*\{\s*\}`, expected **0** (matches Report 146 and the still-resolved `AUDIT-20261108-020`). Non-empty `catch (_)` fallback handlers are permitted and inventoried in Report 146 (4 sites: `filter_builders.dart:618`, `uniquifier_provider.dart:368`, `modifiers_card.dart:762`, `success_screen.dart:32`); the literal `rg -n "catch \(_\)" lib/` scan is an inventory, **not** a failure gate.
- **Accepted Risk (`AUDIT-20261108-027`)**: MCP index tooling may intermittently fail with exit code 1 on the first run. The mapper must retry once before aborting.
- **0-byte renders**: FFmpeg can exit with success while the OOM killer leaves a 0-byte file. `MediaScannerService.ensureRenderable()` throws `Render failed: Output file is empty (OOM/Error)...` after `_executeFFmpeg` and before `scanFile`; never sync an empty file to MediaStore (it hung the UI at 99%).
- **LUT blend**: only active when `lutOpacity < 0.999`; at 1.0 the absolute `lut3d` path is used. The preview service's `_appendLutIfMissing` skips appending when the chain already contains `lut3d=` to avoid double application.
- **Tab indices**: `0` = Home, `1` = Studio, `2` = History, `3` = Profile (`floating_capsule_nav_bar.dart`). Do not assume Studio is 0 or 2.

## 15. Next Immediate Actions
- Install `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (built 2026-12-12 11:03:17) on the Realme 3 Pro.
- Verify: Launch Studio button, Batch Queue "jump to studio", Production Engine card, Microstock News back button, LUT Intensity slider 0% → 50% → 100% (preview strip updates, no render spam), and a heavy 1080p export (ensure either success or the friendly RAM-guard message).
- Push `development` to origin when requested.

## 16. Release Verification & Sign-Off
- Version: `1.1.1+7`
- Build Artifact: `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (126,157,988 B, split-per-abi, built 2026-12-12 11:03:17; contains `LutOpacityPreview` and `requestFilteredPreviewDebounced` symbols in `libapp.so`)
- Test Suite: 238/238 passed
- Static Analysis: 0 issues
- Device Validation: PASSED on Realme 3 Pro for v1.1.1 (Report 171); Reports 175/177 changes pending device test.
- Reports 179–180 (committed): registry 229/229 files, 0 missing/unregistered/dupes, `next_report_number: 181`; silent-catch gate (empty-body catches) 0, 4 non-empty `catch (_)` fallbacks inventoried (not a gate).
- Status: Production Ready (pending re-validation of post-v1.1.1 changes).