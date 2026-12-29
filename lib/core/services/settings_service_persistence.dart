part of 'settings_service.dart';

Future<bool> _getBool(String key, bool fallback) async =>
    (await SharedPreferences.getInstance()).getBool(key) ?? fallback;

Future<void> _setBool(String key, bool value) async =>
    (await SharedPreferences.getInstance()).setBool(key, value);

Future<double> _getSharpeningLevel() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getDouble(SettingsService.keySharpeningLevel) ?? 1.0;
}

Future<void> _setSharpeningLevel(double val) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setDouble(SettingsService.keySharpeningLevel, val);
}

Future<double> _getSaturationLevel() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getDouble(SettingsService.keySaturationLevel) ?? 1.0;
}

Future<void> _setSaturationLevel(double val) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setDouble(SettingsService.keySaturationLevel, val);
}

Future<double> _getRotateAngle() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getDouble(SettingsService.keyRotateAngle) ?? 0.0;
}

Future<void> _setRotateAngle(double val) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setDouble(SettingsService.keyRotateAngle, val);
}

Future<int> _getTargetFps() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getInt(SettingsService.keyTargetFps) ?? 30;
}

Future<void> _setTargetFps(int fps) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt(SettingsService.keyTargetFps, fps);
}

Future<String> _getAppLanguageCode() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(SettingsService.keyAppLocale) ?? 'en';
}

Future<void> _setAppLanguageCode(String code) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(SettingsService.keyAppLocale, code);
}

Future<String> _getThemeMode() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(SettingsService.keyAppTheme) ?? 'system';
}

Future<void> _setThemeMode(String mode) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(SettingsService.keyAppTheme, mode);
}

Future<double> _getCanvasScalePercent() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getDouble(SettingsService.keyCanvasScalePercent) ?? 95.0;
}

Future<void> _setCanvasScalePercent(double percent) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setDouble(SettingsService.keyCanvasScalePercent, percent);
}

Future<String> _getDefaultPreset() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(SettingsService.keyDefaultPreset) ?? 'balanced';
}

Future<void> _setDefaultPreset(String preset) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(SettingsService.keyDefaultPreset, preset);
}

Future<List<Map<String, dynamic>>> _getCustomPresets() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(SettingsService.keyCustomPresets);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is List) {
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
  } catch (e) {
    debugPrint(
      '[SettingsService] getCustomPresets failed: ${redactException(e)}',
    );
  }
  return [];
}

Future<void> _saveCustomPreset(
  String name,
  Map<String, dynamic> config,
) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final list = await _getCustomPresets();
    final existingIndex = list.indexWhere((item) => item['name'] == name);
    final entry = <String, dynamic>{'name': name, 'config': config};
    if (existingIndex >= 0) {
      list[existingIndex] = entry;
    } else {
      list.add(entry);
    }
    await prefs.setString(SettingsService.keyCustomPresets, jsonEncode(list));
  } catch (e) {
    debugPrint(
      '[SettingsService] saveCustomPreset failed: ${redactException(e)}',
    );
  }
}

Future<void> _deleteCustomPreset(String name) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final list = await _getCustomPresets();
    list.removeWhere((item) => item['name'] == name);
    await prefs.setString(SettingsService.keyCustomPresets, jsonEncode(list));
  } catch (e) {
    debugPrint(
      '[SettingsService] deleteCustomPreset failed: ${redactException(e)}',
    );
  }
}

Future<String?> _getLutName() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(SettingsService.keyLutName);
}

Future<void> _setLutName(String? val) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(SettingsService.keyLutName, val ?? '');
}

Future<double> _getLutOpacity() async {
  final prefs = await SharedPreferences.getInstance();
  return (prefs.getDouble(SettingsService.keyLutOpacity) ?? 1.0).clamp(0.0, 1.0);
}

Future<void> _setLutOpacity(double val) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setDouble(SettingsService.keyLutOpacity, val.clamp(0.0, 1.0));
}

Future<String?> _getCustomOutputPath() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(SettingsService.keyCustomOutputPath);
}

Future<void> _setCustomOutputPath(String path) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(SettingsService.keyCustomOutputPath, path);
}

Future<int> _getTempCacheSize([Directory? overrideDir]) async {
  int totalBytes = 0;
  try {
    final tempDir = overrideDir ?? await getTemporaryDirectory();
    if (tempDir.existsSync()) {
      final entries = tempDir.listSync(followLinks: false);
      for (final entry in entries) {
        if (entry is File) {
          final name = entry.path.split(RegExp(r'[/\\]')).last;
          if (name.startsWith('staged_') || name.startsWith('thumb_')) {
            totalBytes += entry.lengthSync();
          }
        }
      }
    }
  } catch (e) {
    // FileSystemException echoes the path, so log the type only.
    debugPrint('[SettingsService] temp cache size failed: ${e.runtimeType}');
  }
  return totalBytes;
}

Future<int> _purgeTempCache([Directory? overrideDir]) async {
  int freedBytes = 0;
  try {
    final tempDir = overrideDir ?? await getTemporaryDirectory();
    if (tempDir.existsSync()) {
      final entries = tempDir.listSync(followLinks: false);
      for (final entry in entries) {
        if (entry is File) {
          try {
            final name = entry.path.split(RegExp(r'[/\\]')).last;
            if (name.startsWith('staged_') || name.startsWith('thumb_')) {
              final len = entry.lengthSync();
              entry.deleteSync();
              freedBytes += len;
            }
          } catch (e) {
            debugPrint(
              '[SettingsService] temp cache entry purge failed: '
              '${e.runtimeType}',
            );
          }
        }
      }
    }
  } catch (e) {
    debugPrint('[SettingsService] temp cache purge failed: ${e.runtimeType}');
  }
  return freedBytes;
}
