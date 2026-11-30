import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/profile/widgets/settings/connection_routing_sheet.dart';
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

  testWidgets(
      'routing restores stored relay choice and saves LAN with trimmed ICE servers',
      (tester) async {
    await storage.write('connection_routing_mode', 'privacy_relay');
    await storage.write('custom_ice_servers', 'stun:stored.example:3478');
    await open(tester);
    expect(find.text('stun:stored.example:3478'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
    await tapProfile(tester, 'Force Local Network (LAN)');
    await tester.enterText(
        find.byType(TextField), '  stun:local.example:3478  ');
    await tapProfile(tester, 'Save changes');
    expect(storage.read<String>('connection_routing_mode'), 'local_lan');
    expect(
        storage.read<String>('custom_ice_servers'), 'stun:local.example:3478');
    expect(find.byType(ConnectionRoutingSheet), findsNothing);
  });

  testWidgets(
      'closing a changed routing sheet discards changes; automatic can be saved',
      (tester) async {
    await open(tester);
    await tapProfile(tester, 'Privacy Relay (TURN Only)');
    await tester.enterText(find.byType(TextField), 'turn:unsaved.example');
    Zap.back();
    await tester.pumpAndSettle();
    expect(storage.read<String>('connection_routing_mode'), isNull);
    expect(storage.read<String>('custom_ice_servers'), isNull);
    await tapProfile(tester, 'Routing');
    await tapProfile(tester, 'Automatic (Recommended)');
    await tapProfile(tester, 'Save changes');
    expect(storage.read<String>('connection_routing_mode'), 'automatic');
    expect(storage.read<String>('custom_ice_servers'), '');
  });
}
