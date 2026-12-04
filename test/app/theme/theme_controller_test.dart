import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/theme/theme_settings_state.dart';

import '../../shared/get_storage_test_support.dart';

void main() {
  late GetStorage storage;

  setUp(() async {
    storage = await initTestStorage('theme_settings_state_test');
  });

  test('loads saved super dark selection', () async {
    await storage.write('zap_theme_mode', AppThemeSelection.superDark.name);

    final controller = ThemeSettingsState(storage: storage)..onInit();

    expect(controller.selection, AppThemeSelection.superDark);
    expect(controller.materialThemeMode, ThemeMode.dark);
    expect(controller.isDark, isTrue);
    expect(controller.isSuperDark, isTrue);
  });

  test('migrates legacy dark value to the standard dark selection', () async {
    await storage.write('zap_theme_mode', ThemeMode.dark.name);

    final controller = ThemeSettingsState(storage: storage)..onInit();

    expect(controller.selection, AppThemeSelection.dark);
    expect(controller.isSuperDark, isFalse);
  });

  test('persists new selections by enum name', () async {
    final controller = ThemeSettingsState(storage: storage)..onInit();

    await controller.setSelection(AppThemeSelection.superDark);

    expect(
      storage.read<String>('zap_theme_mode'),
      AppThemeSelection.superDark.name,
    );
  });

  testWidgets('following the device tracks its light or dark setting',
      (tester) async {
    await storage.write('zap_theme_mode', AppThemeSelection.superDark.name);
    final controller = ThemeSettingsState(storage: storage)..onInit();
    addTearDown(controller.onClose);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    expect(controller.followsDevice, isFalse);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await controller.followDevice();
    expect(controller.followsDevice, isTrue);
    expect(controller.materialThemeMode, ThemeMode.system);
    expect(controller.isDark, isFalse);
    expect(storage.read<String>('zap_theme_mode'), ThemeMode.system.name);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pump();
    expect(controller.isDark, isTrue);

    await controller.setSelection(AppThemeSelection.light);
    expect(controller.followsDevice, isFalse);
    expect(controller.materialThemeMode, ThemeMode.light);
  });
}
