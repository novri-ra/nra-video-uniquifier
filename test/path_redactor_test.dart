import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nra_video_uniquifier/core/utils/path_redactor.dart';

void main() {
  group('redactFileSystemPaths', () {
    test('redacts Android public storage paths', () {
      expect(
        redactFileSystemPaths('/storage/emulated/0/Movies/out.mp4'),
        '<external storage>/...',
      );
    });

    test('redacts /data paths while keeping the preceding text', () {
      expect(
        redactFileSystemPaths('cache=/data/user/0/pkg/cache/thumb.jpg'),
        'cache=<external storage>/...',
      );
    });

    test('redacts /sdcard paths and keeps trailing text', () {
      expect(
        redactFileSystemPaths('see /sdcard/DCIM/v.mp4 now'),
        'see <external storage>/... now',
      );
    });

    test('redacts Windows drive paths', () {
      expect(
        redactFileSystemPaths(r'C:\Users\Admin\v.mp4'),
        '<external storage>/...',
      );
    });

    test('leaves plain URLs unchanged', () {
      expect(
        redactFileSystemPaths('https://news.google.com/articles/abc'),
        'https://news.google.com/articles/abc',
      );
    });

    test('leaves URL segments that look like paths unchanged', () {
      expect(
        redactFileSystemPaths('https://example.com/data/foo'),
        'https://example.com/data/foo',
      );
    });

    test('redacts a path after a colon boundary', () {
      expect(
        redactFileSystemPaths('error: /data/local/tmp/ffmpeg exited'),
        'error: <external storage>/... exited',
      );
    });

    test('does not double-redact already redacted output', () {
      expect(
        redactFileSystemPaths('<external storage>/...'),
        '<external storage>/...',
      );
    });
  });

  group('redactException', () {
    test('redacts absolute paths in FileSystemException text', () {
      const error = FileSystemException(
        'Cannot open /storage/emulated/0/Movies/out.mp4',
      );
      final redacted = redactException(error);
      expect(redacted, contains('Cannot open <external storage>/...'));
      expect(redacted, isNot(contains('/storage/emulated/0')));
    });

    test('redacts Windows drive paths in exception text', () {
      expect(
        redactException(Exception(r'failed reading C:\Users\Admin\video.mp4')),
        'Exception: failed reading <external storage>/...',
      );
    });

    test('keeps plain FormatException text intact', () {
      expect(
        redactException(const FormatException('Unexpected character')),
        'FormatException: Unexpected character',
      );
    });

    test('keeps plain messages without paths intact', () {
      expect(
        redactException(Exception('network timeout')),
        'Exception: network timeout',
      );
    });

    test('redacts inner SDK probe error before debug logging', () {
      final innerError = Exception(
        'cannot read API level from /data/local/tmp/os_release',
      );
      final logLine =
          '[HistoryService] sdk version probe failed: '
          '${redactException(innerError)}';
      expect(logLine, contains('<external storage>/...'));
      expect(logLine, isNot(contains('/data/local/tmp/os_release')));
    });

    test('redacts custom LUT import error shown in SnackBar copy', () {
      const error = FileSystemException(
        'Cannot copy /storage/emulated/0/Download/custom.cube',
      );
      final message = 'Gagal mengimpor LUT: ${redactException(error)}';
      expect(message, startsWith('Gagal mengimpor LUT: '));
      expect(message, contains('<external storage>/...'));
      expect(
        message,
        isNot(contains('/storage/emulated/0/Download/custom.cube')),
      );
    });
  });
}
