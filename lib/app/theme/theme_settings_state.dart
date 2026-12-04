import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/theme/app_theme.dart';

enum AppThemeSelection {
  light,
  dark,
  superDark,
}

extension AppThemeSelectionX on AppThemeSelection {
  String get label => switch (this) {
        AppThemeSelection.light => AppCopy.text('ui29cc3b47'),
        AppThemeSelection.dark => AppCopy.text('ui3f412a9e'),
        AppThemeSelection.superDark => AppCopy.text('uifc321421'),
      };
}

/// Owns the app-wide theme selection and persists the user's choice via
/// GetStorage. [AppTestMaterialApp] reads the resolved theme data via
/// [AppSignalBuilder] so it rebuilds whenever the user changes the mode.
class ThemeSettingsState extends AppFeatureState with WidgetsBindingObserver {
  static const _prefKey = 'zap_theme_mode';
  static const _devModePrefKey = 'zap_dev_mode';

  ThemeSettingsState({GetStorage? storage}) : _box = storage ?? GetStorage();

  final GetStorage _box;
  final _selection = AppThemeSelection.dark.signal;
  final _showDeveloperDiagnostics = false.signal;
  final _followsDevice = false.signal;

  AppThemeSelection get selection => _selection.value;
  bool get showDeveloperDiagnostics => _showDeveloperDiagnostics.value;

  /// Whether the theme follows the device's light or dark setting.
  bool get followsDevice => _followsDevice.value;
  ThemeMode get materialThemeMode => followsDevice
      ? ThemeMode.system
      : isDark
          ? ThemeMode.dark
          : ThemeMode.light;
  ThemeData get activeDarkTheme =>
      isSuperDark ? AppTheme.superDarkTheme : AppTheme.darkTheme;
  ThemeData get activeTheme => isDark ? activeDarkTheme : AppTheme.lightTheme;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _loadSaved();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangePlatformBrightness() {
    if (!followsDevice) return;
    _selection.value = _systemDefaultSelection();
    update();
  }

  void _loadSaved() {
    final saved = _box.read<String>(_prefKey);
    // Until the user picks a theme, follow the device's light/dark mode.
    _followsDevice.value = saved == null || !_isExplicitChoice(saved);
    _selection.value = saved != null
        ? _resolveSavedSelection(saved)
        : _systemDefaultSelection();
    final savedDevMode = _box.read<bool>(_devModePrefKey);
    if (savedDevMode != null) {
      _showDeveloperDiagnostics.value = savedDevMode;
    }
    update();
  }

  Future<void> setSelection(AppThemeSelection selection) async {
    // An explicit pick is saved even when it matches the device default, so
    // the app stops following the device after the user chooses.
    if (_selection.value != selection || followsDevice) {
      _followsDevice.value = false;
      _selection.value = selection;
      update();
    }
    await _box.write(_prefKey, selection.name);
  }

  /// Goes back to following the device's light or dark setting.
  Future<void> followDevice() async {
    _followsDevice.value = true;
    _selection.value = _systemDefaultSelection();
    update();
    await _box.write(_prefKey, ThemeMode.system.name);
  }

  Future<void> setShowDeveloperDiagnostics(bool val) async {
    if (_showDeveloperDiagnostics.value == val) return;

    _showDeveloperDiagnostics.value = val;
    update();
    await _box.write(_devModePrefKey, val);
  }

  bool get isDark => selection != AppThemeSelection.light;

  bool get isSuperDark => selection == AppThemeSelection.superDark;

  bool _isExplicitChoice(String saved) =>
      saved == ThemeMode.light.name ||
      saved == ThemeMode.dark.name ||
      AppThemeSelection.values.any((selection) => selection.name == saved);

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
