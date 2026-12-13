import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/connection_preferences.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';

import '../../../../../../shared/get_storage_test_support.dart';

void main() {
  late GetStorage storage;
  setUp(() async => storage = await initTestStorage('connection_preferences'));

  ConnectionPreferences prefs({bool lan = true}) =>
      ConnectionPreferences(storage, lan);

  group('legacy routing mode migration', () {
    test('Force LAN becomes Nearby and keeps this device off relays', () {
      storage.write(ConnectionPreferences.legacyRoutingModeKey, 'local_lan');
      final preferences = prefs();
      expect(preferences.sendMode, TransferSendMode.local);
      expect(preferences.privacyRelay, isFalse);
      expect(preferences.allowsRelay, isFalse);
      expect(
          storage.hasData(ConnectionPreferences.legacyRoutingModeKey), isFalse);
      expect(storage.read<String>(ConnectionPreferences.sendModeKey), 'local');
    });

    test('Force LAN on a platform without LAN support becomes Auto', () {
      storage.write(ConnectionPreferences.legacyRoutingModeKey, 'local_lan');
      final preferences = prefs(lan: false);
      expect(preferences.sendMode, TransferSendMode.auto);
      expect(preferences.allowsRelay, isTrue);
      expect(
          storage.hasData(ConnectionPreferences.legacyRoutingModeKey), isFalse);
    });

    test('privacy relay becomes the privacy relay switch with Auto', () {
      storage.write(
          ConnectionPreferences.legacyRoutingModeKey, 'privacy_relay');
      final preferences = prefs();
      expect(preferences.privacyRelay, isTrue);
      expect(preferences.sendMode, TransferSendMode.auto);
      expect(preferences.allowsRelay, isTrue);
      expect(
          storage.hasData(ConnectionPreferences.legacyRoutingModeKey), isFalse);
    });

    test('automatic becomes Auto with relays allowed', () {
      storage.write(ConnectionPreferences.legacyRoutingModeKey, 'automatic');
      final preferences = prefs();
      expect(preferences.sendMode, TransferSendMode.auto);
      expect(preferences.privacyRelay, isFalse);
      expect(preferences.allowsRelay, isTrue);
      expect(
          storage.hasData(ConnectionPreferences.legacyRoutingModeKey), isFalse);
    });

    test('a choice already stored in the new keys wins over the legacy one',
        () {
      storage.write(ConnectionPreferences.sendModeKey, 'remote');
      storage.write(ConnectionPreferences.legacyRoutingModeKey, 'local_lan');
      expect(prefs().sendMode, TransferSendMode.remote);
    });

    test('custom ICE servers are kept and trimmed on save', () {
      storage.write(
          ConnectionPreferences.customIceServersKey, 'stun:kept.example');
      storage.write(ConnectionPreferences.legacyRoutingModeKey, 'automatic');
      final preferences = prefs();
      expect(preferences.customIceServers, 'stun:kept.example');
      preferences.customIceServers = '  stun:new.example  ';
      expect(storage.read<String>(ConnectionPreferences.customIceServersKey),
          'stun:new.example');
    });
  });

  group('connection choice', () {
    test('defaults to Auto with relays allowed', () {
      expect(prefs().sendMode, TransferSendMode.auto);
      expect(prefs().privacyRelay, isFalse);
      expect(prefs().allowsRelay, isTrue);
    });

    test('remembers each choice; only Nearby keeps relays off', () {
      final preferences = prefs();
      for (final mode in TransferSendMode.values) {
        preferences.sendMode = mode;
        expect(prefs().sendMode, mode);
        expect(prefs().allowsRelay, mode != TransferSendMode.local);
      }
    });

    test('privacy relay allows relays even with Nearby chosen', () {
      final preferences = prefs()
        ..sendMode = TransferSendMode.local
        ..privacyRelay = true;
      expect(preferences.allowsRelay, isTrue);
    });

    test('stored Nearby reads as Auto where LAN sending is unsupported', () {
      prefs().sendMode = TransferSendMode.local;
      expect(prefs(lan: false).sendMode, TransferSendMode.auto);
    });

    test('an unknown stored value reads as Auto', () {
      storage.write(ConnectionPreferences.sendModeKey, 'bogus');
      expect(prefs().sendMode, TransferSendMode.auto);
    });
  });
}
