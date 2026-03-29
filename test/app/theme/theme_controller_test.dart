import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:unishare_app/app/theme/app_color.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/app/theme/theme_controller.dart';

import '../../shared/get_storage_test_support.dart';

void main() {
  late GetStorage storage;

  setUp(() async {
    storage = await initTestStorage('theme_controller_test');
    AppTheme.setAppColor(AppColor.blue);
  });

  test('loads saved super dark selection', () async {
    await storage.write(
        'unishare_theme_mode', AppThemeSelection.superDark.name);

    final controller = ThemeController(storage: storage)..onInit();

    expect(controller.selection, AppThemeSelection.superDark);
    expect(controller.materialThemeMode, ThemeMode.dark);
    expect(controller.isDark, isTrue);
    expect(controller.isSuperDark, isTrue);
  });

  test('migrates legacy dark value to the standard dark selection', () async {
    await storage.write('unishare_theme_mode', ThemeMode.dark.name);

    final controller = ThemeController(storage: storage)..onInit();

    expect(controller.selection, AppThemeSelection.dark);
    expect(controller.isSuperDark, isFalse);
  });

  test('persists new selections by enum name', () async {
    final controller = ThemeController(storage: storage)..onInit();

    await controller.setSelection(AppThemeSelection.superDark);

    expect(
      storage.read<String>('unishare_theme_mode'),
      AppThemeSelection.superDark.name,
    );
  });

  test('loads and persists the selected app color', () async {
    await storage.write('unishare_app_color', AppColor.violet.name);

    final controller = ThemeController(storage: storage)..onInit();

    expect(controller.appColor, AppColor.violet);
    expect(AppTheme.primaryColor, AppColor.violet.primaryColor);

    await controller.setAppColor(AppColor.indigo);

    expect(storage.read<String>('unishare_app_color'), AppColor.indigo.name);
    expect(AppTheme.primaryColor, AppColor.indigo.primaryColor);
  });

  test('migrates legacy current app color value to blue', () async {
    await storage.write('unishare_app_color', 'current');

    final controller = ThemeController(storage: storage)..onInit();

    expect(controller.appColor, AppColor.blue);
    expect(AppTheme.primaryColor, AppColor.blue.primaryColor);
  });
}
