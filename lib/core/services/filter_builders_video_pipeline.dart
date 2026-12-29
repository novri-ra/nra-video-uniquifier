part of 'filter_builders.dart';

String _buildCanvasChain({
  required bool isPortrait,
  double canvasScalePercent = 95.0,
  TargetResolution targetResolution = TargetResolution.r1080p,
  required VideoVariations vars,
  bool modifyVisuals = true,
  bool enableDeepAntiFingerprint = true,
  double cropZoomScale = 1.0,
  String cropAnchor = 'center',
  double? rotateAngle,
}) {
  final (targetW, targetH) = FilterBuilders.canonicalDimensions(
    targetResolution,
    isPortrait: isPortrait,
  );
  final bgDim = '$targetW:$targetH';
  final factor = (canvasScalePercent / 100.0).clamp(0.0, 1.0);
  final fgW = ((targetW * factor) / 2).floor() * 2;
  final fgH = ((targetH * factor) / 2).floor() * 2;
  final fgDim = 'w=$fgW:h=$fgH';
  final spatialList = _buildSpatialCrop(
    vars,
    modifyVisuals,
    enableDeepAntiFingerprint,
    cropZoomScale: cropZoomScale,
    cropAnchor: cropAnchor,
    rotateAngle: rotateAngle,
  );
  final fgSpatial = spatialList.isNotEmpty ? '${spatialList.join(',')},' : '';
  return '[0:v]split=2[bg][fg];'
      '[bg]scale=$bgDim:force_original_aspect_ratio=increase,crop=$bgDim,boxblur=luma_radius=min(h\\,w)/40:luma_power=2[blurred];'
      '[fg]${fgSpatial}scale=$fgDim:force_original_aspect_ratio=decrease,scale=trunc(iw/2)*2:trunc(ih/2)*2[main];'
      '[blurred][main]overlay=(W-w)/2:(H-h)/2[outv]';
}

List<String> _buildPostCanvasFilters({
  required bool modifyVisuals,
  required bool enableHorizontalFlip,
  required bool enableEnhanceAndDenoise,
  bool enableDynamicZoom = false,
  bool enableMicroOverlay = false,
  bool enableFrameSkip = false,
  bool enableChromaShift = false,
  required bool isPortrait,
  required VideoVariations vars,
  TargetResolution targetResolution = TargetResolution.r1080p,
  bool upscale = false,
  UpscaleEngine upscaleEngine = UpscaleEngine.lanczos,
  int targetFps = 30,
  double? saturationLevel,
  double? sharpeningLevel,
}) {
  final (targetW, targetH) = FilterBuilders.canonicalDimensions(
    targetResolution,
    isPortrait: isPortrait,
  );
  final zoomDim = '${targetW}x$targetH';
  final satStr = ((saturationLevel ?? 1.0) * vars.saturation).toStringAsFixed(
    4,
  );
  final unsharpLuma = (0.6 * (sharpeningLevel ?? 1.0))
      .clamp(0.1, 2.0)
      .toStringAsFixed(2);
  final allowFrameSkip = enableFrameSkip;
  return <String>[
    if (modifyVisuals)
      'setpts=(1/${vars.speedFactor.toStringAsFixed(4)})*PTS',
    if (enableHorizontalFlip) 'hflip',
    if (enableDynamicZoom)
      "zoompan=z='1.02+0.015*sin(2*PI*it/12)':d=1:x='(iw-iw/zoom)/2*(1+0.3*sin(2*PI*it/8))':y='(ih-ih/zoom)/2*(1+0.3*cos(2*PI*it/8))':s=$zoomDim:fps=$targetFps",
    if (enableEnhanceAndDenoise && !upscale) 'hqdn3d=1.5:1.5:4:4',
    if (enableEnhanceAndDenoise) 'unsharp=3:3:$unsharpLuma:3:3:0.0',
    if (modifyVisuals)
      'colorchannelmixer=rr=0.994:rg=0.003:rb=0.003:gg=0.995:gr=0.003:gb=0.002:bb=0.994:br=0.003:bg=0.003',
    if (enableChromaShift) 'curves=${vars.curves}',
    if (modifyVisuals) 'eq=gamma=1.015:contrast=1.02:saturation=$satStr',
    if (modifyVisuals || enableMicroOverlay)
      'noise=alls=${_resolveNoiseStrength(modifyVisuals, enableMicroOverlay, vars.noiseStrength)}:allf=t+u',
    if (allowFrameSkip) 'decimate=cycle=25',
    if (allowFrameSkip) 'setpts=N/FRAME_RATE/TB',
    if (upscale)
      FilterBuilders.buildScaleFilter(
        targetResolution: targetResolution,
        isPortrait: isPortrait,
        upscaleEngine: upscaleEngine,
      )
    else
      'scale=trunc(iw/2)*2:trunc(ih/2)*2',
    'fps=$targetFps',
    'setpts=PTS-STARTPTS',
    'drawbox=x=iw-20:y=ih-20:w=10:h=10:color=white@0.05:t=fill',
    'format=yuv420p',
  ];
}

