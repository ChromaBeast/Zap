import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Owns the app-wide [ThemeMode] and persists the user's choice via GetStorage.
/// [GetMaterialApp] reads [mode] via a [GetBuilder] so it rebuilds
/// whenever the user toggles the theme.
class ThemeController extends GetxController {
  static const _prefKey = 'unishare_theme_mode';

  final _box = GetStorage();
  final _mode = ThemeMode.system.obs;

  ThemeMode get mode => _mode.value;

  @override
  void onInit() {
    super.onInit();
    _loadSaved();
  }

  void _loadSaved() {
    final saved = _box.read<String>(_prefKey);
    if (saved != null) {
      _mode.value = ThemeMode.values.firstWhere(
        (m) => m.name == saved,
        orElse: () => ThemeMode.system,
      );
      update();
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    _mode.value = mode;
    Get.changeThemeMode(mode);
    update();
    _box.write(_prefKey, mode.name);
  }

  bool get isDark {
    if (mode == ThemeMode.system) {
      return WidgetsBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark;
    }
    return mode == ThemeMode.dark;
  }

  /// Convenience: flip between dark and light.
  void toggle() => setMode(isDark ? ThemeMode.light : ThemeMode.dark);
}
