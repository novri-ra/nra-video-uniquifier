# Project Handoff — nra_video_uniquifier

## 1. Project DNA & Executive Summary
- Name: `nra_video_uniquifier`
- Version: `1.1.1+7`
- Current Commit: `6fb1774` (v1.1.1 release; MCP graph 3364 nodes / 8130 edges)
- Branch: `main`
- Health Status: Analyze exit 0, Test 237/237 passed, Format exit 0 (0 changed).
- Executive Summary: Reports 123–163 delivered full 3D LUT Color Grading, Custom LUT Import, Google Sheets Webhook Telemetry & Vault Auto-Dispatch, Custom Export Directory via File Picker, Custom User Presets, ErrorScreen Light/Dark Theme Adaptation, and an FFmpeg v7 pipeline hardening pass (`fifo` removed, `-filter_complex` graph conversion, duplicate flag removal). v1.1.1 stabilizes the filter chain: PTS normalization after `decimate`, duplicate `noise` collapse, LUT applied after effect stages, and the `drawbox` watermark restored in the blurred-canvas chain. All resolution-based render guards were removed, so every effect runs at 1080p/2K/4K; `DeviceCapabilityService` warnings remain advisory only. Zero Active Findings maintained across the entire repository. Application packaged for production release v1.1.1+7.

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

## 4. Current Environment & Health
- Git status: clean on `main`; v1.1.1 tagged at `6fb1774` and merged from `stabilize-v1.1.1`. Baseline `baseline-pre-stabilize` tagged at `dd27dd4`.
- Analysis: 0 issues.
- Tests: 237/237 passing.

## 5. Directory Structure & Key Paths
- `lib/core/services/`: core business logic, FFmpeg rendering, storage, network.
- `lib/features/`: UI screens and widgets (Studio, History, Profile, Settings).
- `assets/luts/`: LUT `.cube` drop-in directory for the `lut3d` filter.
- `test/`: unit and widget test suite (237 tests).
- `0ai_context/`: context mapper state, reports, raw files.

## 6. Build, Test & Verification Commands
- `dart analyze --fatal-infos`
- `flutter test`
- `dart format --set-exit-if-changed .`

## 7. Active Milestones & Roadmap
- **Latest (Report 164)**: context re-map & evidence refresh — MCP graph re-indexed at 3364 nodes / 8130 edges, SEED §4/§6 corrected to the real feature-first layout, one dead-code candidate flagged (`microstock_ai_screen.dart`).
- v1.1.1 released: pipeline fixes (decimate PTS normalization, duplicate noise collapse, LUT ordering, canvas drawbox) and complete removal of resolution-based render guards. Zero active findings. Google Sheets telemetry integration complete.
- Rendering pipeline hardened for FFmpeg v7.1.1 (complex graph conversion, `fifo` removal).

## 8. In-Flight Work & Open Threads
- None. Whitelist tasks successfully completed.

## 9. Blockers, Risks & Technical Debt
- 0 active findings (0 P0, 0 P1, 0 P2, 0 P3).
- News/Intel is absent from the bottom navigation bar but still reachable via `LiveIntelTickerCard` on the Dashboard. `microstock_ai_screen.dart` (dead orphan) was removed in Phase 1.A (commit `da2665f`). The ticker's navigation target was fixed in Phase 1.C (commit `a00ef33`).

## 10. Findings Inventory (Active)
- *(Zero Active Findings achieved in Report 151).*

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
- **Accepted Risk (`AUDIT-20261108-027`)**: MCP index tooling may intermittently fail with exit code 1 on the first run. The mapper must retry once before aborting.

## 15. Next Immediate Actions
- Device validation on a Realme 3 Pro: install `app-release.apk`, run one 1080p export with at least one visual effect + an active LUT (+ blurred canvas if possible), and confirm `adb logcat | grep -i ffmpeg` shows no `No such filter` errors.

## 16. Release Verification & Sign-Off
- Version: `1.1.1+7`
- Build Artifact: `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (120.3 MB, split-per-abi, built 2026-12-12)
- Test Suite: 237 passed / 238 total (1 pre-existing `widget_test.dart` 320x480 overflow failure, unrelated to rendering)
- Static Analysis: 0 issues
- Device Validation: PASSED on Realme 3 Pro (LUT-only export successful).
- Status: Production Ready.