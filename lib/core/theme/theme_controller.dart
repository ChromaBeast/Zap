import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Owns the app-wide [ThemeMode] and persists the user's choice.
/// [GetMaterialApp] reads [themeMode] via a [GetBuilder] so it rebuilds
/// whenever the user toggles the theme.
class ThemeController extends GetxController {
  static const _prefKey = 'unishare_theme_mode';

  final _mode = ThemeMode.system.obs;

  ThemeMode get mode => _mode.value;

  @override
  void onInit() {
    super.onInit();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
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
    // Keep GetX internal state in sync so Get.isDarkMode works elsewhere
    Get.changeThemeMode(mode);
    update();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, mode.name);
  }

  bool get isDark {
    if (mode == ThemeMode.system) {
      return WidgetsBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark;
    }
    return mode == ThemeMode.dark;
  }
}
