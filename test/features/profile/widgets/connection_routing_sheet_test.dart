import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/core/widgets/app_toggle.dart';
import 'package:zap/features/profile/widgets/settings/connection_routing_sheet.dart';
import 'package:zap/features/profile/widgets/settings/connection_settings_tile.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/connection_preferences.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../shared/get_storage_test_support.dart';
import '../profile_test_support.dart';

void main() {
  late GetStorage storage;
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
    await initTestStorage('connection_routing_sheet');
    await GetStorage.init();
    storage = GetStorage();
    await storage.erase();
  });
  tearDown(() async {
    await Zap.reset();
    await storage.save();
  });

  Future<void> open(WidgetTester tester) async {
    await mountProfile(
        tester,
        Builder(
            builder: (context) => TextButton(
                  onPressed: () => ConnectionRoutingSheet.show(context),
                  child: const Text('Routing'),
                )));
    await tapProfile(tester, 'Routing');
  }

  testWidgets('sheet offers no routing list that overlaps Auto/Nearby/Internet',
      (tester) async {
    await open(tester);
    for (final removed in [
      'Automatic (Recommended)',
      'Force Local Network (LAN)',
      'Automatic (Best Route)',
    ]) {
      expect(find.text(removed), findsNothing);
    }
    expect(find.text('Privacy Relay (TURN Only)'), findsOneWidget);
    expect(find.textContaining('Choose Auto, Nearby or Internet when you send'),
        findsOneWidget);
  });

  testWidgets(
      'legacy privacy relay shows switched on; saving keeps trimmed servers',
      (tester) async {
    await storage.write(
        ConnectionPreferences.legacyRoutingModeKey, 'privacy_relay');
    await storage.write(
        ConnectionPreferences.customIceServersKey, 'stun:stored.example:3478');
    await open(tester);
    expect(find.text('stun:stored.example:3478'), findsOneWidget);
    expect(tester.widget<AppToggle>(find.byType(AppToggle)).value, isTrue);
    await tester.tap(find.byType(AppToggle));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byType(TextField), '  stun:local.example:3478  ');
    await tapProfile(tester, 'Save changes');
    expect(storage.read<bool>(ConnectionPreferences.privacyRelayKey), isFalse);
    expect(storage.read<String>(ConnectionPreferences.customIceServersKey),
        'stun:local.example:3478');
    expect(
        storage.hasData(ConnectionPreferences.legacyRoutingModeKey), isFalse);
    expect(find.byType(ConnectionRoutingSheet), findsNothing);
  });

  testWidgets('closing a changed sheet discards changes', (tester) async {
    await open(tester);
    await tester.tap(find.byType(AppToggle));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'turn:unsaved.example');
    Zap.back();
    await tester.pumpAndSettle();
    expect(storage.read<bool>(ConnectionPreferences.privacyRelayKey), isNull);
    expect(storage.read<String>(ConnectionPreferences.customIceServersKey),
        isNull);
  });

  for (final (name, theme) in [
    ('light', AppTheme.lightTheme),
    ('dark', AppTheme.darkTheme),
  ]) {
    testWidgets('settings card and sheet render in $name theme',
        (tester) async {
      tester.view.physicalSize = const Size(900, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        navigatorKey: appRootNavigatorKey,
        theme: theme,
        home: const Scaffold(body: ConnectionSettingsTile()),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Privacy relay and custom servers'), findsOneWidget);
      await tapProfile(tester, 'Advanced connection settings');
      expect(find.byType(ConnectionRoutingSheet), findsOneWidget);
      expect(find.text('Privacy Relay (TURN Only)'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(AppToggle));
      await tester.pumpAndSettle();
      await tapProfile(tester, 'Save changes');
      // The card updates once the sheet closes.
      expect(find.text('Privacy Relay (TURN Only)'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
