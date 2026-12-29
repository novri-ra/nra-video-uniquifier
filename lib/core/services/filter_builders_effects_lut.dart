part of 'filter_builders.dart';

/// Builds the label-isolated effect stages for [effects]:
/// `<inLabel><effect 1>[ve1];<effect 2>[ve2];...;<effect n>[vout]`.
///
/// Every stage is isolated behind a distinct label so that `split`/`blend`
/// branches can never leak an unlabeled pad into a comma chain.
String _buildEffectSegments(
  List<UnifiedVisualEffect> effects, {
  required String inLabel,
  double canvasScalePercent = 95.0,
}) {
  final segments = <String>[];
  var currentIn = inLabel;
  for (var i = 0; i < effects.length; i++) {
    final isLast = i == effects.length - 1;
    final segment = _buildStageSegment(
      effects[i],
      inTag: currentIn,
      outTag: isLast ? '[vout]' : '[ve${i + 1}]',
      canvasScalePercent: canvasScalePercent,
    );
    if (segment.isEmpty) continue;
    segments.add(segment);
    currentIn = isLast ? '[vout]' : '[ve${i + 1}]';
  }
  return segments.join(';');
}

/// Injects the LUT immediately before the final pixel format conversion.
///
/// Backslashes are normalised to `/` because Android's FFmpeg build resolves
/// `lut3d` through a POSIX path parser.
String _applyLut(String graph, String? lutPath, {double lutOpacity = 1.0}) {
  if (lutPath == null || lutPath.isEmpty) return graph;
  final lutFilter = "lut3d='${lutPath.replaceAll('\\', '/')}'";
  final opacity = lutOpacity.clamp(0.0, 1.0);
  if (opacity >= 0.999) return _applyAbsoluteLut(graph, lutFilter);
  return _applyBlendedLut(graph, lutFilter, opacity);
}

/// Full-strength LUT: injects `lut3d` before the pixel format conversion.
String _applyAbsoluteLut(String graph, String lutFilter) {
  if (graph.endsWith('[vout]')) {
    final body = graph.substring(0, graph.length - '[vout]'.length);
    return '$body[vout_prelut];'
        '[vout_prelut]$lutFilter,format=yuv420p[vout]';
  }
  if (graph.contains('format=yuv420p')) {
    return graph.replaceFirst('format=yuv420p', '$lutFilter,format=yuv420p');
  }
  return graph.isEmpty ? lutFilter : '$graph,$lutFilter';
}

/// Partial-strength LUT: grades a copy of the stream, then blends it back
/// over the untouched base at [opacity] so the original colours survive.
String _applyBlendedLut(String graph, String lutFilter, double opacity) {
  final blend =
      'blend=all_mode=normal:all_opacity=${opacity.toStringAsFixed(2)}';
  // Complex graphs are contractually terminated by `[vout]`; re-label the
  // tail so the graded copy can be recombined with `blend`.
  if (graph.endsWith('[vout]')) {
    final head = graph.substring(0, graph.length - '[vout]'.length);
    return '$head[vlut_in];'
        '[vlut_in]split=2[vlut_base][vlut_src];'
        '[vlut_src]$lutFilter[vlut_out];'
        '[vlut_base][vlut_out]$blend,format=yuv420p[vout]';
  }
  // Any other labelled graph would need pad surgery; keep it at full
  // strength rather than emitting an invalid filtergraph.
  if (graph.startsWith('[0:v]')) return _applyAbsoluteLut(graph, lutFilter);
  final chain = _stripPixelFormatStage(graph);
  final head = chain.isEmpty ? '' : '$chain,';
  return '[0:v]$head'
      'format=yuv420p,split=2[vlut_base][vlut_src];'
      '[vlut_src]$lutFilter[vlut_out];'
      '[vlut_base][vlut_out]$blend,format=yuv420p[vout]';
}

/// Removes the trailing pixel-format conversion so the blend stage can own
/// it (a blend needs both inputs in the same pixel format).
String _stripPixelFormatStage(String graph) {
  var chain = graph.replaceAll(RegExp(r',?format=yuv420p'), '');
  chain = chain.replaceAll(RegExp(r'^[,\s]+|[,\s]+$'), '');
  return chain;
}

String _buildStageSegment(
  UnifiedVisualEffect effect, {
  String? inTag,
  String? outTag,
  double canvasScalePercent = 95.0,
  double motionEchoDelay = 0.15,
}) {
  final inPrefix = (inTag != null && inTag.isNotEmpty) ? inTag : '';
  final outSuffix = (outTag != null && outTag.isNotEmpty) ? outTag : '';

  switch (effect) {
    case UnifiedVisualEffect.none:
      return '';
    case UnifiedVisualEffect.blurredCanvas:
      final scaleFactor = (canvasScalePercent / 100.0)
          .clamp(0.70, 1.00)
          .toStringAsFixed(2);
      return '${inPrefix}split=2[bc_bg][bc_fg];'
          '[bc_bg]boxblur=luma_radius=min(h\\,w)/30:luma_power=2[bc_bl];'
          '[bc_fg]scale=iw*$scaleFactor:ih*$scaleFactor:force_original_aspect_ratio=decrease[bc_sc];'
          '[bc_bl][bc_sc]overlay=(W-w)/2:(H-h)/2$outSuffix';
    case UnifiedVisualEffect.motionEcho:
      final delay = motionEchoDelay.toStringAsFixed(3);
      const op = '0.35';
      return '${inPrefix}split=2[me_orig][me_del];'
          '[me_del]setpts=PTS+$delay/TB[me_ec];'
          '[me_orig][me_ec]blend=all_mode=addition:all_opacity=$op$outSuffix';
    case UnifiedVisualEffect.rgbSplit:
      const gDelay = '0.050';
      const bDelay = '0.100';
      return '${inPrefix}split=3[rs_r][rs_g][rs_b];'
          '[rs_r]lutrgb=g=0:b=0[rs_ro];'
          '[rs_g]lutrgb=r=0:b=0,setpts=PTS+$gDelay/TB[rs_go];'
          '[rs_b]lutrgb=r=0:g=0,setpts=PTS+$bDelay/TB[rs_bo];'
          '[rs_ro][rs_go]blend=all_mode=addition[rs_rg];'
          '[rs_rg][rs_bo]blend=all_mode=addition$outSuffix';
    case UnifiedVisualEffect.dreamyBloom:
      const s = '12.0';
      const op = '0.38';
      return '${inPrefix}split=2[db_orig][db_glow];'
          '[db_glow]gblur=sigma=$s:steps=2[db_bl];'
          '[db_orig][db_bl]blend=all_mode=screen:all_opacity=$op$outSuffix';
    case UnifiedVisualEffect.film16mm:
      return '${inPrefix}curves=vintage,colorbalance=rs=0.08:gs=-0.04:bs=-0.08:rm=0.06:gm=0.02:bm=-0.06:rh=0.04:gh=0.0:bh=-0.06,eq=contrast=1.06:saturation=0.92$outSuffix';
    case UnifiedVisualEffect.dynamicGrain:
      return '${inPrefix}noise=alls=8:allf=t+u$outSuffix';
  }
}
