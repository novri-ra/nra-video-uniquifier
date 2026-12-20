import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../utils/path_redactor.dart';

class MediaScannerService {
  static const MethodChannel _channel = MethodChannel(
    'id.novrira.videouniquifier/media_scanner',
  );

  /// Rejects a render that produced no data before it reaches MediaStore.
  ///
  /// A 0-byte file means FFmpeg was killed (usually OOM). Syncing it would
  /// hang the export at 99% and leave an unplayable gallery entry, so callers
  /// must fail fast instead.
  static void ensureRenderable(String filePath) {
    final file = File(filePath);
    if (!file.existsSync() || file.lengthSync() == 0) {
      throw Exception(
        'Render failed: Output file is empty (OOM/Error). '
        'Coba turunkan resolusi, kurangi efek visual, atau set LUT '
        'Intensity ke 100% lalu render ulang.',
      );
    }
  }

  /// Requests Android MediaScanner to index the file so it shows in Gallery immediately,
  /// or purge the entry from MediaStore if the file has been deleted.
  static Future<bool> scanFile(String filePath) async {
    if (!Platform.isAndroid) return true;
    try {
      final res = await _channel.invokeMethod<bool>('scanFile', {
        'path': filePath,
      });
      return res ?? false;
    } catch (e) {
      debugPrint(
        '[MediaScannerService] scanFile failed: ${redactException(e)}',
      );
      return false;
    }
  }

  /// Triggers MediaScanner to refresh index after file creation or deletion.
  static Future<bool> refreshFile(String filePath) async {
    return scanFile(filePath);
  }

  /// Launches default gallery application pointing to video content or specific file.
  static Future<bool> openGallery([String? filePath]) async {
    if (!Platform.isAndroid) return false;
    try {
      final res = await _channel.invokeMethod<bool>('openGallery', {
        'path': filePath,
      });
      return res ?? false;
    } catch (e) {
      debugPrint(
        '[MediaScannerService] openGallery failed: ${redactException(e)}',
      );
      return false;
    }
  }
}
