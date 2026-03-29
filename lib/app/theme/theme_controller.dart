import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:unishare_app/app/theme/app_theme.dart';

enum AppThemeSelection {
  light,
  dark,
  superDark,
}

extension AppThemeSelectionX on AppThemeSelection {
  String get label => switch (this) {
        AppThemeSelection.light => 'Light',
        AppThemeSelection.dark => 'Dark',
        AppThemeSelection.superDark => 'Super Dark',
      };
}

/// Owns the app-wide theme selection and persists the user's choice via
/// GetStorage. [GetMaterialApp] reads the resolved theme data via
/// [GetBuilder] so it rebuilds whenever the user changes the mode.
class ThemeController extends GetxController {
  static const _prefKey = 'unishare_theme_mode';

  ThemeController({GetStorage? storage}) : _box = storage ?? GetStorage();

  final GetStorage _box;
  final _selection = AppThemeSelection.light.obs;

  AppThemeSelection get selection => _selection.value;
  ThemeMode get materialThemeMode => isDark ? ThemeMode.dark : ThemeMode.light;
  ThemeData get activeDarkTheme =>
      isSuperDark ? AppTheme.superDarkTheme : AppTheme.darkTheme;
  ThemeData get activeTheme => isDark ? activeDarkTheme : AppTheme.lightTheme;

  @override
  void onInit() {
    super.onInit();
    _loadSaved();
  }

  void _loadSaved() {
    final saved = _box.read<String>(_prefKey);
    if (saved != null) {
      _selection.value = _resolveSavedSelection(saved);
      update();
    }
  }

  Future<void> setSelection(AppThemeSelection selection) async {
    if (_selection.value == selection) return;

    _selection.value = selection;
    update();
    await _box.write(_prefKey, selection.name);
  }

  bool get isDark => selection != AppThemeSelection.light;

  bool get isSuperDark => selection == AppThemeSelection.superDark;

  AppThemeSelection _resolveSavedSelection(String saved) {
    if (saved == ThemeMode.system.name) {
      return _systemDefaultSelection();
    }
    if (saved == ThemeMode.light.name) {
      return AppThemeSelection.light;
    }
    if (saved == ThemeMode.dark.name) {
      return AppThemeSelection.dark;
    }

    return AppThemeSelection.values.firstWhere(
      (selection) => selection.name == saved,
      orElse: _systemDefaultSelection,
    );
  }

  AppThemeSelection _systemDefaultSelection() {
    final brightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    return brightness == Brightness.dark
        ? AppThemeSelection.dark
        : AppThemeSelection.light;
  }
}
