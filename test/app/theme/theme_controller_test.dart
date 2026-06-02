import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/theme/app_color.dart';
import 'package:zap/core/theme/app_theme.dart';
import 'package:zap/app/theme/theme_settings_state.dart';

import '../../shared/get_storage_test_support.dart';

void main() {
  late GetStorage storage;

  setUp(() async {
    storage = await initTestStorage('theme_settings_state_test');
    AppTheme.setAppColor(AppColor.blue);
  });

  test('loads saved super dark selection', () async {
    await storage.write(
        'zap_theme_mode', AppThemeSelection.superDark.name);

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

  test('loads and persists the selected app color', () async {
    await storage.write('zap_color', AppColor.violet.name);

    final controller = ThemeSettingsState(storage: storage)..onInit();

    expect(controller.appColor, AppColor.violet);
    expect(controller.primaryColor, AppColor.violet.primaryColor);

    await controller.setAppColor(AppColor.indigo);

    expect(storage.read<String>('zap_color'), AppColor.indigo.name);
    expect(controller.primaryColor, AppColor.indigo.primaryColor);
  });

  test('migrates legacy current app color value to blue', () async {
    await storage.write('zap_color', 'current');

    final controller = ThemeSettingsState(storage: storage)..onInit();

    expect(controller.appColor, AppColor.blue);
    expect(controller.primaryColor, AppColor.blue.primaryColor);
  });
}
