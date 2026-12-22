import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/features/profile/widgets/settings/appearance_pickers.dart';
import 'package:zap/features/profile/widgets/settings/appearance_settings_card.dart';
import 'package:zap/shared/services/system/locale/locale_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../shared/get_storage_test_support.dart';
import '../profile_test_support.dart';

void main() {
  late GetStorage storage;
  late ThemeSettingsState theme;
  late LocaleService locale;
  setUp(() async {
    await Zap.reset();
    storage = await initTestStorage('profile_appearance');
    theme = ThemeSettingsState(storage: storage)..onInit();
    locale = LocaleService(storage: storage)..onInit();
  });
  tearDown(() async {
    theme.onClose();
    locale.onClose();
    await storage.save();
    await Zap.reset();
  });

  Future<void> mount(WidgetTester tester) async {
    await tester.pumpWidget(ProviderScope(
        overrides: [
          themeSettingsProvider.overrideWithValue(theme),
          localeServiceProvider.overrideWithValue(locale),
        ],
        child: AppSignalBuilder(() => MaterialApp(
              navigatorKey: appRootNavigatorKey,
              theme: theme.activeTheme,
              home: const Scaffold(body: AppearanceSettingsCard()),
            ))));
    await tester.pumpAndSettle();
  }

  testWidgets(
      'theme picker saves all modes and reflects selection in the settings card',
      (tester) async {
    await mount(tester);
    for (final selection in [
      AppThemeSelection.light,
      AppThemeSelection.superDark,
      AppThemeSelection.dark
    ]) {
      await tapProfile(tester, 'Theme');
      expect(find.byType(ThemePickerSheet), findsOneWidget);
      await tapProfile(tester, selection.label);
      expect(theme.selection, selection);
      expect(storage.read<String>('zap_theme_mode'), selection.name);
      expect(find.byType(ThemePickerSheet), findsNothing);
      expect(find.text(selection.label), findsOneWidget);
      expect(
          theme.activeTheme.brightness,
          selection == AppThemeSelection.light
              ? Brightness.light
              : Brightness.dark);
    }
  });

  testWidgets('language selection persists supported English and closes sheet',
      (tester) async {
    await locale.setLocale(const Locale('en', 'GB'));
    await mount(tester);
    await tapProfile(tester, 'Language');
    expect(find.text('Select language'), findsOneWidget);
    expect(find.byIcon(LucideIcons.circle_check), findsOneWidget);
    await tapProfile(tester, 'English');
    expect(locale.locale.value, const Locale('en'));
    expect(storage.read<String>('app.locale'), 'en');
    expect(find.byType(LanguagePickerSheet), findsNothing);
  });

  testWidgets(
      'legacy system/invalid choices follow system brightness and diagnostics persist',
      (tester) async {
    for (final brightness in [Brightness.dark, Brightness.light]) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      for (final saved in ['system', 'unsupported']) {
        await storage.write('zap_theme_mode', saved);
        final restored = ThemeSettingsState(storage: storage)..onInit();
        expect(restored.followsDevice, isTrue);
        expect(restored.materialThemeMode, ThemeMode.system);
        expect(restored.isDark, brightness == Brightness.dark);
        restored.onClose();
      }
    }
    await theme.setShowDeveloperDiagnostics(true);
    expect(storage.read<bool>('zap_dev_mode'), isTrue);
    final restored = ThemeSettingsState(storage: storage)..onInit();
    expect(restored.showDeveloperDiagnostics, isTrue);
    await restored.setShowDeveloperDiagnostics(false);
    expect(storage.read<bool>('zap_dev_mode'), isFalse);
    restored.onClose();
  });
}
