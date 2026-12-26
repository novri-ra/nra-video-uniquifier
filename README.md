# NRA Video Uniquifier

Cross-platform offline video deduplication, anti-fingerprint evasion, and Lanczos3 upscaling tool built with Flutter and FFmpegKit. Modifies metadata, audio pitch, subtle visual scaling/crops, dynamic blurred canvas framing, and handles 1080p, 2K, and 4K upscaling on-device without network transmission.

## Current Release: v1.1.1 - Pipeline Fixes & Guard Removal

- Filter chain stabilized: PTS normalization after `decimate`, duplicate `noise` collapse, LUT applied after effect stages, and the `drawbox` watermark restored in the blurred-canvas chain.
- All resolution-based render guards removed: every effect and modifier now runs at 1080p, 2K, and 4K without advisory blocking. `DeviceCapabilityService` warnings remain informational only.
- Regression-locked by a resolution matrix test suite covering `r1080p`, `r2k`, and `r4k`.

---

## Key Capabilities & Features

- **Zero Network Transmission**: 100% on-device processing isolate with zero external telemetry or cloud upload.
- **Advanced Evasion Modifiers**:
  1. Metadata Strip & Hardware Profile Masquerade (iPhone/Samsung camera EXIF)
  2. Audio Frequency EQ & Spectrum Modulation
  3. Audio Tempo / Pitch Reciprocal Time-Scale Adjustment
  4. Subtle Micro-Crop Border Evasion (>= 7% margin)
  5. Micro-Tilt Rotation (with inner-box mathematical crop eliminating black letterbox corners)
  6. Color Space / Gamma / Hue Micro-Drift (+/-0.01 threshold)
  7. Horizontal Flip (`hflip`)
  8. Aggressive Audio Masking (Pink noise mixing via `amix`)
  9. Auto-Trim Seek (Trims leading 500ms and trailing margins safely)
  10. Dynamic Blurred Canvas Frame (Centered foreground over Gaussian-blurred target-scaled background)
  11. Mute Original Audio (Volume ducking to near-zero for platform background audio overlay)
  12. Dynamic Continuous Zoom (`zoompan` smooth respiratory scaling)
  13. Dynamic Frame Decimation (`fps` / frame drop cadence)
  14. Chroma Channel Shift (`colorbalance` subtle sub-channel offset)
  15. Micro-Noise Dither Overlay (`noise` grain generator preventing spatial hash matching)
- **Unified Visual Effect Suite (Multi-Select)**:
  - Users can stack multiple temporal and color effects: `Motion Echo`, `RGB Split`, `Dreamy Bloom`, `Film 16mm`, and `Dynamic Grain`.
  - High-fidelity 1-frame interactive preview slider with debounced rendering and automatic old-cache cleanup.
- **Upscale Engine**:
  - **Lanczos3 Mathematical Scaler (active)**: Fast, deterministic, hardware-friendly multi-tap sinc filter (`scale=...flags=lanczos+accurate_rnd` + unsharp in `lib/core/services/filter_builders.dart:130`).
  - **Real-ESRGAN NCNN bridge (stub, not wired)**: C++ JNI placeholder (`android/app/src/main/cpp/ncnn_sr_jni.cpp:42,54` return `true`) is not wired into rendering; model assets exist under `assets/models/` but inference is not run. See ADR "Real-ESRGAN NCNN bridge is a stub; upscale is Lanczos3".
- **Batch Processing Parity**:
  - Queue multiple videos with isolated configs. Rotation and multi-select visual effects are now fully carried over to the Batch export pipeline.
- **Scoped Storage Compliance**: 2-stage staged internal sandbox rendering (`app_flutter/cache/staged_*.mp4`) with safe atomic export to public `Movies/VideoUniquifier/` via `MediaScannerService`.
- **Android 14+ Compliance**: Uses `mediaProcessing` foreground service types for background transcoding.
- **Codebase Health**:
  - Rigorous static analysis yields 0 issues (`dart analyze --fatal-infos`).
  - See `0ai_context/reports/02-audit-deep.md` for detailed file-size diagnostics: 18 `lib/` files exceed 400 LOC, and 1 method exceeds 40 LOC. Claims of strict compliance have been updated to reflect actual codebase metrics.
  - **253 unit and widget tests passing** across 29 test files (244 Wave 0 baseline + 6 render diagnostics + 3 filter builders after import fix; 0 failures, 0 warnings).
  - Zero static analysis issues (`dart analyze --fatal-infos`).

