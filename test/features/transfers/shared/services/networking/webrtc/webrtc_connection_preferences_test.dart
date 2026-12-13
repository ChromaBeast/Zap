import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/turn/turn_credentials_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/connection_preferences.dart';

import 'peer_test_support.dart';
import 'webrtc_manager_test_fakes.dart';
import '../../../../../../shared/get_storage_test_support.dart';

class _AvailableTurn extends FakeTurnCredentialsService {
  @override
  Future<TurnCredentials?> getCredentials(
      {bool force = false,
      Duration ttl = TurnCredentialsService.defaultTtl,
      Duration refreshWindow = TurnCredentials.expirySkew}) async {
    getCredentialCalls++;
    return TurnCredentials(
        username: 'test-user',
        credential: 'test-only',
        expiresAt: DateTime.now().add(const Duration(hours: 2)),
        urls: ['turn:relay.example.test:3478']);
  }
}

/// How the stored connection choice shapes each WebRTC configuration.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PeerHarness harness;
  late _AvailableTurn turn;
  setUp(() async {
    await initTestStorage('webrtc_connection_preferences');
    await GetStorage.init();
    await GetStorage().erase();
    turn = _AvailableTurn();
    harness = PeerHarness(turnCredentialsService: turn);
  });
  tearDown(() => harness.dispose());

  List<String> urls(Map<String, dynamic> config) => [
        for (final server in config['iceServers'] as List)
          ...switch ((server as Map)['urls']) {
            final List<dynamic> list => list.cast<String>(),
            final String url => [url],
            _ => const <String>[],
          },
      ];

  bool hasTurn(Map<String, dynamic> config) =>
      urls(config).any((url) => url.startsWith('turn'));

  test('Auto keeps relay servers available', () async {
    await harness.connect();
    final config = harness.configurations.single;
    expect(config['iceTransportPolicy'], 'all');
    expect(hasTurn(config), isTrue);
  });

  test('Nearby (was Force LAN) leaves relay servers out', () async {
    GetStorage().write(ConnectionPreferences.legacyRoutingModeKey, 'local_lan');
    await harness.connect();
    final config = harness.configurations.single;
    expect(config['iceTransportPolicy'], 'all');
    expect(hasTurn(config), isFalse);
    expect(urls(config), isNotEmpty);
    expect(turn.getCredentialCalls, 0);
  });

  test('privacy relay forces relay-only connections', () async {
    GetStorage().write(ConnectionPreferences.privacyRelayKey, true);
    await harness.connect();
    final config = harness.configurations.single;
    expect(config['iceTransportPolicy'], 'relay');
    expect(hasTurn(config), isTrue);
  });

  test('custom servers replace the default STUN list', () async {
    GetStorage().write(
        ConnectionPreferences.customIceServersKey, 'stun:custom.example:3478');
    await harness.connect();
    expect(urls(harness.configurations.single),
        contains('stun:custom.example:3478'));
  });
}
