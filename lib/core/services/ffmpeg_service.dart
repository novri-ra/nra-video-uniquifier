import 'dart:async';
import 'dart:io';

import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit_config.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../models/unified_effect_preset.dart';
import '../utils/variation_generator.dart';
import 'device_capability_service.dart';
import 'ffmpeg/ffmpeg_command_builder.dart';
import 'ffmpeg/ffmpeg_file_helper.dart';
import 'ffmpeg/media_probe_helper.dart';
import 'media_scanner_service.dart';
import 'notification_service.dart';
import 'render_diagnostic_service.dart';
import 'settings_service.dart';
import 'storage_service.dart';
import 'wakelock_service.dart';
import '../utils/path_redactor.dart';

export '../models/unified_effect_preset.dart';
export '../utils/variation_generator.dart';
export 'ffmpeg/ffmpeg_command_builder.dart';
export 'ffmpeg/ffmpeg_file_helper.dart';
export 'ffmpeg/ffmpeg_metadata_builder.dart';
export 'ffmpeg/media_probe_helper.dart';
export 'filter_builders.dart';
export 'render_diagnostic_service.dart';

class FfmpegService {
  static int? _activePreviewSessionId;

  static String _escapePath(String path) =>
      FfmpegCommandBuilder.escapePath(path);

  /// Builds dynamic FFmpeg command string with full anti-fingerprint filters.
  static String buildCommand({
    required String inputPath,
    required String outputPath,
    bool removeMetadata = true,
    bool modifyAudio = true,
    bool modifyVisuals = true,
    bool upscale1080p = false,
    bool? upscale,
    TargetResolution targetResolution = TargetResolution.r1080p,
    UpscaleEngine upscaleEngine = UpscaleEngine.lanczos,
    VideoCodec videoCodec = VideoCodec.h264,
    bool enableEnhanceAndDenoise = true,
    bool enableDeepAntiFingerprint = true,
    bool enableHorizontalFlip = false,
    bool enableAggressiveAudio = false,
    bool enableAutoTrim = false,
    int totalDurationMs = 0,
    bool isPortrait = false,
    bool enableHardwareAcceleration = false,
    bool enableBlurredCanvas = false,
    double canvasScalePercent = 95.0,
    bool muteOriginalAudio = false,
    bool enableDynamicZoom = false,
    bool enableMicroOverlay = false,
    bool enableFrameSkip = false,
    bool enableChromaShift = false,
    VideoVariations? variations,
    bool thermalThrottle = false,
    int? targetFps,
    double? saturationLevel,
    double? sharpeningLevel,
    double cropZoomScale = 1.0,
    String cropAnchor = 'center',
    double introTrimOffset = 0.5,
    double? rotateAngle,
    Set<UnifiedVisualEffect>? activeVisualEffects,
    String? lutPath,
    double lutOpacity = 1.0,
  }) => FfmpegCommandBuilder.buildCommand(
    inputPath: inputPath,
    outputPath: outputPath,
    removeMetadata: removeMetadata,
    modifyAudio: modifyAudio,
    modifyVisuals: modifyVisuals,
    upscale1080p: upscale1080p,
    upscale: upscale,
    targetResolution: targetResolution,
    upscaleEngine: upscaleEngine,
    videoCodec: videoCodec,
    enableEnhanceAndDenoise: enableEnhanceAndDenoise,
    enableDeepAntiFingerprint: enableDeepAntiFingerprint,
    enableHorizontalFlip: enableHorizontalFlip,
    enableAggressiveAudio: enableAggressiveAudio,
    enableAutoTrim: enableAutoTrim,
    totalDurationMs: totalDurationMs,
    isPortrait: isPortrait,
    enableHardwareAcceleration: enableHardwareAcceleration,
    enableBlurredCanvas: enableBlurredCanvas,
    canvasScalePercent: canvasScalePercent,
    muteOriginalAudio: muteOriginalAudio,
    enableDynamicZoom: enableDynamicZoom,
    enableMicroOverlay: enableMicroOverlay,
    enableFrameSkip: enableFrameSkip,
    enableChromaShift: enableChromaShift,
    variations: variations,
    thermalThrottle: thermalThrottle,
    targetFps: targetFps,
    saturationLevel: saturationLevel,
    sharpeningLevel: sharpeningLevel,
    cropZoomScale: cropZoomScale,
    cropAnchor: cropAnchor,
    introTrimOffset: introTrimOffset,
    rotateAngle: rotateAngle,
    activeVisualEffects: activeVisualEffects,
    lutPath: lutPath,
    lutOpacity: lutOpacity,
  );

