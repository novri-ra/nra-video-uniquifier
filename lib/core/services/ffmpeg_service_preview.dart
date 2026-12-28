part of 'ffmpeg_service.dart';

int? _activePreviewSessionId;

Future<void> _cancelOperations() async {
  try {
    await NotificationService.cancelProgressNotification();
    await FFmpegKit.cancel();
  } catch (e, stackTrace) {
    debugPrint(
      '[FfmpegService] Failed to cancel operations: ${redactException(e)}\n${redactException(stackTrace)}',
    );
  }
}

Future<String?> _extractThumbnail(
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
        '-y -cpuflags 0 -ss 00:00:00.500 -i "${FfmpegService._escapePath(inputPath)}" '
        '-sws_flags bilinear -vf "scale=iw-2:ih-2,format=yuvj420p" '
        '-vframes 1 -q:v 2 "${FfmpegService._escapePath(thumbPath)}"';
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

Future<String?> _renderFilteredPreviewFrame({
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
        '-ss $ssParam -cpuflags 0 -i "${FfmpegService._escapePath(inputPath)}" $frameArg -preset ultrafast -sws_flags bilinear $vfOption -y "${FfmpegService._escapePath(outputPath)}"';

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
String _appendLutIfMissing(String filter, String? lutPath) {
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
void _cleanupOldPreviews(String currentPath) {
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
