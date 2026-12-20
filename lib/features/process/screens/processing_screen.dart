import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/uniquifier_provider.dart';
import '../../../core/services/ffmpeg_service.dart';
import '../../../core/services/user_interest_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/top_app_bar.dart';
import '../widgets/processing_log_viewer.dart';
import '../widgets/processing_radar_indicator.dart';
import '../widgets/processing_stage_tracker.dart';
import 'error_screen.dart';
import 'success_screen.dart';
import '../../../core/utils/path_redactor.dart';

class ProcessingScreen extends StatefulWidget {
  const ProcessingScreen({super.key});

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _progress = 0.05;
  int _step = 1;
  bool _isCancelled = false;
  bool _hasNativeProgress = false;
  String _liveTerminalLogs = '';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..addListener(_onProgressTick);
    _controller.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _runEngine();
    });
  }

  void _onProgressTick() {
    if (!mounted || _isCancelled || _hasNativeProgress) return;
    setState(() {
      _progress = (0.05 + (_controller.value * 0.10)).clamp(0.05, 0.15);
      _step = 1;
    });
  }

  @override
  void dispose() {
    _isCancelled = true;
    _controller.dispose();
    FfmpegService.cancel();
    super.dispose();
  }

  Future<void> _handleCancel() async {
    _isCancelled = true;
    _controller.stop();
    await FfmpegService.cancel();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _runEngine() async {
    final provider = context.read<UniquifierProvider>();
    final inputPath = provider.selectedFilePath;

    if (inputPath == null || inputPath.isEmpty) {
      debugPrint('[ProcessingScreen] Invalid or empty input video path.');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid input video path'),
          backgroundColor: AppColors.errorContainer,
          duration: Duration(seconds: 3),
        ),
      );
      Navigator.of(context).pop();
      return;
    }

    try {
      final outputPath = await _processWithNative(provider, inputPath);
      if (!mounted || _isCancelled) return;
      HapticFeedback.mediumImpact();
      provider.setLastProcessedResult(outputPath);
      _dispatchTelemetryVault(provider);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => SuccessScreen(outputPath: outputPath),
        ),
      );
    } catch (e) {
      debugPrint(
        '[ProcessingScreen] process video failed: ${redactException(e)}',
      );
      if (!mounted || _isCancelled) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ErrorScreen(errorDetails: e.toString()),
        ),
      );
    }
  }

  void _dispatchTelemetryVault(UniquifierProvider provider) {
    try {
      UserInterestService.dispatchVideoMetadataVault(
        title: provider.selectedFileName ?? 'Untitled Video Asset',
        description:
            'Processed via ${provider.activePreset} profile with anti-fingerprint evasion',
        keywords: [
          provider.activePreset,
          provider.targetResolution.label,
          provider.videoCodec.name,
        ],
        platforms: const ['Shutterstock', 'Adobe Stock', 'Freepik'],
        techSpecs:
            '${provider.fileResolution} | ${provider.targetFps} FPS | ${provider.videoCodec.name}',
        category: provider.isPortrait ? 'VERTICAL_REELS' : 'LANDSCAPE_4K',
        leadWindow: 'Q4 Commercial Window',
      );
    } catch (e) {
      // Payload carries the user's video title and keywords; type only.
      debugPrint(
        '[ProcessingScreen] telemetry dispatch failed: ${e.runtimeType}',
      );
    }
  }

  Future<String> _processWithNative(
    UniquifierProvider provider,
    String inputPath,
  ) {
    return FfmpegService.processVideo(
      inputPath: inputPath,
      removeMetadata: provider.removeMetadata,
      modifyAudio: provider.modifyAudio,
      modifyVisuals: provider.modifyVisuals,
      upscale1080p: provider.upscale1080p,
      targetResolution: provider.targetResolution,
      upscaleEngine: provider.upscaleEngine,
      videoCodec: provider.videoCodec,
      enableEnhanceAndDenoise: provider.enableEnhanceAndDenoise,
      enableDeepAntiFingerprint: provider.enableDeepAntiFingerprint,
      enableHorizontalFlip: provider.enableHorizontalFlip,
      enableAggressiveAudio: provider.enableAggressiveAudio,
      enableAutoTrim: provider.enableAutoTrim,
      isPortrait: provider.isPortrait,
      enableHardwareAcceleration: provider.hardwareAcceleration,
      enableBlurredCanvas: provider.enableBlurredCanvas,
      canvasScalePercent: provider.canvasScalePercent,
      muteOriginalAudio: provider.muteOriginalAudio,
      enableDynamicZoom: provider.enableDynamicZoom,
      enableMicroOverlay: provider.enableMicroOverlay,
      enableFrameSkip: provider.enableFrameSkip,
      enableChromaShift: provider.enableChromaShift,
      thermalThrottle: provider.thermalThrottle,
      totalDurationMs: provider.totalDurationMs,
      targetFps: provider.targetFps,
      saturationLevel: provider.saturationLevel,
      sharpeningLevel: provider.sharpeningLevel,
      cropZoomScale: provider.cropZoomScale,
      cropAnchor: provider.cropAnchor,
      introTrimOffset: provider.introTrimOffset,
      rotateAngle: provider.rotateAngle,
      activeVisualEffects: provider.activeVisualEffects,
      lutName: provider.lutName,
      lutOpacity: provider.lutOpacity,
      onProgress: (p, speed, timeMs) =>
          _handleProgress(p, speed, timeMs, provider),
      onLog: _handleEngineLog,
    );
  }

  void _handleEngineLog(String log) {
    if (!mounted || _isCancelled) return;
    setState(() {
      _liveTerminalLogs = _liveTerminalLogs.isEmpty
          ? log
          : '$_liveTerminalLogs\n$log';
      if (_liveTerminalLogs.length > 5000) {
        _liveTerminalLogs = _liveTerminalLogs.substring(
          _liveTerminalLogs.length - 4000,
        );
      }
    });
  }

  void _handleProgress(
    double p,
    double speed,
    int timeMs,
    UniquifierProvider provider,
  ) {
    if (!mounted || _isCancelled) return;
    _hasNativeProgress = true;
    if (_controller.isAnimating) _controller.stop();
    provider.updateRealtimeStats(p, speed, timeMs);
    setState(() {
      _progress = p.clamp(0.05, 0.99);
      if (_progress < 0.10) {
        _step = 1;
      } else if (_progress < 0.30) {
        _step = 2;
      } else if (_progress < 0.75) {
        _step = 3;
      } else if (_progress < 0.95) {
        _step = 4;
      } else {
        _step = 5;
      }
    });
  }

  Future<bool> _confirmCancel() async {
    final l10n = AppLocalizations.of(context);
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n?.confirmCancelTitle ?? 'Cancel Processing?'),
        content: Text(
          l10n?.confirmCancelBody ??
              'Process will be terminated and temporary files will be cleaned.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n?.continueProcess ?? 'Continue'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n?.yesCancel ?? 'Yes, Cancel'),
          ),
        ],
      ),
    );
    return shouldCancel == true;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UniquifierProvider>();
    final fileName = provider.selectedFileName ?? 'video_01.mp4';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop && await _confirmCancel()) _handleCancel();
      },
      child: Scaffold(
        appBar: const TopAppBar(),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _CentralModuleCard(
                  progress: _progress,
                  step: _step,
                  lutName: provider.lutName,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ProcessingLogViewer(
                    fileName: fileName,
                    duration: provider.duration,
                    executionTime:
                        '${provider.renderingSpeed.toStringAsFixed(1)}x speed',
                    estimatedRemaining: provider.eta,
                    terminalLogs: _liveTerminalLogs.isNotEmpty
                        ? _liveTerminalLogs
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                _ActionSection(onCancel: _handleCancel),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CentralModuleCard extends StatelessWidget {
  final double progress;
  final int step;
  final String lutName;

  const _CentralModuleCard({
    required this.progress,
    required this.step,
    required this.lutName,
  });

  String _formatLutName(String rawLut) {
    if (rawLut.isEmpty) return '';
    if (rawLut.contains('/') || rawLut.contains('\\')) {
      return rawLut.split(RegExp(r'[/\\]')).last;
    }
    return rawLut;
  }

  String _getStageDescription(double p) {
    if (p < 0.10) return 'Preparing staging environment & reading metadata...';
    if (p < 0.30) {
      return 'Applying spatial transform, micro-trim & rotation...';
    }
    if (p < 0.75) {
      return 'Rendering filtergraph & canonical sharpening...';
    }
    if (p < 0.95) {
      return 'Encoding high-fidelity video (CRF 17) & audio stream...';
    }
    return 'Syncing to public MediaStore gallery & cleaning cache...';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.surface : AppColors.white;
    final borderColor = isDark
        ? AppColors.surfaceContainerHighest
        : AppColors.hairlineBorder;
    final textColor = isDark ? AppColors.onSurface : AppColors.lightOnSurface;
    final formattedLut = _formatLutName(lutName);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          const _ModuleHeaderTag(),
          Divider(color: borderColor, height: 20),
          ProcessingRadarIndicator(progress: progress),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)?.processingVideo ??
                'Processing video...',
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _getStageDescription(progress),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.outline, fontSize: 12),
          ),
          if (formattedLut.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.mintSage.withValues(alpha: 0.15)
                        : AppColors.forestDeep.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: isDark ? AppColors.mintSage : AppColors.forestDeep,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.color_lens_outlined,
                        size: 11,
                        color: isDark
                            ? AppColors.mintSage
                            : AppColors.forestDeep,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'LUT: $formattedLut',
                        style: TextStyle(
                          color: isDark
                              ? AppColors.mintSage
                              : AppColors.forestDeep,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          ProcessingStageTracker(currentStep: step),
        ],
      ),
    );
  }
}

class _ModuleHeaderTag extends StatelessWidget {
  const _ModuleHeaderTag();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark
        ? AppColors.primaryContainer
        : AppColors.forestDeep;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'ENGINE: SANDBOX_V2',
          style: TextStyle(
            color: AppColors.outline,
            fontSize: 10,
            letterSpacing: 1,
            fontFamily: 'monospace',
          ),
        ),
        Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: activeColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              'ACTIVE',
              style: TextStyle(
                color: activeColor,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionSection extends StatelessWidget {
  final VoidCallback onCancel;
  const _ActionSection({required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.outline,
        side: const BorderSide(color: AppColors.surfaceContainerHighest),
        minimumSize: const Size.fromHeight(44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      onPressed: onCancel,
      icon: const Icon(Icons.close, size: 16),
      label: Text(
        l10n?.cancelProcessing ?? 'Cancel Processing',
        style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
      ),
    );
  }
}