  /// Cancels any currently running FFmpeg operations.
  static Future<void> cancel() async {
    try {
      await NotificationService.cancelProgressNotification();
      await FFmpegKit.cancel();
    } catch (e, stackTrace) {
      debugPrint(
        '[FfmpegService] Failed to cancel operations: ${redactException(e)}\n${redactException(stackTrace)}',
      );
    }
  }

  /// Safely copies an input video to app temp cache before feeding to native FFmpeg.
  static Future<File> stageInputFile(String inputPath) =>
      FfmpegFileHelper.stageInputFile(inputPath);

  /// Extracts 1st-frame thumbnail via lightweight FFmpeg command.
  static Future<String?> extractThumbnail(
    String inputPath, {
    String? targetPath,
  }) async {
    try {
      final inputFile = File(inputPath);
      if (!inputFile.existsSync() || inputFile.lengthSync() == 0) return null;
      final tempDir = await getTemporaryDirectory();
      final thumbPath =
          targetPath ??
          '${tempDir.path}/thumb_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final cmd =
          '-y -cpuflags 0 -ss 00:00:00.500 -i "${_escapePath(inputPath)}" '
          '-sws_flags bilinear -vf "scale=iw-2:ih-2,format=yuvj420p" '
          '-vframes 1 -q:v 2 "${_escapePath(thumbPath)}"';
      final session = await FFmpegKit.execute(cmd);
      if (ReturnCode.isSuccess(await session.getReturnCode()) &&
          File(thumbPath).existsSync()) {
        return thumbPath;
      }
    } catch (e) {
      debugPrint(
        '[FfmpegService] thumbnail failed for '
        "${inputPath.split(RegExp(r'[/\\]')).last}: ${e.runtimeType}",
      );
    }
    return null;
  }

  /// Renders a single-frame preview using ultra-fast FFmpeg extraction with applied filters.
  /// Automatically cancels any previous in-flight preview session to avoid process queue pileup.
  static Future<String?> renderFilteredPreviewFrame({
    required String inputPath,
    required String filterComplex,
    required double timestampSeconds,
    String? lutPath,
  }) async {
    try {
      final inputFile = File(inputPath);
      if (!inputFile.existsSync() || inputFile.lengthSync() == 0) return null;

      // Cancel previous preview session if currently running
      if (_activePreviewSessionId != null) {
        final prevId = _activePreviewSessionId;
        _activePreviewSessionId = null;
        try {
          await FFmpegKit.cancel(prevId);
        } catch (e) {
          debugPrint(
            '[FfmpegService] preview cancel failed: ${redactException(e)}',
          );
        }
      }

      final tempDir = await getTemporaryDirectory();
      final outputPath =
          '${tempDir.path}/preview_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final cleanFilter = _appendLutIfMissing(filterComplex.trim(), lutPath);
      final String vfOption;
      if (cleanFilter.contains(';') || cleanFilter.contains('[')) {
        if (cleanFilter.endsWith(']')) {
          final lastBracket = cleanFilter.lastIndexOf('[');
          final outLabel = cleanFilter.substring(lastBracket);
          vfOption = '-filter_complex "$cleanFilter;$outLabel scale=480:-2"';
        } else {
          vfOption = '-filter_complex "$cleanFilter,scale=480:-2"';
        }
      } else if (cleanFilter.isEmpty) {
        vfOption = '-vf "scale=480:-2"';
      } else {
        final trailing = cleanFilter.endsWith(',') ? '' : ',';
        vfOption = '-vf "$cleanFilter${trailing}scale=480:-2"';
      }

      // 🔥 PERBAIKAN: Deteksi efek temporal (Echo, RGB Split, dll)
      final hasTemporalEffect =
          cleanFilter.contains('blend') ||
          cleanFilter.contains('setpts=PTS+') ||
          cleanFilter.contains('tmix');

      // Jika efek temporal, proses 0.2 detik dan timpa gambar terakhir (-update 1).
      // Jika bukan, cukup ambil 1 frame (-vframes 1).
      final String frameArg = hasTemporalEffect
          ? '-t 0.2 -update 1'
          : '-vframes 1';

      final ssParam = timestampSeconds.toStringAsFixed(3);

      // Gunakan frameArg yang sudah dinamis
      final cmd =
          '-ss $ssParam -cpuflags 0 -i "${_escapePath(inputPath)}" $frameArg -preset ultrafast -sws_flags bilinear $vfOption -y "${_escapePath(outputPath)}"';

      final completer = Completer<String?>();
      debugPrint('[FFmpeg Audit] Executing preview: $cmd');
      final session = await FFmpegKit.executeAsync(cmd, (session) async {
        final returnCode = await session.getReturnCode();
        if (ReturnCode.isSuccess(returnCode) && File(outputPath).existsSync()) {
          if (!completer.isCompleted) completer.complete(outputPath);
        } else {
          if (!completer.isCompleted) completer.complete(null);
        }
      });

      final currentId = session.getSessionId();
      _activePreviewSessionId = currentId;

      final result = await completer.future;
      if (_activePreviewSessionId == currentId) {
        _activePreviewSessionId = null;
      }

      if (result != null) {
        _cleanupOldPreviews(result);
      }

      return result;
    } catch (e) {
      debugPrint(
        '[FfmpegService] renderFilteredPreviewFrame error: ${redactException(e)}',
      );
      return null;
    }
  }