List<String> _buildSpatialCrop(
  VideoVariations vars,
  bool modifyVisuals,
  bool deep, {
  double cropZoomScale = 1.0,
  String cropAnchor = 'center',
  double? rotateAngle,
}) {
  if (!modifyVisuals) return const [];
  final List<String> list = [];
  if (cropZoomScale > 1.01) {
    final z = cropZoomScale.toStringAsFixed(2);
    final yExpr = cropAnchor == 'top'
        ? '0'
        : (cropAnchor == 'bottom' ? '(ih-oh)' : '(ih-oh)/2');
    list.add(
      'crop=w=trunc(iw/$z/2)*2:h=trunc(ih/$z/2)*2:x=trunc((iw-ow)/4)*2:y=trunc($yExpr/2)*2',
    );
  }
  if (!deep) {
    if (rotateAngle != null && rotateAngle.abs() > 0.01) {
      final rot = '${rotateAngle.toStringAsFixed(3)}*PI/180';
      list.add(
        'rotate=$rot:ow=trunc(iw*0.96/2)*2:oh=trunc(ih*0.96/2)*2:c=none',
      );
    }
    if (list.isEmpty) list.add('crop=trunc(iw*0.98/2)*2:trunc(ih*0.98/2)*2');
    return list;
  }
  final keep = (1.0 - vars.cropPercent).toStringAsFixed(4);
  final off = (vars.cropPercent / 2.0).toStringAsFixed(4);
  final effectiveRot = (rotateAngle != null && rotateAngle.abs() > 0.01)
      ? rotateAngle
      : vars.rotateAngle;
  final rot = '${effectiveRot.toStringAsFixed(3)}*PI/180';
  list.addAll([
    'crop=trunc(iw*$keep/2)*2:trunc(ih*$keep/2)*2:trunc(iw*$off/2)*2:trunc(ih*$off/2)*2',
    'rotate=$rot:ow=trunc(iw*0.96/2)*2:oh=trunc(ih*0.96/2)*2:c=none',
  ]);
  return list;
}