---

## Architecture Overview

```text
                      +---------------------------------------+
                      |       Flutter UI Layer (Dark)         |
                      |  ProcessScreen | Settings | History   |
                      +-------------------+-------------------+
                                          |
                                          v
                      +---------------------------------------+
                      |   State: UniquifierProvider           |
                      |   Toggles + Presets + Multi-Effects   |
                      +-------------------+-------------------+
                                          |
                                          v
                      +---------------------------------------+
                      |         FfmpegService Engine          |
                      | Stage 1: Build Filtergraph Chain      |
                      +-------------------+-------------------+
                                          |
         +--------------------------------+--------------------------------+
         |                                                                 |
         v                                                                 v
+-----------------------------+                           +--------------------------------+
|  Internal Sandbox Storage   |                           |    Dual Upscale Strategy       |
|  cache/staged_*.mp4         |                           |  Lanczos3 (NCNN bridge stub)   |
+--------------+--------------+                           +----------------+---------------+
               |                                                           |
               +--------------------------+--------------------------------+
                                          |
                                          v
                      +---------------------------------------+
                      |   Diagnostic & Public Export Pipeline |
                      |   RenderDiagnosticService (FFprobe)   |
                      |   MediaScannerService (MediaStore)    |
                      +---------------------------------------+
```

### Filtergraph Order of Operations

```text
[0:v] (Canvas Scale / Background Blur)
  -> Spatial Crop / Micro-Tilt Rotation (Inner-box crop)
  -> Dynamic Zoompan (Smooth scale oscillation)
  -> Color Curves & EQ Balance
  -> Multi-Select Visual Effects (Motion Echo, RGB Split, etc.)
  -> Micro-Noise Grain Overlay
  -> Frame Decimation / FPS Drop
  -> Canonical Upscale (1080p / 1440p / 2160p) + Unsharp Clarity Restoration
  -> format=yuv420p [outv]
```

---

## Development & Verification

```bash
# Get dependencies
flutter pub get

# Run static analysis (0 issues enforced)
dart analyze --fatal-infos

# Run full test suite (253 tests)
flutter test

# Run application locally
flutter run
```

---

## Production Build Instructions

Compile an optimized, obfuscated, split-per-ABI release APK for Android devices:

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/app/outputs/symbols
```

Generated release artifacts in `build/app/outputs/flutter-apk/`:

- `app-arm64-v8a-release.apk` (~59 MB - standard modern 64-bit Android)
- `app-armeabi-v7a-release.apk` (~55 MB - 32-bit legacy Android)
- `app-x86_64-release.apk` (~61 MB - x86_64 emulation / tablet)

---

## Recent Updates (v1.0.4+)

- **Fixed (P1)**: Wired `activeVisualEffects` from UI directly into the FFmpeg export pipeline (WYSIWYG preview == output).
- **Fixed (P1)**: Batch Queue now forwards `rotateAngle` and `activeVisualEffects` correctly.
- **Fixed (P2)**: Added auto-purge logic for temporary `preview_*.jpg` cache files to prevent storage bloat.
- **Fixed (P2)**: Added `FOREGROUND_SERVICE_MEDIA_PROCESSING` permission and `mediaProcessing` type for Android 14+ Play Store compliance.
- **Tested (P3)**: Added unit tests for multi-select filter chaining and rotation bindings.
- **Performance**: Migrated network monitoring to `connectivity_plus` to eliminate background battery drain.
- **Performance**: Fixed FFmpeg native crash when previewing temporal visual effects.
- **UX**: Separated notification channels for silent progress updates and audible completion alerts.
- **Evasion**: Hardened anti-fingerprint filters (crop, rotation, noise, speed warp, pitch) to bypass TikTok's perceptual hashing.
- **Android**: Added `mediaProcessing` foreground service type for Android 14+ compliance.
- **Android**: Implemented R8 keep rules and `keep.xml` to ensure notification icons persist in release APKs.

---

## Documentation Index

- Architecture blueprint: `0ai_context/SEED.md`
- Active state & roadmap: `0ai_context/STATE.md`
- Sprint reports index: `0ai_context/reports/INDEX.md`
