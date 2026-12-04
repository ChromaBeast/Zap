import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';

import '../../../../../../shared/get_storage_test_support.dart';
import 'peer_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a failing offer handler is logged instead of escaping', () async {
    await initTestStorage('signal_handler_guard');
    await GetStorage.init();
    // The native peer connection cannot be built, so handling the offer throws.
    final harness = PeerHarness(failCreation: true);
    addTearDown(harness.dispose);
    await harness.manager.init('local-device');
    harness.db.ref('transfer_sessions/me/session').set({
      'recipientUid': 'me',
      'recipientDeviceId': 'local-device',
      'senderDeviceId': 'remote-device',
      'authorizationMode': 'self',
      'expiresAt':
          DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch,
    });

    harness.db.signalingRef('me', 'local-device').emitChild({
      'type': 'offer',
      'senderId': 'me',
      'senderDeviceId': 'remote-device',
      'transferId': 'session',
      'ts': DateTime.now().millisecondsSinceEpoch,
      'sdp': 'incoming-offer',
      'sdpType': 'offer',
    });

    for (var i = 0; i < 300; i++) {
      if (harness.manager.debugEvents
          .any((event) => event.stage == 'signaling_handler_failed')) {
        break;
      }
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    final failure = harness.manager.debugEvents
        .where((event) => event.stage == 'signaling_handler_failed');
    expect(failure, isNotEmpty, reason: harness.logs.lines.join('\n'));
    expect(failure.first.data['kind'], 'offer');
    expect(harness.db.signalingRef('me', 'remote-device').writes,
        isNot(contains(containsPair('type', 'answer'))));
  });
}