  /// Appends the LUT stage when the caller passed a [lutPath] that the filter
  /// chain does not already contain, so preview and export never double-apply.
  static String _appendLutIfMissing(String filter, String? lutPath) {
    if (lutPath == null || lutPath.isEmpty) return filter;
    final lutFilter = "lut3d='${lutPath.replaceAll('\\', '/')}'";
    if (filter.contains('lut3d=')) return filter;
    if (filter.isEmpty) return lutFilter;

    // A trailing "[label]" means the chain ends with a labeled stream: feed it
    // into the LUT as a separate final segment.
    if (filter.endsWith(']')) {
      final label = filter.substring(filter.lastIndexOf('['));
      return '$filter;$label$lutFilter';
    }
    return '$filter,$lutFilter';
  }

  /// Deletes old preview_*.jpg files in the temp directory to prevent cache bloat.
  static void _cleanupOldPreviews(String currentPath) {
    try {
      final dir = File(currentPath).parent;
      if (!dir.existsSync()) return;

      final files = dir.listSync();
      for (final entity in files) {
        if (entity is File) {
          final filePath = entity.absolute.path;
          final fileName = filePath.split(RegExp(r'[/\\]')).last;
          // Cari file yang berawalan 'preview_' dan berekstensi '.jpg'
          if (fileName.startsWith('preview_') && fileName.endsWith('.jpg')) {
            // Jangan hapus file yang baru saja dibuat (currentPath)
            if (filePath != currentPath) {
              try {
                entity.deleteSync();
              } catch (e) {
                debugPrint(
                  '[FfmpegService] delete old preview failed for '
                  '$fileName: ${e.runtimeType}',
                );
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint(
        '[FfmpegService] cleanup old previews error: ${redactException(e)}',
      );
    }
  }

  /// Generates the target output path with collision-free timestamp pattern.
  static Future<String> generateOutputPath(String inputPath) =>
      FfmpegFileHelper.generateOutputPath(inputPath);

  @visibleForTesting
  static Future<({int durationMs, int width, int height})> probeMediaMeta(
    String path,
  ) => MediaProbeHelper.probeMediaMeta(path);

  /// Executes FFmpeg with input staging, real-time statistics, & cleanup.
  static Future<String> processVideo({
    required String inputPath,
    bool removeMetadata = true,
    bool modifyAudio = true,
    bool modifyVisuals = true,
    bool upscale1080p = false,
    bool? upscale,
    TargetResolution targetResolution = TargetResolution.r1080p,
    UpscaleEngine upscaleEngine = UpscaleEngine.lanczos,
    VideoCodec videoCodec = VideoCodec.h264,
    bool enableEnhanceAndDenoise = true,
    bool enableDeepAntiFingerprint = true,
    bool enableHorizontalFlip = false,
    bool enableAggressiveAudio = false,
    bool enableAutoTrim = false,
    bool? isPortrait,
    bool enableHardwareAcceleration = false,
    bool enableBlurredCanvas = false,
    double canvasScalePercent = 95.0,
    bool muteOriginalAudio = false,
    bool enableDynamicZoom = false,
    bool enableMicroOverlay = false,
    bool enableFrameSkip = false,
    bool enableChromaShift = false,
    bool suppressCompleteNotification = false,
    String? customOutputPath,
    bool thermalThrottle = false,
    void Function(double progress, double speed, int timeMs)? onProgress,
    void Function(String log)? onLog,
    int totalDurationMs = 0,
    int targetFps = 30,
    double? saturationLevel,
    double? sharpeningLevel,
    double cropZoomScale = 1.0,
    String cropAnchor = 'center',
    double introTrimOffset = 0.5,
    double? rotateAngle,
    Set<UnifiedVisualEffect>? activeVisualEffects,
    String? lutName,
    double lutOpacity = 1.0,
  }) async {
    if (!await StorageService.hasEnoughSpace()) {
      throw Exception(
        'Insufficient storage space (less than 1.5 GB). Please free up storage.',
      );
    }

    final guardMessage = await _memoryGuardMessage(
      targetResolution: targetResolution,
      enableDynamicZoom: enableDynamicZoom,
      enableBlurredCanvas: enableBlurredCanvas,
      enableChromaShift: enableChromaShift,
      activeVisualEffects: activeVisualEffects,
      enableDeepAntiFingerprint: enableDeepAntiFingerprint,
      enableEnhanceAndDenoise: enableEnhanceAndDenoise,
      lutOpacity: lutOpacity,
    );
    if (guardMessage != null) throw Exception(guardMessage);

    final meta = await _resolveInputMeta(
      inputPath,
      isPortrait,
      totalDurationMs,
    );
    final finalDest = customOutputPath ?? await generateOutputPath(inputPath);
    final tempDir = await getTemporaryDirectory();
    final stagedOut =
        '${tempDir.path}/staged_out_${DateTime.now().millisecondsSinceEpoch}.mp4';

    final resolvedLutPath = await FfmpegFileHelper.resolveLutPath(lutName);
    final command = buildCommand(
      inputPath: meta.effectiveInput,
      outputPath: stagedOut,
      removeMetadata: removeMetadata,
      modifyAudio: modifyAudio,
      modifyVisuals: modifyVisuals,
      upscale1080p: upscale1080p,
      upscale: upscale,
      targetResolution: targetResolution,
      upscaleEngine: upscaleEngine,
      videoCodec: videoCodec,
      enableEnhanceAndDenoise: enableEnhanceAndDenoise,
      enableDeepAntiFingerprint: enableDeepAntiFingerprint,
      enableHorizontalFlip: enableHorizontalFlip,
      enableAggressiveAudio: enableAggressiveAudio,
      enableAutoTrim: enableAutoTrim,
      totalDurationMs: meta.durationMs,
      isPortrait: meta.isPortrait,
      enableHardwareAcceleration: enableHardwareAcceleration,
      enableBlurredCanvas: enableBlurredCanvas,
      canvasScalePercent: canvasScalePercent,
      muteOriginalAudio: muteOriginalAudio,
      enableDynamicZoom: enableDynamicZoom,
      enableMicroOverlay: enableMicroOverlay,
      enableFrameSkip: enableFrameSkip,
      enableChromaShift: enableChromaShift,
      thermalThrottle: thermalThrottle,
      targetFps: targetFps,
      saturationLevel: saturationLevel,
      sharpeningLevel: sharpeningLevel,
      cropZoomScale: cropZoomScale,
      cropAnchor: cropAnchor,
      introTrimOffset: introTrimOffset,
      rotateAngle: rotateAngle,
      activeVisualEffects: activeVisualEffects,
      lutPath: resolvedLutPath,
      lutOpacity: lutOpacity,
    );

    _setupCallbacks(
      onProgress: onProgress,
      onLog: onLog,
      resolvedDurationMs: meta.durationMs,
      baseName: inputPath.split(RegExp(r'[/\\]')).last,
    );
    await NotificationService.requestPermission();
    await NotificationService.showProgressNotification(
      id: 101,
      progress: 0,
      title: 'Processing Video',
      body: 'Starting render...',
      force: true,
    );
    await WakeLockService.acquire();
    try {
      return await _executeAndExport(
        command: command,
        stagedOutputPath: stagedOut,
        effectiveInput: meta.effectiveInput,
        finalDestPath: finalDest,
        suppressCompleteNotification: suppressCompleteNotification,
      );
    } catch (e) {
      if (!suppressCompleteNotification) {
        final lang = await SettingsService.getAppLanguageCode();
        final isCancel = e.toString().toLowerCase().contains('cancel');
        final title = isCancel
            ? (lang == 'en' ? 'Export Canceled' : 'Ekspor Dibatalkan')
            : (lang == 'en' ? 'Export Failed' : 'Ekspor Gagal');
        final body = isCancel
            ? (lang == 'en'
                  ? 'Rendering was canceled'
                  : 'Proses rendering dibatalkan')
            : (lang == 'en'
                  ? 'Rendering failed'
                  : 'Terjadi kesalahan saat rendering');
        await NotificationService.showCompleteNotification(
          title: title,
          body: body,
          success: false,
        );
      }
      rethrow;
    } finally {
      await _cleanupAfterProcess(
        meta: meta,
        stagedOut: stagedOut,
        finalDest: finalDest,
        inputPath: inputPath,
        onProgress: onProgress != null,
        onLog: onLog != null,
      );
    }
  }

  static Future<void> _cleanupAfterProcess({
    required ({
      String effectiveInput,
      File? stagedFile,
      bool isPortrait,
      int durationMs,
    })
    meta,
    required String stagedOut,
    required String finalDest,
    required String inputPath,
    required bool onProgress,
    required bool onLog,
  }) async {
    await WakeLockService.release();
    if (onProgress) FFmpegKitConfig.enableStatisticsCallback(null);
    if (onLog) FFmpegKitConfig.enableLogCallback(null);
    await NotificationService.cancelProgressNotification(101);
    FfmpegFileHelper.deletePartialFile(
      stagedOut,
      sourcePath: meta.effectiveInput,
    );
    if (meta.stagedFile != null &&
        meta.stagedFile!.existsSync() &&
        meta.stagedFile!.path != finalDest &&
        meta.stagedFile!.path != inputPath) {
      try {
        meta.stagedFile!.deleteSync();
      } catch (e) {
        debugPrint(
          '[FfmpegService] delete staged file failed for '
          "${meta.stagedFile?.path.split(RegExp(r'[/\\]')).last}: "
          '${e.runtimeType}',
        );
      }
    }
  }

  static Future<
    ({String effectiveInput, File? stagedFile, bool isPortrait, int durationMs})
  >
  _resolveInputMeta(
    String inputPath,
    bool? isPortrait,
    int totalDurationMs,
  ) async {
    File? stagedFile;
    try {
      stagedFile = await stageInputFile(inputPath);
    } catch (e) {
      debugPrint(
        '[FfmpegService] stage input failed for '
        "${inputPath.split(RegExp(r'[/\\]')).last}: ${e.runtimeType}",
      );
    }
    final effectiveInput = stagedFile?.path ?? inputPath;
    final inputFile = File(effectiveInput);
    if (!inputFile.existsSync() || inputFile.lengthSync() == 0) {
      throw Exception(
        'Source video file does not exist or is empty: $inputPath',
      );
    }
    bool resolvedPortrait = isPortrait ?? false;
    int resolvedDuration = totalDurationMs;
    if (isPortrait == null || totalDurationMs <= 0) {
      final meta = await MediaProbeHelper.probeMediaMeta(effectiveInput);
      if (isPortrait == null && meta.width > 0 && meta.height > 0) {
        resolvedPortrait = meta.height > meta.width;
      }
      if (totalDurationMs <= 0 && meta.durationMs > 0) {
        resolvedDuration = meta.durationMs;
      }
    }
    return (
      effectiveInput: effectiveInput,
      stagedFile: stagedFile,
      isPortrait: resolvedPortrait,
      durationMs: resolvedDuration,
    );
  }

  /// Guards heavy filter chains against device RAM exhaustion.
  ///
  /// 1080p keeps its historical bypass for light chains, but a blended LUT or
  /// a spatial-heavy chain (zoompan / boxblur / curves and other effects) is
  /// scored against the device budget first. 2K/4K are always scored.
  static Future<String?> _memoryGuardMessage({
    required TargetResolution targetResolution,
    required bool enableDynamicZoom,
    required bool enableBlurredCanvas,
    required bool enableChromaShift,
    required Set<UnifiedVisualEffect>? activeVisualEffects,
    required bool enableDeepAntiFingerprint,
    required bool enableEnhanceAndDenoise,
    required double lutOpacity,
  }) async {
    final effects = activeVisualEffects ?? const <UnifiedVisualEffect>{};
    final effectCount = effects
        .where((effect) => effect != UnifiedVisualEffect.none)
        .length;
    final isLutBlend = lutOpacity < 0.999;
    final isHeavy =
        enableDynamicZoom ||
        enableBlurredCanvas ||
        enableChromaShift ||
        effectCount > 0 ||
        isLutBlend;
    if (targetResolution == TargetResolution.r1080p && !isHeavy) return null;

    final specs = await DeviceCapabilityService.getSpecs();
    final score =
        DeviceCapabilityService.calculateComplexityScore(
          res: targetResolution,
          activeEffectsCount: effectCount,
          enableBlurredCanvas: enableBlurredCanvas,
          enableDeepAntiFingerprint: enableDeepAntiFingerprint,
          enableEnhanceAndDenoise: enableEnhanceAndDenoise,
        ) +
        (enableDynamicZoom ? 15 : 0) +
        (enableChromaShift ? 10 : 0) +
        (isLutBlend ? 10 : 0);
    final limit = specs.maxComplexityScore;
    if (score <= limit) return null;
    return 'RAM perangkat tidak cukup untuk rantai filter ini '
        '(skor $score, batas $limit). '
        'Kurangi efek visual, matikan Dynamic Zoom / Blurred Canvas, '
        'atau set LUT Intensity ke 100%, lalu coba lagi.';
  }

  static String _stageDescription(int percent) {
    if (percent < 15) return 'Initializing & base filters...';
    if (percent < 40) return 'Visual transforms & anti-fingerprint...';
    if (percent < 80) return 'Encoding video stream & scaling...';
    return percent < 95
        ? 'Audio muxing & normalization...'
        : 'Finalizing export & gallery...';
  }

  static void _setupCallbacks({
    void Function(double progress, double speed, int timeMs)? onProgress,
    void Function(String log)? onLog,
    required int resolvedDurationMs,
    required String baseName,
  }) {
    if (onProgress != null) {
      double maxProgress = 0.0;
      FFmpegKitConfig.enableStatisticsCallback((statistics) {
        final timeMs = statistics.getTime(), speed = statistics.getSpeed();
        final rawProgress = resolvedDurationMs > 0
            ? (timeMs / resolvedDurationMs).clamp(0.0, 1.0)
            : 0.0;
        if (rawProgress > maxProgress) maxProgress = rawProgress;
        onProgress(maxProgress, speed, timeMs);
        final percent = (maxProgress * 100).toInt();
        NotificationService.showProgressNotification(
          id: 101,
          progress: percent,
          title: 'Processing Video ($percent%)',
          body: _stageDescription(percent),
        );
      });
    }
    if (onLog != null) {
      FFmpegKitConfig.enableLogCallback((log) {
        final msg = log.getMessage();
        if (msg.isNotEmpty) onLog(msg);
      });
    }
  }

  static Future<String> _executeAndExport({
    required String command,
    required String stagedOutputPath,
    required String effectiveInput,
    required String finalDestPath,
    required bool suppressCompleteNotification,
  }) async {
    final stagedRenderedPath = await _executeFFmpeg(
      command,
      stagedOutputPath,
      sourcePath: effectiveInput,
    );
    final diag = await inspectRenderedFile(stagedRenderedPath);
    if (diag != null &&
        (diag.isTruncatedPortrait ||
            diag.width == null ||
            diag.height == null)) {
      FfmpegFileHelper.deletePartialFile(
        stagedRenderedPath,
        sourcePath: effectiveInput,
      );
      throw RenderIntegrityException(
        'Output failed integrity: truncated or null dimensions (${diag.width}x${diag.height})',
      );
    }
    final exportedPath =
        await FfmpegFileHelper.exportStagedFile(
          stagedRenderedPath,
          finalDestPath,
        ).timeout(
          const Duration(seconds: 30),
          onTimeout: () => recoverTimedOutExport(
            stagedPath: stagedRenderedPath,
            finalDestPath: finalDestPath,
            sourcePath: effectiveInput,
          ),
        );
    MediaScannerService.ensureRenderable(exportedPath);
    await MediaScannerService.scanFile(exportedPath);
    if (exportedPath != stagedOutputPath) {
      FfmpegFileHelper.deletePartialFile(
        stagedOutputPath,
        sourcePath: effectiveInput,
      );
    }
    if (!suppressCompleteNotification) {
      final name = exportedPath.split(RegExp(r"[/\\]")).last;
      final lang = await SettingsService.getAppLanguageCode();
      final title = lang == 'en' ? 'Export Successful' : 'Ekspor Berhasil';
      final body = lang == 'en'
          ? 'Video ready in gallery ($name)'
          : 'Video siap di galeri ($name)';
      await NotificationService.showCompleteNotification(
        title: title,
        body: body,
        success: true,
      );
    }
    return exportedPath;
  }

  /// Inspects rendered video using FFprobe to produce diagnostic report.
  static Future<RenderDiagnosticInfo?> inspectRenderedFile(String filePath) =>
      RenderDiagnosticService.inspectRenderedFile(filePath);

  /// Recovers a render whose gallery export exceeded the 30 s budget.
  ///
  /// `File.copy` cannot be cancelled, so the original copy may still complete
  /// at [finalDestPath] after this method returns. Recovery therefore writes
  /// to a distinct `_recovered_` name and never overwrites that in-flight file.
  ///
  /// Preference order:
  /// 1. Atomic rename into the normal export directory.
  /// 2. Bounded copy into the normal export directory.
  /// 3. Atomic rename/copy into the app documents directory, which survives
  ///    [SettingsService.purgeTempCache] and OS cache eviction.
  /// 4. Rename inside the temp directory to a non-`staged_` prefix.
  ///
  /// Returns the original staged path only when every durable option fails.
  @visibleForTesting
  static Future<String> recoverTimedOutExport({
    required String stagedPath,
    required String finalDestPath,
    String? sourcePath,
    Duration copyBudget = const Duration(seconds: 10),
  }) async {
    final stagedFile = File(stagedPath);
    if (!stagedFile.existsSync()) return stagedPath;

    final recoveredName = _recoveredFileName(finalDestPath);
    final exportDir = File(finalDestPath).parent;
    final exportPath = '${exportDir.path}/$recoveredName';

    final renamedToExport = await _tryRecoverRename(stagedFile, exportPath);
    if (renamedToExport != null) {
      debugPrint(
        '[FfmpegService] export timed out after 30s; recovered render moved '
        'to the export directory',
      );
      return renamedToExport;
    }

    final copiedToExport = await _tryRecoverCopy(
      stagedFile,
      exportPath,
      copyBudget,
    );
    if (copiedToExport != null) {
      FfmpegFileHelper.deletePartialFile(stagedPath, sourcePath: sourcePath);
      debugPrint(
        '[FfmpegService] export timed out after 30s; recovered render copied '
        'to the export directory',
      );
      return copiedToExport;
    }

    try {
      final docs = await getApplicationDocumentsDirectory();
      final docsDir = Directory('${docs.path}/Movies/Uniquifier');
      await docsDir.create(recursive: true);
      final docsPath = '${docsDir.path}/$recoveredName';
      final renamedToDocs = await _tryRecoverRename(stagedFile, docsPath);
      if (renamedToDocs != null) {
        debugPrint(
          '[FfmpegService] export timed out after 30s; recovered render moved '
          'to app documents',
        );
        return renamedToDocs;
      }
      final copiedToDocs = await _tryRecoverCopy(
        stagedFile,
        docsPath,
        copyBudget,
      );
      if (copiedToDocs != null) {
        FfmpegFileHelper.deletePartialFile(stagedPath, sourcePath: sourcePath);
        debugPrint(
          '[FfmpegService] export timed out after 30s; recovered render copied '
          'to app documents',
        );
        return copiedToDocs;
      }
    } catch (e) {
      debugPrint(
        '[FfmpegService] recovered render documents fallback failed: '
        '${e.runtimeType}',
      );
    }

    // Last resort: keep the render but move it out of the `staged_` prefix so
    // startup purgeTempCache cannot delete it.
    final tempRecovered =
        '${stagedFile.parent.path}/recovered_out_'
        '${DateTime.now().millisecondsSinceEpoch}.mp4';
    final renamedInTemp = await _tryRecoverRename(stagedFile, tempRecovered);
    if (renamedInTemp != null) {
      debugPrint(
        '[FfmpegService] export timed out after 30s; render kept outside the '
        'staged_ purge prefix',
      );
      return renamedInTemp;
    }

    debugPrint(
      '[FfmpegService] export timed out after 30s; durable recovery failed, '
      'returning staged render (may be purged on next launch)',
    );
    return stagedPath;
  }

  static String _recoveredFileName(String finalDestPath) {
    final name = finalDestPath.split(RegExp(r'[/\\]')).last;
    final dot = name.lastIndexOf('.');
    final base = dot > 0 ? name.substring(0, dot) : name;
    return '${base}_recovered_'
        '${DateTime.now().millisecondsSinceEpoch}.mp4';
  }

  static Future<String?> _tryRecoverRename(File source, String destPath) async {
    try {
      final dest = File(destPath);
      if (!await dest.parent.exists()) {
        await dest.parent.create(recursive: true);
      }
      final moved = await source.rename(destPath);
      return moved.path;
    } catch (e) {
      debugPrint('[FfmpegService] recovery rename failed: ${e.runtimeType}');
      return null;
    }
  }

  static Future<String?> _tryRecoverCopy(
    File source,
    String destPath,
    Duration budget,
  ) async {
    try {
      final dest = File(destPath);
      if (!await dest.parent.exists()) {
        await dest.parent.create(recursive: true);
      }
      await source.copy(destPath).timeout(budget);
      return destPath;
    } catch (e) {
      debugPrint('[FfmpegService] recovery copy failed: ${e.runtimeType}');
      // The copy itself cannot be cancelled; best-effort remove a partial.
      try {
        final partial = File(destPath);
        if (partial.existsSync()) partial.deleteSync();
      } catch (cleanupError) {
        debugPrint(
          '[FfmpegService] recovery partial cleanup failed: '
          '${cleanupError.runtimeType}',
        );
      }
      return null;
    }
  }

  static Future<String> _executeFFmpeg(
    String command,
    String outputPath, {
    String? sourcePath,
  }) async {
    try {
      // Split the command on flag boundaries so each argument is its own
      // Logcat line; a single multi-kilobyte line gets truncated by logcat.
      debugPrint('[FFmpeg Audit] Command length: ${command.length}');
      final chunks = command.split(' -');
      for (var i = 0; i < chunks.length; i++) {
        if (i == 0) {
          debugPrint('[FFmpeg Audit] Start: ${chunks[i]}');
        } else {
          debugPrint('[FFmpeg Audit] Arg: -${chunks[i]}');
        }
      }
      final session = await FFmpegKit.execute(command);
      final returnCode = await session.getReturnCode();
      if (ReturnCode.isSuccess(returnCode)) {
        // A success exit code with 0 bytes means the encoder died silently
        // (OOM killer). Fail here instead of hanging at 99% in MediaStore.
        MediaScannerService.ensureRenderable(outputPath);
        return outputPath;
      }
      FfmpegFileHelper.deletePartialFile(outputPath, sourcePath: sourcePath);
      if (ReturnCode.isCancel(returnCode)) {
        throw Exception('FFmpeg execution was canceled');
      }

      final logs = await session.getAllLogsAsString();
      final err =
          'FFmpeg failed with code $returnCode${logs != null ? '\n$logs' : ''}';
      debugPrint(err);

      // 🛡️ OOM-aware error translation: map common exit code 1 patterns to user-friendly advice
      final lowerLogs = logs?.toLowerCase() ?? '';
      if (returnCode?.getValue() == 1) {
        final isOomPattern =
            lowerLogs.contains('out of memory') ||
            lowerLogs.contains('malloc failed') ||
            lowerLogs.contains('buffer overflow') ||
            lowerLogs.contains('queued in out') ||
            lowerLogs.contains('cannot allocate video buffer');
        if (isOomPattern) {
          throw Exception(
            'FFmpeg gagal (exit code 1): Out of Memory. '
            'Coba: (1) turunkan resolusi ke 1080p, (2) kurangi efek visual, (3) nonaktifkan audio masking, (4) gunakan device yang lebih kuat.\n'
            'Detail: $logs',
          );
        }
      }

      if (ReturnCode.isCancel(returnCode)) {
        throw Exception('FFmpeg execution was canceled');
      }

      final err2 =
          'FFmpeg failed with code $returnCode${logs != null ? '\n$logs' : ''}';
      debugPrint(err2);
      throw Exception(err2);
    } catch (e) {
      debugPrint('[FfmpegService] _executeFFmpeg error: ${redactException(e)}');
      FfmpegFileHelper.deletePartialFile(outputPath, sourcePath: sourcePath);
      rethrow;
    }
  }
}
