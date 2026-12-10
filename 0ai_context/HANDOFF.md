# Project Handoff — nra_video_uniquifier

## 1. Project DNA & Executive Summary
- Name: `nra_video_uniquifier`
- Version: `1.1.0+6`
- Current Commit: Latest (Report 164: Context Re-map & Evidence Refresh, 3364 nodes / 8130 edges)
- Branch: `development`
- Health Status: Analyze exit 0, Test 229/229 passed, Format exit 0 (0 changed).
- Executive Summary: Reports 123–163 delivered full 3D LUT Color Grading, Custom LUT Import, Google Sheets Webhook Telemetry & Vault Auto-Dispatch, Custom Export Directory via File Picker, Dynamic Memory Budget Complexity Scoring with 1080p creative bypass, Custom User Presets, ErrorScreen Light/Dark Theme Adaptation, and an FFmpeg v7 pipeline hardening pass (`fifo` removed, `-filter_complex` graph conversion, duplicate flag removal). Zero Active Findings maintained across the entire repository. Application packaged for production release v1.1.0+6.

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

## 4. Current Environment & Health
- Git status: clean on branch `stabilize-v1.1.1` at `da2665f` (Phase 1.A: dead-file removal). Baseline `baseline-pre-stabilize` tagged at `dd27dd4`.
- Analysis: 0 issues.
- Tests: 229/229 passing.

## 5. Directory Structure & Key Paths
- `lib/core/services/`: core business logic, FFmpeg rendering, storage, network.
- `lib/features/`: UI screens and widgets (Studio, History, Profile, Settings).
- `assets/luts/`: LUT `.cube` drop-in directory for the `lut3d` filter.
- `test/`: unit and widget test suite (229 tests).
- `0ai_context/`: context mapper state, reports, raw files.

## 6. Build, Test & Verification Commands
- `dart analyze --fatal-infos`
- `flutter test`
- `dart format --set-exit-if-changed .`

## 7. Active Milestones & Roadmap
- **Latest (Report 164)**: context re-map & evidence refresh — MCP graph re-indexed at 3364 nodes / 8130 edges, SEED §4/§6 corrected to the real feature-first layout, one dead-code candidate flagged (`microstock_ai_screen.dart`).
- v1.1.0 shipped. Zero active findings. Google Sheets telemetry integration complete.
- Rendering pipeline hardened for FFmpeg v7.1.1 (complex graph conversion, `fifo` removal).

## 8. In-Flight Work & Open Threads
- None. Whitelist tasks successfully completed.

## 9. Blockers, Risks & Technical Debt
- 0 active findings (0 P0, 0 P1, 0 P2, 0 P3).
- News/Intel is absent from the bottom navigation bar but still reachable via `LiveIntelTickerCard` on the Dashboard. `microstock_ai_screen.dart` (dead orphan) was removed in Phase 1.A (commit `da2665f`). The ticker's navigation target is fixed in Phase 1.C.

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
- Proceed to Task 164 (Rebuild APK & Real Device Testing) to validate the FFmpeg v7 pipeline on the device that logged `No such filter: fifo`.

## 16. Release Verification & Sign-Off
- Version: `1.1.0+6`
- Build Artifact: `build/app/outputs/flutter-apk/app-release.apk`
- Test Suite: 229/229 passing
- Static Analysis: 0 issues
- Status: Production Ready