List<String> _buildFiltersList({
  required bool modifyVisuals,
  required bool enableDeepAntiFingerprint,
  required bool enableHorizontalFlip,
  required bool upscale,
  required TargetResolution targetResolution,
  UpscaleEngine upscaleEngine = UpscaleEngine.lanczos,
  required bool enableEnhanceAndDenoise,
  required bool isPortrait,
  bool enableDynamicZoom = false,
  bool enableMicroOverlay = false,
  bool enableFrameSkip = false,
  bool enableChromaShift = false,
  required VideoVariations vars,
  int targetFps = 30,
  double? saturationLevel,
  double? sharpeningLevel,
  double cropZoomScale = 1.0,
  String cropAnchor = 'center',
  double? rotateAngle,
}) {
  final (targetW, targetH) = FilterBuilders.canonicalDimensions(
    targetResolution,
    isPortrait: isPortrait,
  );
  final zoomDim = '${targetW}x$targetH';
  final satStr = ((saturationLevel ?? 1.0) * vars.saturation).toStringAsFixed(
    4,
  );
  final unsharpLuma = (0.6 * (sharpeningLevel ?? 1.0))
      .clamp(0.1, 2.0)
      .toStringAsFixed(2);
  final allowFrameSkip = enableFrameSkip;
  return <String>[
    if (modifyVisuals)
      'setpts=(1/${vars.speedFactor.toStringAsFixed(4)})*PTS',
    ..._buildSpatialCrop(
      vars,
      modifyVisuals,
      enableDeepAntiFingerprint,
      cropZoomScale: cropZoomScale,
      cropAnchor: cropAnchor,
      rotateAngle: rotateAngle,
    ),
    if (enableHorizontalFlip) 'hflip',
    if (enableDynamicZoom)
      "zoompan=z='1.02+0.015*sin(2*PI*it/12)':d=1:x='(iw-iw/zoom)/2*(1+0.3*sin(2*PI*it/8))':y='(ih-ih/zoom)/2*(1+0.3*cos(2*PI*it/8))':s=$zoomDim:fps=$targetFps",
    if (enableEnhanceAndDenoise && !upscale) 'hqdn3d=1.5:1.5:4:4',
    if (enableEnhanceAndDenoise) 'unsharp=3:3:$unsharpLuma:3:3:0.0',
    if (modifyVisuals)
      'colorchannelmixer=rr=0.994:rg=0.003:rb=0.003:gg=0.995:gr=0.003:gb=0.002:bb=0.994:br=0.003:bg=0.003',
    if (enableChromaShift) 'curves=${vars.curves}',
    if (modifyVisuals) 'eq=gamma=1.015:contrast=1.02:saturation=$satStr',
    if (modifyVisuals || enableMicroOverlay)
      'noise=alls=${_resolveNoiseStrength(modifyVisuals, enableMicroOverlay, vars.noiseStrength)}:allf=t+u',
    if (allowFrameSkip) 'decimate=cycle=25',
    if (allowFrameSkip) 'setpts=N/FRAME_RATE/TB',
    if (upscale)
      FilterBuilders.buildScaleFilter(
        targetResolution: targetResolution,
        isPortrait: isPortrait,
        upscaleEngine: upscaleEngine,
      )
    else
      'scale=trunc(iw/2)*2:trunc(ih/2)*2',

    // 1. Paksa konversi frame rate (CFR) setelah semua transformasi
    'fps=$targetFps',

    // 2. Reset Timestamp video ke 0 (Sinkronisasi dengan audio)
    'setpts=PTS-STARTPTS',

    // 3. Tambahkan watermark kotak kecil transparan (Anti-crash, tidak butuh font)
    'drawbox=x=iw-20:y=ih-20:w=10:h=10:color=white@0.05:t=fill',
    'format=yuv420p',
  ];
}

/// Picks a single noise strength for the combined grain stage.
///
/// Emitting two `noise` filters (visuals grain + micro overlay grain)
/// doubles the intermediate buffer and produces dirtier texture than either
/// filter alone, so the stronger of the two wins.
int _resolveNoiseStrength(
  bool modifyVisuals,
  bool enableMicroOverlay,
  int baseStrength,
) {
  if (modifyVisuals && enableMicroOverlay) {
    return baseStrength > 5 ? baseStrength : 5;
  }
  if (modifyVisuals) return baseStrength;
  return 5;
}

String _fallbackVideoFilter({
  required bool hasVisual,
  required bool hasAudio,
  required bool modifyVisuals,
  required bool upscale,
  required TargetResolution targetResolution,
  required UpscaleEngine upscaleEngine,
  required VideoCodec videoCodec,
  required bool enableEnhanceAndDenoise,
  required bool enableHorizontalFlip,
  required bool isPortrait,
  int targetFps = 30,
  double? saturationLevel,
  double? sharpeningLevel,
  String? lutPath,
  double lutOpacity = 1.0,
}) {
  final graph = FilterBuilders.buildVideoFilter(
    hasVisual: hasVisual,
    hasAudio: hasAudio,
    modifyVisuals: modifyVisuals,
    upscale: upscale,
    targetResolution: targetResolution,
    upscaleEngine: upscaleEngine,
    videoCodec: videoCodec,
    enableEnhanceAndDenoise: enableEnhanceAndDenoise,
    enableDeepAntiFingerprint: false,
    enableHorizontalFlip: enableHorizontalFlip,
    isPortrait: isPortrait,
    enableBlurredCanvas: false,
    enableDynamicZoom: false,
    enableMicroOverlay: false,
    enableFrameSkip: false,
    enableChromaShift: false,
    variations: VideoVariations.fallback,
    targetFps: targetFps,
    saturationLevel: saturationLevel,
    sharpeningLevel: sharpeningLevel,
  );
  return FilterBuilders._applyLut(graph, lutPath, lutOpacity: lutOpacity);
}
