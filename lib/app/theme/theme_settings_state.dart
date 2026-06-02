import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/theme/app_color.dart';
import 'package:zap/core/theme/app_theme.dart';

enum AppThemeSelection {
  light,
  dark,
  superDark,
}

extension AppThemeSelectionX on AppThemeSelection {
  String get label => switch (this) {
        AppThemeSelection.light => 'Daylight',
        AppThemeSelection.dark => 'Eclipse',
        AppThemeSelection.superDark => 'Midnight',
      };
}

/// Owns the app-wide theme selection and persists the user's choice via
/// GetStorage. [AppTestMaterialApp] reads the resolved theme data via
/// [AppSignalBuilder] so it rebuilds whenever the user changes the mode.
class ThemeSettingsState extends AppFeatureState {
  static const _prefKey = 'zap_theme_mode';
  static const _colorPrefKey = 'zap_color';
  static const _devModePrefKey = 'zap_dev_mode';

  ThemeSettingsState({GetStorage? storage}) : _box = storage ?? GetStorage();

  final GetStorage _box;
  final _selection = AppThemeSelection.dark.signal;
  final _appColor = AppColor.blue.signal;
  final _showDeveloperDiagnostics = false.signal;

  AppThemeSelection get selection => _selection.value;
  AppColor get appColor => _appColor.value;
  bool get showDeveloperDiagnostics => _showDeveloperDiagnostics.value;
  Color get primaryColor => appColor.primaryColor;
  Color get secondaryColor => appColor.secondaryColor;
  ThemeMode get materialThemeMode => isDark ? ThemeMode.dark : ThemeMode.light;
  ThemeData get activeDarkTheme =>
      isSuperDark
          ? AppTheme.superDarkThemeFor(appColor.primaryColor)
          : AppTheme.darkThemeFor(appColor.primaryColor);
  ThemeData get activeTheme =>
      isDark ? activeDarkTheme : AppTheme.lightThemeFor(appColor.primaryColor);

  @override
  void onInit() {
    super.onInit();
    _loadSaved();
  }

  void _loadSaved() {
    final saved = _box.read<String>(_prefKey);
    if (saved != null) {
      _selection.value = _resolveSavedSelection(saved);
    }
    final savedColor = _box.read<String>(_colorPrefKey);
    if (savedColor != null) {
      _appColor.value = _resolveSavedColor(savedColor);
    }
    final savedDevMode = _box.read<bool>(_devModePrefKey);
    if (savedDevMode != null) {
      _showDeveloperDiagnostics.value = savedDevMode;
    }
    AppTheme.setAppColor(_appColor.value);
    update();
  }

  Future<void> setSelection(AppThemeSelection selection) async {
    if (_selection.value == selection) return;

    _selection.value = selection;
    update();
    await _box.write(_prefKey, selection.name);
  }

  Future<void> setShowDeveloperDiagnostics(bool val) async {
    if (_showDeveloperDiagnostics.value == val) return;

    _showDeveloperDiagnostics.value = val;
    update();
    await _box.write(_devModePrefKey, val);
  }

  Future<void> setAppColor(AppColor appColor) async {
    if (_appColor.value == appColor) return;

    _appColor.value = appColor;
    AppTheme.setAppColor(appColor);
    update();
    await _box.write(_colorPrefKey, appColor.name);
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

  AppColor _resolveSavedColor(String saved) {
    if (saved == 'current') {
      return AppColor.blue;
    }
    return AppColor.values.firstWhere(
      (color) => color.name == saved,
      orElse: () => AppColor.blue,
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
