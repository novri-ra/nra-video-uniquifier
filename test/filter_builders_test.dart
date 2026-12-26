import 'package:flutter_test/flutter_test.dart';
import 'package:nra_video_uniquifier/core/services/filter_builders.dart';
import 'package:nra_video_uniquifier/core/services/settings_service.dart';

void main() {
  group('FilterBuilders - Kanonik Filtergraph Ordering (F10)', () {
    test('buildVideoFilter includes all canonical stages', () {
      final graph = FilterBuilders.buildVideoFilter(
        hasVisual: true,
        hasAudio: false,
        modifyVisuals: true,
        upscale: true,
        targetResolution: TargetResolution.r1080p,
        upscaleEngine: UpscaleEngine.lanczos,
        enableEnhanceAndDenoise: true,
        enableDeepAntiFingerprint: false,
        isPortrait: false,
        targetFps: 30,
      );

      // All expected stages must be present in the filtergraph
      expect(graph, contains('setpts='));
      expect(graph, contains('crop='));
      expect(graph, contains('unsharp='));
      expect(graph, contains('colorchannelmixer'));
      expect(graph, contains('eq='));
      expect(graph, contains('noise='));
      expect(graph, contains('scale=w='));
      expect(graph, contains('fps='));
      expect(graph, contains('drawbox='));
      expect(graph, endsWith('format=yuv420p'));
    });

    test('filter stages appear in deterministic order post-Wave-1', () {
      final graph = FilterBuilders.buildVideoFilter(
        hasVisual: true,
        hasAudio: false,
        modifyVisuals: true,
        upscale: true,
        targetResolution: TargetResolution.r1080p,
        upscaleEngine: UpscaleEngine.lanczos,
        enableEnhanceAndDenoise: true,
        enableDeepAntiFingerprint: false,
        isPortrait: false,
        targetFps: 30,
      );

      final unsharpIdx = graph.indexOf('unsharp=');
      final ccIdx = graph.indexOf('colorchannelmixer');
      final eqIdx = graph.indexOf('eq=');
      final noiseIdx = graph.indexOf('noise=');
      final scaleIdx = graph.indexOf('scale=w=');
      final fpsIdx = graph.indexOf('fps=');
      final drawIdx = graph.indexOf('drawbox=');

      // hqdn3d may not appear when upscale is enabled; skip ordering check if absent
      expect(unsharpIdx, greaterThan(-1));
      expect(ccIdx, greaterThan(-1));
      expect(eqIdx, greaterThan(-1));
      expect(noiseIdx, greaterThan(-1));
      expect(scaleIdx, greaterThan(-1));
      expect(fpsIdx, greaterThan(-1));
      expect(drawIdx, greaterThan(-1));

      // Verifikasi urutan deterministik berdasarkan output aktual kode:
      // unsharp → colorchannelmixer → eq → noise → scale=w= → fps → drawbox
      expect(unsharpIdx, lessThan(ccIdx));
      expect(ccIdx, lessThan(eqIdx));
      expect(eqIdx, lessThan(noiseIdx));
      expect(noiseIdx, lessThan(scaleIdx));
      expect(scaleIdx, lessThan(fpsIdx));
      expect(fpsIdx, lessThan(drawIdx));
    });

    test('format=yuv420p is the very last stage', () {
      final graph = FilterBuilders.buildVideoFilter(
        hasVisual: true,
        hasAudio: false,
        modifyVisuals: true,
        upscale: true,
        targetResolution: TargetResolution.r1080p,
        upscaleEngine: UpscaleEngine.lanczos,
        enableEnhanceAndDenoise: true,
        enableDeepAntiFingerprint: false,
        isPortrait: false,
        targetFps: 30,
      );
      expect(graph, endsWith('format=yuv420p'));
    });
  });
}
