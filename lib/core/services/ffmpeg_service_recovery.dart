part of 'ffmpeg_service.dart';

/// Recovers a timed-out export by moving or copying the staged output
/// to the final export directory, fallback documents, or a safe temp location.
Future<String> _recoverTimedOutExport({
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

String _recoveredFileName(String finalDestPath) {
  final name = finalDestPath.split(RegExp(r'[/\\]')).last;
  final dot = name.lastIndexOf('.');
  final base = dot > 0 ? name.substring(0, dot) : name;
  return '${base}_recovered_'
      '${DateTime.now().millisecondsSinceEpoch}.mp4';
}

Future<String?> _tryRecoverRename(File source, String destPath) async {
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

Future<String?> _tryRecoverCopy(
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
