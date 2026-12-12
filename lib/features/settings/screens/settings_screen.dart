import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/uniquifier_provider.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/settings_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../../shared/widgets/setting_fps_selector_row.dart';
import '../../../shared/widgets/setting_toggle_row.dart';
import '../../../shared/widgets/top_app_bar.dart';
import '../widgets/app_info_card.dart';
import '../widgets/codec_selector_card.dart';
import '../widgets/hardware_acceleration_card.dart';
import '../widgets/language_selector_card.dart';
import '../widgets/preset_profile_card.dart';
import '../widgets/settings_group_card.dart';
import '../widgets/theme_selector_card.dart';
import '../widgets/upscale_engine_card.dart';
import '../widgets/upscale_resolution_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _cacheSizeBytes = 0;
  bool _notificationSound = true;
  String? _customOutputPath;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final bytes = await SettingsService.getTempCacheSize();
    final sound = await SettingsService.getNotificationSound();
    final customPath = await SettingsService.getCustomOutputPath();
    if (mounted) {
      setState(() {
        _cacheSizeBytes = bytes;
        _notificationSound = sound;
        _customOutputPath = (customPath != null && customPath.isNotEmpty)
            ? customPath
            : null;
      });
    }
  }

  Future<void> _purgeCache() async {
    final mb = (_cacheSizeBytes / (1024 * 1024)).toStringAsFixed(1);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerLow,
        title: const Text('Purge cache?'),
        content: Text('Delete $mb MB of temporary files and thumbnails?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Purge'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    final freed = await SettingsService.purgeTempCache();
    final updated = await SettingsService.getTempCacheSize();
    if (!mounted) return;
    setState(() => _cacheSizeBytes = updated);
    final freedMb = (freed / (1024 * 1024)).toStringAsFixed(1);
    AppToast.show(
      context,
      message: 'Cache purged: $freedMb MB freed',
      icon: Icons.cleaning_services_outlined,
    );
  }

  Future<void> _pickExportFolder() async {
    final path = await FilePicker.platform.getDirectoryPath();
    if (path == null || !mounted) return;
    await SettingsService.setCustomOutputPath(path);
    setState(() => _customOutputPath = path);
    if (!mounted) return;
    AppToast.show(
      context,
      message: 'Export folder updated',
      icon: Icons.folder_open_rounded,
    );
  }

  Future<void> _resetExportFolder() async {
    await SettingsService.setCustomOutputPath('');
    if (!mounted) return;
    setState(() => _customOutputPath = null);
    AppToast.show(
      context,
      message: 'Export folder reset to default',
      icon: Icons.settings_backup_restore_rounded,
    );
  }

  Future<void> _toggleSound(bool val) async {
    await SettingsService.setNotificationSound(val);
    if (mounted) setState(() => _notificationSound = val);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UniquifierProvider>();
    final localeProvider = context.watch<LocaleProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: TopAppBar(
        title: (l10n?.settingsTitle ?? 'SETTINGS').toUpperCase(),
        showSettingsAction: false,
        showBackButton: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
          children: [
            ..._buildPreferencesSection(localeProvider, themeProvider, l10n),
            ..._buildPresetsAndCodecSection(provider),
            ..._buildEngineSection(provider),
            ..._buildMaintenanceSection(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPreferencesSection(
    LocaleProvider localeProvider,
    ThemeProvider themeProvider,
    AppLocalizations? l10n,
  ) {
    return [
      _SettingsSectionHeader(
        title: (l10n?.languageLabel ?? 'LANGUAGE').toUpperCase(),
        subtitle: 'Select interface language (Bahasa Indonesia / English)',
      ),
      const SizedBox(height: 8),
      LanguageSelectorCard(localeProvider: localeProvider),
      const SizedBox(height: 16),
      _SettingsSectionHeader(
        title: (l10n?.themeModeLabel ?? 'APPEARANCE & THEME').toUpperCase(),
        subtitle: 'Select application visual theme mode',
      ),
      const SizedBox(height: 8),
      SettingsGroupCard(
        title: 'THEME MODE',
        child: ThemeSelectorCard(themeProvider: themeProvider),
      ),
      const SizedBox(height: 16),
    ];
  }

  List<Widget> _buildPresetsAndCodecSection(UniquifierProvider provider) {
    return [
      const _SettingsSectionHeader(
        title: 'PRESET PROFILES',
        subtitle: 'Quick configuration templates for evasion workflows',
      ),
      const SizedBox(height: 8),
      PresetProfileCard(provider: provider),
      const SizedBox(height: 16),
      const _SettingsSectionHeader(
        title: 'VIDEO ENCODING CODEC',
        subtitle: 'Select output video codec standard for render pipeline',
      ),
      const SizedBox(height: 8),
      CodecSelectorCard(
        currentCodec: provider.videoCodec,
        onSelect: provider.setVideoCodec,
      ),
      const SizedBox(height: 16),
      const _SettingsSectionHeader(
        title: 'TARGET FRAMERATE (FPS)',
        subtitle: 'Output framerate control (-fps_mode cfr -r)',
      ),
      const SizedBox(height: 8),
      Container(
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.surfaceContainerLow
              : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.surfaceContainerHighest
                : AppColors.lightOutlineVariant,
          ),
          boxShadow: [
            if (Theme.of(context).brightness == Brightness.light)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: SettingFpsSelectorRow(
          selectedFps: provider.targetFps,
          onChanged: provider.setTargetFps,
        ),
      ),
      const SizedBox(height: 16),
    ];
  }

  List<Widget> _buildEngineSection(UniquifierProvider provider) {
    return [
      const _SettingsSectionHeader(
        title: 'DEFAULT RESOLUTION UPSCALE',
        subtitle: 'Lanczos 3-lobe anti-aliased scaling matrix',
      ),
      const SizedBox(height: 8),
      UpscaleResolutionCard(
        selectedValue: provider.selectedUpscaleTarget,
        onSelect: provider.setUpscaleTarget,
        tier: provider.deviceTier,
      ),
      const SizedBox(height: 16),
      const _SettingsSectionHeader(
        title: 'SUPER-RESOLUTION ENGINE',
        subtitle: 'Neural AI (NCNN Vulkan) or mathematical Lanczos3',
      ),
      const SizedBox(height: 8),
      UpscaleEngineCard(
        selectedEngine: provider.upscaleEngine,
        onSelect: provider.setUpscaleEngine,
      ),
      const SizedBox(height: 16),
      const _SettingsSectionHeader(
        title: 'HARDWARE ACCELERATION',
        subtitle: 'MediaCodec / OpenGL shader pipeline',
      ),
      const SizedBox(height: 8),
      const HardwareAccelerationCard(),
      const SizedBox(height: 16),
      const _SettingsSectionHeader(
        title: 'BACKGROUND & ALERTS',
        subtitle: 'Background rendering is not available yet',
      ),
      const SizedBox(height: 8),
      _BackgroundProcessingNotice(
        isDark: Theme.of(context).brightness == Brightness.dark,
      ),
      const SizedBox(height: 8),
      _AlertsSettingsCard(
        notificationSound: _notificationSound,
        onToggleSound: _toggleSound,
      ),
      const SizedBox(height: 16),
    ];
  }

  List<Widget> _buildMaintenanceSection() {
    return [
      const _SettingsSectionHeader(
        title: 'EXPORT FOLDER LOCATION',
        subtitle: 'Select the folder where processed videos are saved',
      ),
      const SizedBox(height: 8),
      _ExportFolderCard(
        currentPath: _customOutputPath,
        onPickFolder: _pickExportFolder,
        onReset: _resetExportFolder,
      ),
      const SizedBox(height: 16),
      const _SettingsSectionHeader(
        title: 'STORAGE & CACHE MAINTENANCE',
        subtitle: 'Staged input buffers and generated thumbnails',
      ),
      const SizedBox(height: 8),
      _CacheMaintenanceCard(cacheBytes: _cacheSizeBytes, onPurge: _purgeCache),
      const SizedBox(height: 16),
      const AppInfoCard(),
      const SizedBox(height: 24),
    ];
  }
}

class _SettingsSectionHeader extends StatelessWidget {
  final String title, subtitle;
  const _SettingsSectionHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? AppColors.onSurface : AppColors.lightOnSurface;
    final subColor = isDark
        ? AppColors.onSurfaceVariant
        : AppColors.lightOnSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: titleColor,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(subtitle, style: TextStyle(color: subColor, fontSize: 11)),
      ],
    );
  }
}

class _AlertsSettingsCard extends StatelessWidget {
  final bool notificationSound;
  final ValueChanged<bool> onToggleSound;

  const _AlertsSettingsCard({
    required this.notificationSound,
    required this.onToggleSound,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceContainerLow : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark
              ? AppColors.surfaceContainerHighest
              : AppColors.lightOutlineVariant,
        ),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: Column(
        children: [
          SettingToggleRow(
            icon: Icons.volume_up_outlined,
            title: 'Notification Sound',
            subtitle: 'Play completion chime on finish',
            value: notificationSound,
            onChanged: onToggleSound,
          ),
          Divider(
            height: 1,
            color: isDark
                ? AppColors.surfaceContainerHighest
                : AppColors.lightOutlineVariant,
          ),
          InkWell(
            onTap: () async {
              await NotificationService.showTestNotification();
              if (context.mounted) {
                AppToast.show(
                  context,
                  message: 'Test notification sent to system tray',
                  isError: false,
                );
              }
            },
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.notifications_active_outlined,
                    size: 20,
                    color: isDark ? AppColors.mintSage : AppColors.forestDeep,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Test Notification',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.onSurface
                                : AppColors.lightOnSurface,
                          ),
                        ),
                        Text(
                          'Send diagnostic test notification to status bar',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? AppColors.onSurfaceVariant
                                : AppColors.lightOnSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.send_rounded,
                    size: 16,
                    color: isDark ? AppColors.mintSage : AppColors.forestDeep,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExportFolderCard extends StatelessWidget {
  final String? currentPath;
  final VoidCallback onPickFolder;
  final VoidCallback onReset;

  const _ExportFolderCard({
    required this.currentPath,
    required this.onPickFolder,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? AppColors.onSurface : AppColors.lightOnSurface;
    final subColor = isDark
        ? AppColors.onSurfaceVariant
        : AppColors.lightOnSurfaceVariant;
    final accentColor = isDark ? AppColors.mintSage : AppColors.forestDeep;
    final hasCustom = currentPath != null && currentPath!.isNotEmpty;
    final displayPath = hasCustom
        ? currentPath!
        : '/storage/emulated/0/Movies/Uniquifier (default)';

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceContainerLow : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark
              ? AppColors.surfaceContainerHighest
              : AppColors.lightOutlineVariant,
        ),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: Column(
        children: [
          // Current path display row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.folder_outlined, size: 20, color: accentColor),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Export Location',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        displayPath,
                        style: TextStyle(
                          fontSize: 11,
                          color: subColor,
                          fontFamily: 'monospace',
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: isDark
                ? AppColors.surfaceContainerHighest
                : AppColors.lightOutlineVariant,
          ),
          // Pick folder button
          InkWell(
            onTap: onPickFolder,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.folder_open_rounded, size: 20, color: accentColor),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Choose Export Folder',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: titleColor,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right, size: 18, color: subColor),
                ],
              ),
            ),
          ),
          if (hasCustom) ...[
            Divider(
              height: 1,
              color: isDark
                  ? AppColors.surfaceContainerHighest
                  : AppColors.lightOutlineVariant,
            ),
            // Reset to default button
            InkWell(
              onTap: onReset,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.settings_backup_restore_rounded,
                      size: 20,
                      color: accentColor,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Reset to Default Folder',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: titleColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CacheMaintenanceCard extends StatelessWidget {
  final int cacheBytes;
  final VoidCallback onPurge;

  const _CacheMaintenanceCard({
    required this.cacheBytes,
    required this.onPurge,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mb = (cacheBytes / (1024 * 1024)).toStringAsFixed(1);
    final titleColor = isDark ? AppColors.onSurface : AppColors.lightOnSurface;
    final subColor = isDark
        ? AppColors.onSurfaceVariant
        : AppColors.lightOnSurfaceVariant;
    final btnColor = isDark ? AppColors.mintSage : AppColors.forestDeep;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.obsidianDark : AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark
              ? AppColors.outlineVariant
              : AppColors.lightOutlineVariant,
        ),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Temporary Cache',
                style: TextStyle(
                  color: titleColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$mb MB staged files & thumbnails',
                style: TextStyle(
                  color: subColor,
                  fontSize: 11,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: btnColor,
              side: BorderSide(color: btnColor),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            onPressed: onPurge,
            icon: const Icon(Icons.delete_sweep, size: 16),
            label: const Text(
              'Purge Cache',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Explains that background rendering is not implemented yet, without
/// showing a toggle the user could flip to no effect (Report 175, SET-01).
class _BackgroundProcessingNotice extends StatelessWidget {
  final bool isDark;
  const _BackgroundProcessingNotice({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final titleColor = isDark ? AppColors.onSurface : AppColors.lightOnSurface;
    final subColor = isDark
        ? AppColors.onSurfaceVariant
        : AppColors.lightOnSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceContainerLow : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark
              ? AppColors.surfaceContainerHighest
              : AppColors.lightOutlineVariant,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.work_outline, size: 18, color: subColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Background Processing',
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Coming soon - rendering runs only while the app is open',
                  style: TextStyle(color: subColor, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              border: Border.all(color: subColor),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'SOON',
              style: TextStyle(
                color: subColor,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
