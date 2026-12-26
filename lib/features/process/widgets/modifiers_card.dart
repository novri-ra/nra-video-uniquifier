import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/providers/uniquifier_provider.dart';
import '../../../../core/services/settings_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/path_redactor.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/category_accordion_card.dart';
import '../../../../shared/widgets/interactive_preview_slider.dart';
import '../../../../shared/widgets/setting_fps_selector_row.dart';
import '../../../../shared/widgets/setting_toggle_row.dart';
import 'studio_custom_sliders_card.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

class PresetChipRow extends StatefulWidget {
  final UniquifierProvider provider;
  const PresetChipRow({super.key, required this.provider});

  @override
  State<PresetChipRow> createState() => _PresetChipRowState();
}

class _PresetChipRowState extends State<PresetChipRow> {
  List<String> _customPresetNames = [];

  @override
  void initState() {
    super.initState();
    _loadCustomPresets();
  }

  @override
  void didUpdateWidget(covariant PresetChipRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.provider.activePreset != widget.provider.activePreset) {
      _loadCustomPresets();
    }
  }

  Future<void> _loadCustomPresets() async {
    final list = await SettingsService.getCustomPresets();
    if (mounted) {
      setState(() {
        _customPresetNames = list
            .map((e) => e['name'] as String? ?? '')
            .where((n) => n.isNotEmpty)
            .toList();
      });
    }
  }

  Future<void> _showSavePresetDialog(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark
              ? AppColors.surfaceContainerLow
              : Colors.white,
          title: const Text(
            'Save Custom Preset',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: TextStyle(
              color: isDark ? AppColors.onSurface : AppColors.lightOnSurface,
            ),
            decoration: const InputDecoration(
              hintText: 'Enter preset name...',
              labelText: 'Preset Name',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final trimmed = controller.text.trim();
                if (trimmed.isNotEmpty) {
                  Navigator.of(ctx).pop(trimmed);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (!context.mounted) return;
    if (name != null && name.isNotEmpty) {
      await widget.provider.saveCurrentAsPreset(name);
      await _loadCustomPresets();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Preset "$name" berhasil disimpan!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _PresetChip(
            label: 'TikTok Extreme',
            isSelected: widget.provider.activePreset == 'TikTok Extreme',
            onTap: () => widget.provider.applyPreset(
              removeMetadata: true,
              modifyAudio: true,
              modifyVisuals: true,
              upscale1080p: false,
              upscaleTarget: '1080p',

              // Maximum evasion stack
              enableEnhanceAndDenoise: false,
              enableDeepAntiFingerprint:
                  true, // (Crop 8-12%, Speed Warp, Pitch Shift)
              enableHorizontalFlip: true, // (Mirroring)
              enableAutoTrim: true, // (Trim first/last frames)
              // Blurred canvas (required for TikTok aesthetic)
              enableBlurredCanvas: true,
              canvasScalePercent: 90.0, // 90% scale (more aggressive than 95%)
              // Additional filters
              enableChromaShift: true, // (Color shift)
              enableMicroOverlay: true, // (Extra noise)
              enableAggressiveAudio: true, // (Pink noise)
              // Heavy filters (kept off to prevent phone overheating)
              enableDynamicZoom: false,
              enableFrameSkip: false,

              targetFps: 30,
              presetName: 'TikTok Extreme',
            ),
          ),
          const SizedBox(width: 6),
          // --- ADD MICROSTOCK PRESET HERE ---
          _PresetChip(
            label: 'Microstock 4K',
            isSelected: widget.provider.activePreset == 'Microstock 4K',
            onTap: () => widget.provider.applyPreset(
              removeMetadata: true, // Must be clean of EXIF/GPS
              modifyAudio: false, // Original audio unchanged
              modifyVisuals: false, // No crop or speed warp
              upscale1080p: true, // Enable upscaler
              upscaleTarget:
                  '4k', // 4K target (highest quality tier for agencies)
              enableEnhanceAndDenoise:
                  true, // Adds a clarity pass (unsharp mask)
              enableDeepAntiFingerprint: false, // Off (no evasion needed)
              enableHorizontalFlip: false,
              enableAutoTrim: false,
              enableDynamicZoom: false,
              enableChromaShift: false,
              enableMicroOverlay: false,
              enableAggressiveAudio: false,
              enableBlurredCanvas: false,
              presetName: 'Microstock 4K',
            ),
          ),
          const SizedBox(width: 6),
          _PresetChip(
            label: 'TikTok / Reels',
            isSelected: widget.provider.activePreset == 'TikTok / Reels',
            onTap: () => widget.provider.applyPreset(
              removeMetadata: true,
              modifyAudio: true,
              modifyVisuals: true,
              upscale1080p: false,
              upscaleTarget: '1080p',
              enableEnhanceAndDenoise: false,
              enableDeepAntiFingerprint: true,
              enableHorizontalFlip: true,
              enableAutoTrim: true,
              enableDynamicZoom: true,
              enableBlurredCanvas: true,
              canvasScalePercent: 95.0,
              targetFps: 30,
              presetName: 'TikTok / Reels',
            ),
          ),
          const SizedBox(width: 6),
          _PresetChip(
            label: 'Cinematic 2K/4K',
            isSelected: widget.provider.activePreset == 'Cinematic 2K/4K',
            onTap: () => widget.provider.applyPreset(
              removeMetadata: true,
              modifyAudio: true,
              modifyVisuals: true,
              upscale1080p: true,
              upscaleTarget: '2k',
              enableEnhanceAndDenoise: true,
              enableDeepAntiFingerprint: false,
              enableHorizontalFlip: false,
              enableBlurredCanvas: false,
              presetName: 'Cinematic 2K/4K',
            ),
          ),
          const SizedBox(width: 6),
          _PresetChip(
            label: 'Quick Export',
            isSelected: widget.provider.activePreset == 'Quick Export',
            onTap: () => widget.provider.applyPreset(
              removeMetadata: true,
              modifyAudio: false,
              modifyVisuals: false,
              upscale1080p: false,
              upscaleTarget: '1080p',
              enableEnhanceAndDenoise: false,
              enableDeepAntiFingerprint: false,
              enableHorizontalFlip: false,
              enableBlurredCanvas: false,
              presetName: 'Quick Export',
            ),
          ),
          for (final customName in _customPresetNames) ...[
            const SizedBox(width: 6),
            _PresetChip(
              label: customName,
              isSelected: widget.provider.activePreset == customName,
              onTap: () => widget.provider.loadCustomPreset(customName),
            ),
          ],
          const SizedBox(width: 6),
          Semantics(
            button: true,
            label: 'Simpan preset kustom',
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: Center(
                child: ActionChip(
                  avatar: const Icon(Icons.bookmark_add_outlined, size: 16),
                  label: const Text(
                    '+ Save Preset',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'monospace',
                    ),
                  ),
                  onPressed: () => _showSavePresetDialog(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _PresetChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBg = isDark ? AppColors.mintSage : AppColors.forestDeep;
    final inactiveBg = isDark
        ? AppColors.obsidianDark
        : AppColors.hairlineBorder;
    final activeText = isDark ? AppColors.obsidianBase : AppColors.white;
    final inactiveText = isDark
        ? AppColors.onSurfaceVariant
        : AppColors.lightOnSurfaceVariant;
    final borderColor = isSelected
        ? activeBg
        : (isDark ? AppColors.outlineVariant : AppColors.lightOutlineVariant);

    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Pilih LUT: $label',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Center(
          child: ActionChip(
            label: Text(
              label,
              style: TextStyle(
                color: isSelected ? activeText : inactiveText,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                fontFamily: 'monospace',
              ),
            ),
            backgroundColor: isSelected ? activeBg : inactiveBg,
            side: BorderSide(color: borderColor),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            onPressed: onTap,
          ),
        ),
      ),
    );
  }
}

class ModifiersHeader extends StatelessWidget {
  const ModifiersHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark
        ? AppColors.onSurfaceVariant
        : AppColors.lightOnSurfaceVariant;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            'PROCESSING SETTINGS',
            style: TextStyle(
              color: textColor,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              fontFamily: 'monospace',
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '15 MODIFIERS',
          style: TextStyle(
            color: textColor,
            fontSize: 10,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }
}

class ModifiersCard extends StatelessWidget {
  final UniquifierProvider provider;
  final VoidCallback onOpenAdvanced;

  const ModifiersCard({
    super.key,
    required this.provider,
    required this.onOpenAdvanced,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final coreActive =
            (provider.removeMetadata ? 1 : 0) +
            (provider.enableDeepAntiFingerprint ? 1 : 0) +
            (provider.enableAutoTrim ? 1 : 0);

        final visualActive =
            (provider.modifyVisuals ? 1 : 0) +
            (provider.upscale1080p ? 1 : 0) +
            (provider.enableEnhanceAndDenoise ? 1 : 0) +
            (provider.enableHorizontalFlip ? 1 : 0) +
            (provider.enableDynamicZoom ? 1 : 0) +
            (provider.enableFrameSkip ? 1 : 0);

        final textureActive =
            (provider.enableBlurredCanvas ? 1 : 0) +
            (provider.enableChromaShift ? 1 : 0) +
            (provider.enableMicroOverlay ? 1 : 0) +
            (provider.lutName.isNotEmpty ? 1 : 0) +
            (provider.sharpeningLevel != 1.0 ? 1 : 0) +
            (provider.saturationLevel != 1.0 ? 1 : 0);

        final audioActive =
            (provider.modifyAudio ? 1 : 0) +
            (provider.enableAggressiveAudio ? 1 : 0) +
            (provider.muteOriginalAudio ? 1 : 0);

        return Column(
          children: [
            CategoryAccordionCard(
              title: 'CORE PROTECTION',
              icon: Icons.security,
              activeCount: coreActive,
              totalCount: 3,
              initiallyExpanded: true,
              children: [
                SettingToggleRow(
                  icon: Icons.fingerprint,
                  title: 'Remove Metadata',
                  subtitle: 'Cleans GPS & device info',
                  value: provider.removeMetadata,
                  onChanged: provider.toggleRemoveMetadata,
                ),
                const Divider(
                  color: AppColors.surfaceContainerHighest,
                  height: 1,
                ),
                SettingToggleRow(
                  icon: Icons.shield_outlined,
                  title: 'Deep Evasion',
                  subtitle: '8% margin crop & 0.8° tilt',
                  value: provider.enableDeepAntiFingerprint,
                  onChanged: provider.toggleDeepAntiFingerprint,
                ),
                const Divider(
                  color: AppColors.surfaceContainerHighest,
                  height: 1,
                ),
                SettingToggleRow(
                  icon: Icons.content_cut,
                  title: 'Auto-Trim',
                  subtitle: 'Cuts 0.5s intro & outro',
                  value: provider.enableAutoTrim,
                  onChanged: provider.toggleAutoTrim,
                ),
                if (provider.enableDeepAntiFingerprint ||
                    provider.enableAutoTrim)
                  StudioCustomSlidersCard(provider: provider),
              ],
            ),
            const SizedBox(height: 8),
            CategoryAccordionCard(
              title: 'VISUAL & MOTION',
              icon: Icons.motion_photos_on,
              activeCount: visualActive,
              totalCount: 6,
              initiallyExpanded: true,
              children: [
                SettingToggleRow(
                  icon: Icons.crop,
                  title: 'Modify Visuals',
                  subtitle: 'Micro-crop & color tweak',
                  value: provider.modifyVisuals,
                  onChanged: provider.toggleModifyVisuals,
                ),
                const Divider(
                  color: AppColors.surfaceContainerHighest,
                  height: 1,
                ),
                SettingToggleRow(
                  icon: Icons.hd,
                  title: 'Upscale to ${provider.targetResolutionLabel}',
                  subtitle: provider.upscaleEngine == UpscaleEngine.neuralAi
                      ? 'Real-ESRGAN AI (${provider.targetResolutionDetails})'
                      : 'Lanczos algorithm (${provider.targetResolutionDetails})',
                  value: provider.upscale1080p,
                  onChanged: provider.toggleUpscale1080p,
                  onTapSubtitle: onOpenAdvanced,
                ),
                const Divider(
                  color: AppColors.surfaceContainerHighest,
                  height: 1,
                ),
                SettingToggleRow(
                  icon: Icons.auto_fix_high,
                  title: 'Denoise & Clarity',
                  subtitle: 'HQ denoise & unsharp mask',
                  value: provider.enableEnhanceAndDenoise,
                  onChanged: provider.toggleEnhanceAndDenoise,
                ),
                const Divider(
                  color: AppColors.surfaceContainerHighest,
                  height: 1,
                ),
                SettingToggleRow(
                  icon: Icons.flip,
                  title: 'Horizontal Flip',
                  subtitle: 'Mirrors video landmarks',
                  value: provider.enableHorizontalFlip,
                  onChanged: provider.toggleHorizontalFlip,
                ),
                const Divider(
                  color: AppColors.surfaceContainerHighest,
                  height: 1,
                ),
                SettingToggleRow(
                  icon: Icons.zoom_in,
                  title: 'Dynamic Zoom Motion',
                  subtitle: 'Continuous 1.0x-1.08x focal shift',
                  value: provider.enableDynamicZoom,
                  onChanged: provider.toggleDynamicZoom,
                ),
                const Divider(
                  color: AppColors.surfaceContainerHighest,
                  height: 1,
                ),
                SettingToggleRow(
                  icon: Icons.speed,
                  title: 'Temporal Frame Skip',
                  subtitle: 'Decimates cadence periodicity',
                  value: provider.enableFrameSkip,
                  onChanged: provider.toggleFrameSkip,
                ),
                const Divider(
                  color: AppColors.surfaceContainerHighest,
                  height: 1,
                ),
                SettingFpsSelectorRow(
                  selectedFps: provider.targetFps,
                  onChanged: provider.setTargetFps,
                ),
              ],
            ),
            const SizedBox(height: 8),
            CategoryAccordionCard(
              title: 'FRAMING & TEXTURE',
              icon: Icons.auto_awesome_mosaic,
              activeCount: textureActive,
              totalCount: 6,
              initiallyExpanded: true,
              children: [
                SettingToggleRow(
                  icon: Icons.blur_on,
                  title: 'Blurred Canvas Frame',
                  subtitle: 'Padded background blur',
                  value: provider.enableBlurredCanvas,
                  onChanged: provider.toggleBlurredCanvas,
                ),
                if (provider.enableBlurredCanvas) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    child: InteractivePreviewSlider(
                      value: provider.canvasScalePercent.clamp(70.0, 100.0),
                      min: 70.0,
                      max: 100.0,
                      divisions: 30,
                      label: '${provider.canvasScalePercent.toInt()}%',
                      parameterName: 'BLURRED CANVAS SCALE',
                      effect: PreviewEffect.canvasScale,
                      thumbnailPath: provider.thumbnailPath,
                      isPreviewRendering: provider.isPreviewRendering,
                      renderedPreviewFramePath:
                          provider.renderedPreviewFramePath,
                      onChanged: (val) {
                        provider.setCanvasScalePercent(val);
                        provider.requestFilteredPreviewDebounced();
                      },
                      onChangeEnd: (_) {
                        provider.requestFilteredPreviewDebounced(
                          immediate: true,
                        );
                      },
                    ),
                  ),
                ],
                const Divider(
                  color: AppColors.surfaceContainerHighest,
                  height: 1,
                ),
                SettingToggleRow(
                  icon: Icons.palette_outlined,
                  title: 'Film Chroma Shift',
                  subtitle: 'Matte RGB histogram curve',
                  value: provider.enableChromaShift,
                  onChanged: provider.toggleChromaShift,
                ),
                const Divider(
                  color: AppColors.surfaceContainerHighest,
                  height: 1,
                ),
                SettingToggleRow(
                  icon: Icons.grain,
                  title: 'Micro-Noise Overlay',
                  subtitle: 'Temporal noise texture overlay',
                  value: provider.enableMicroOverlay,
                  onChanged: provider.toggleMicroOverlay,
                ),
                const Divider(
                  color: AppColors.surfaceContainerHighest,
                  height: 1,
                ),
                _LutSelectorRow(
                  selectedLut: provider.lutName,
                  onChanged: (val) {
                    provider.lutName = val;
                    provider.requestFilteredPreviewDebounced(immediate: true);
                  },
                  provider: provider,
                ),

                // --- PROGRESSIVE DISCLOSURE: SHARPENING ---
                if (provider.enableEnhanceAndDenoise) ...[
                  const Divider(
                    color: AppColors.surfaceContainerHighest,
                    height: 1,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: InteractivePreviewSlider(
                      value: provider.sharpeningLevel.clamp(0.1, 2.0),
                      min: 0.1,
                      max: 2.0,
                      divisions: 19,
                      label: '${provider.sharpeningLevel.toStringAsFixed(1)}x',
                      parameterName:
                          AppLocalizations.of(context)?.sharpeningLabel ??
                          'SHARPENING INTENSITY',
                      effect: PreviewEffect.sharpening,
                      thumbnailPath: provider.thumbnailPath,
                      isPreviewRendering: provider.isPreviewRendering,
                      renderedPreviewFramePath:
                          provider.renderedPreviewFramePath,
                      onChanged: (val) {
                        provider.setSharpeningLevel(val);
                        provider.requestFilteredPreviewDebounced();
                      },
                      onChangeEnd: (_) {
                        provider.requestFilteredPreviewDebounced(
                          immediate: true,
                        );
                      },
                    ),
                  ),
                ],

                // --- PROGRESSIVE DISCLOSURE: SATURATION ---
                if (provider.modifyVisuals) ...[
                  const Divider(
                    color: AppColors.surfaceContainerHighest,
                    height: 1,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: InteractivePreviewSlider(
                      value: provider.saturationLevel.clamp(0.8, 1.3),
                      min: 0.8,
                      max: 1.3,
                      divisions: 10,
                      label: '${provider.saturationLevel.toStringAsFixed(2)}x',
                      parameterName:
                          AppLocalizations.of(context)?.saturationLabel ??
                          'SATURATION / VIBRANCE',
                      effect: PreviewEffect.saturation,
                      thumbnailPath: provider.thumbnailPath,
                      isPreviewRendering: provider.isPreviewRendering,
                      renderedPreviewFramePath:
                          provider.renderedPreviewFramePath,
                      onChanged: (val) {
                        provider.setSaturationLevel(val);
                        provider.requestFilteredPreviewDebounced();
                      },
                      onChangeEnd: (_) {
                        provider.requestFilteredPreviewDebounced(
                          immediate: true,
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            CategoryAccordionCard(
              title: 'AUDIO MASKING',
              icon: Icons.graphic_eq,
              activeCount: audioActive,
              totalCount: 3,
              initiallyExpanded: true,
              children: [
                SettingToggleRow(
                  icon: Icons.graphic_eq,
                  title: 'Modify Audio',
                  subtitle: 'Shift pitch by 0.5%',
                  value: provider.modifyAudio,
                  onChanged: provider.toggleModifyAudio,
                ),
                const Divider(
                  color: AppColors.surfaceContainerHighest,
                  height: 1,
                ),
                SettingToggleRow(
                  icon: Icons.waves,
                  title: 'Audio Masking',
                  subtitle: 'Ambient pink noise layer',
                  value: provider.enableAggressiveAudio,
                  onChanged: provider.toggleAggressiveAudio,
                ),
                const Divider(
                  color: AppColors.surfaceContainerHighest,
                  height: 1,
                ),
                SettingToggleRow(
                  icon: Icons.volume_off,
                  title: 'Mute Original Audio',
                  subtitle: 'Ducks audio for music overlay',
                  value: provider.muteOriginalAudio,
                  onChanged: provider.toggleMuteOriginalAudio,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _LutSelectorRow extends StatefulWidget {
  final String selectedLut;
  final ValueChanged<String> onChanged;
  final UniquifierProvider provider;

  const _LutSelectorRow({
    required this.selectedLut,
    required this.onChanged,
    required this.provider,
  });

  @override
  State<_LutSelectorRow> createState() => _LutSelectorRowState();
}

class _LutSelectorRowState extends State<_LutSelectorRow> {
  late final Future<List<String>> _bundledLuts = _loadBundledLuts();

  /// Discovers every bundled `.cube` under `assets/luts/` from the asset
  /// manifest so newly dropped LUT files appear without code changes.
  static Future<List<String>> _loadBundledLuts() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      return manifest
          .listAssets()
          .where(
            (asset) =>
                asset.startsWith('assets/luts/') &&
                asset.toLowerCase().endsWith('.cube'),
          )
          .map(
            (asset) => asset.substring('assets/luts/'.length, asset.length - 5),
          )
          .toList()
        ..sort();
    } catch (_) {
      return const <String>[];
    }
  }

  static String _displayName(String key) {
    final spaced = key.replaceAll(RegExp(r'[_\-]+'), ' ').trim();
    if (spaced.isEmpty) return key;
    return spaced
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? AppColors.onSurface : AppColors.lightOnSurface;
    final subColor = isDark
        ? AppColors.outline
        : AppColors.lightOnSurfaceVariant;
    final iconColor = isDark ? AppColors.mintSage : AppColors.forestDeep;

    return FutureBuilder<List<String>>(
      future: _bundledLuts,
      builder: (context, snapshot) {
        final bundled = snapshot.data ?? const <String>[];
        final selected = widget.selectedLut;
        final isCustomSelection =
            selected.isNotEmpty && !bundled.contains(selected);
        final options = <String>['', ...bundled];
        if (isCustomSelection && !options.contains(selected)) {
          options.add(selected);
        }
        final selectedValue = options.contains(selected) ? selected : '';

        String labelFor(String key) {
          if (key.isEmpty) return 'None';
          if (key == selected && isCustomSelection) {
            return 'Custom: ${key.split(Platform.pathSeparator).last}';
          }
          return _displayName(key);
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.color_lens_outlined, color: iconColor, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Color Grading LUT',
                          style: TextStyle(
                            color: titleColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '3D LUT color filter preset (.cube)',
                          style: TextStyle(color: subColor, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              InputDecorator(
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  border: OutlineInputBorder(),
                ),
                child: snapshot.connectionState == ConnectionState.waiting
                    ? const SizedBox(
                        height: 24,
                        child: Center(
                          child: SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      )
                    : DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedValue,
                          isExpanded: true,
                          isDense: true,
                          menuMaxHeight: 320,
                          style: TextStyle(color: titleColor, fontSize: 13),
                          items: options
                              .map(
                                (key) => DropdownMenuItem<String>(
                                  value: key,
                                  child: Text(
                                    labelFor(key),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) => widget.onChanged(value ?? ''),
                        ),
                      ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'LUT Intensity',
                      style: TextStyle(
                        color: titleColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${(widget.provider.lutOpacity * 100).round()}%',
                    style: TextStyle(
                      color: iconColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
              Slider(
                value: widget.provider.lutOpacity,
                min: 0.0,
                max: 1.0,
                divisions: 20,
                label: '${(widget.provider.lutOpacity * 100).round()}%',
                onChanged: selected.isEmpty
                    ? null
                    : (value) {
                        widget.provider.setLutOpacity(value);
                        // Debounced (300 ms) so a drag only renders one frame
                        // after the user pauses, never once per tick.
                        widget.provider.requestFilteredPreviewDebounced();
                      },
                onChangeEnd: selected.isEmpty
                    ? null
                    : (_) => widget.provider.requestFilteredPreviewDebounced(
                        immediate: true,
                      ),
              ),
              if (selected.isNotEmpty)
                _LutOpacityPreview(provider: widget.provider),
              const SizedBox(height: 2),
              Semantics(
                button: true,
                label: 'Impor file LUT kustom',
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: 48,
                    minWidth: 48,
                  ),
                  child: Center(
                    child: ActionChip(
                      avatar: const Icon(Icons.upload_file, size: 16),
                      label: const Text(
                        '+ Import Custom LUT...',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'monospace',
                        ),
                      ),
                      onPressed: () => _importCustomLut(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _importCustomLut(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['cube'],
      );
      if (!context.mounted) return;
      if (result == null || result.files.single.path == null) {
        return;
      }
      final absPath = result.files.single.path!;
      // Validasi ukuran file maksimal 5MB
      final fileSize = await File(absPath).length();
      if (fileSize > 5 * 1024 * 1024) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'File terlalu besar (maksimal 5MB). Ukuran: ${(fileSize / 1024 / 1024).toStringAsFixed(1)}MB',
            ),
          ),
        );
        return;
      }
      // Validasi header LUT (.cube) - baca 100 byte pertama
      final allBytes = await File(absPath).readAsBytes();
      final header = String.fromCharCodes(allBytes.sublist(0, 100));
      if (!header.contains('LUT_3D_SIZE') && !header.contains('TITLE')) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'File LUT tidak valid. Header .cube tidak ditemukan (harus berisi LUT_3D_SIZE atau TITLE).',
            ),
          ),
        );
        return;
      }
      final docsDir = await getApplicationDocumentsDirectory();
      final customDir = Directory('${docsDir.path}/custom_luts');
      if (!await customDir.exists()) {
        await customDir.create(recursive: true);
      }
      final fileName = absPath.split(Platform.pathSeparator).last;
      final savedFile = await File(absPath).copy('${customDir.path}/$fileName');
      widget.provider.lutName = savedFile.path;
      widget.provider.requestFilteredPreviewDebounced(immediate: true);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('LUT kustom berhasil diimport!')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengimpor LUT: ${redactException(e)}')),
      );
    }
  }
}

/// Live single-frame preview shown under the LUT Intensity slider.
///
/// The provider renders the frame through [FilterBuilders] using the current
/// LUT opacity; binding it here makes the intensity change visible in place
/// instead of only inside other parameter cards (Report 177).
class _LutOpacityPreview extends StatelessWidget {
  final UniquifierProvider provider;
  const _LutOpacityPreview({required this.provider});

  @override
  Widget build(BuildContext context) {
    final path = provider.renderedPreviewFramePath;
    if (path == null || !File(path).existsSync()) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 2),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.file(
              File(path),
              key: ValueKey<String>(path),
              height: 96,
              width: double.infinity,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
            if (provider.isPreviewRendering)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
          ],
        ),
      ),
    );
  }
}
