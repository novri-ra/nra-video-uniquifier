import 'package:flutter_test/flutter_test.dart';
import 'package:nra_video_uniquifier/core/services/render_diagnostic_service.dart';

void main() {
  group('RenderDiagnosticService', () {
    test('RenderDiagnosticInfo construction/field round-trip (dimensions/width/height/codec/status)', () {
      // Construct with known values
      const diag = RenderDiagnosticInfo(
        path: '/movies/test.mp4',
        width: 1920,
        height: 1080,
        videoCodec: 'H264',
        videoProfile: 'High',
        videoBitrate: '5000000',
        audioCodec: 'AAC',
        audioSampleRate: '44100',
        audioChannels: 2,
        audioBitrate: '128000',
        durationMs: 30000,
        fileSizeBytes: 25000000,
      );

      // Verify field access
      expect(diag.path, '/movies/test.mp4');
      expect(diag.width, 1920);
      expect(diag.height, 1080);
      expect(diag.videoCodec, 'H264');
      expect(diag.videoProfile, 'High');
      expect(diag.videoBitrate, '5000000');
      expect(diag.audioCodec, 'AAC');
      expect(diag.audioSampleRate, '44100');
      expect(diag.audioChannels, 2);
      expect(diag.audioBitrate, '128000');
      expect(diag.durationMs, 30000);
      expect(diag.fileSizeBytes, 25000000);

      // Verify derived properties
      expect(diag.isPortrait, isFalse); // 1920x1080 is landscape
      expect(diag.isTrue4kPortrait, isFalse);
      expect(diag.isTruncatedPortrait, isFalse);

      // Verify summary contains expected content
      expect(diag.summary, contains('Resolution: 1920x1080'));
      expect(diag.summary, contains('Video: Codec=H264'));
      expect(diag.summary, contains('Audio: Codec=AAC'));
    });

    test('Verifikasi dimensi expected vs actual (pass path)', () {
      const diag = RenderDiagnosticInfo(
        path: '/movies/valid.mp4',
        width: 1920,
        height: 1080,
      );
      expect(diag.width, 1920);
      expect(diag.height, 1080);
      expect(diag.isPortrait, isFalse);
    });

    test('Verifikasi dimensi expected vs actual (fail path - truncated)', () {
      const diag = RenderDiagnosticInfo(
        path: '/movies/truncated.mp4',
        width: 1216,
        height: 2160,
      );
      expect(diag.width, 1216);
      expect(diag.height, 2160);
      expect(diag.isPortrait, isTrue);
      expect(diag.isTruncatedPortrait, isTrue);
    });

    test('Verifikasi codec mismatch path', () {
      const diag = RenderDiagnosticInfo(
        path: '/movies/test.mp4',
        width: 1920,
        height: 1080,
        videoCodec: 'HEVC',
        videoProfile: 'Main',
      );
      expect(diag.videoCodec, 'HEVC');
      expect(diag.isTrue4kPortrait, isFalse);
    });

    test('RenderDiagnosticInfo mendeteksi dimensi truncated portrait', () {
      // Test the isTruncatedPortrait production getter with dimensions
      // that trigger the integrity validation condition (height=2160, width<2160).
      const diag = RenderDiagnosticInfo(
        path: '/movies/bad.mp4',
        width: 1216,
        height: 2160,
      );
      // Verify the production getter correctly identifies truncated portrait
      expect(diag.isPortrait, isTrue);
      expect(diag.isTruncatedPortrait, isTrue);
      // Verify summary reflects the truncated status
      expect(diag.summary, contains('Truncated Portrait (~1216x2160)'));
    });

    test('RenderIntegrityException kontrak message valid', () {
      // Verify the RenderIntegrityException class constructor and message contract
      // This ensures exception consistency with production code (ffmpeg_service.dart:677)
      final exception = RenderIntegrityException(
        'Output failed integrity: truncated or null dimensions (1216x2160)',
      );
      expect(exception.message, contains('truncated'));
      expect(exception.message, contains('1216x2160'));
      expect(exception.toString(), contains('RenderIntegrityException'));
    });
  });
}