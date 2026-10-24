@TestOn('browser')
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_browser_receive_buffer.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/state/zap.dart';

import 'peer_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final entry in [
    (size: -1, compressed: false),
    (size: WebRTCBrowserReceiveBuffer.maxBytes + 1, compressed: false),
    (size: 3, compressed: true),
  ]) {
    test(
        'browser rejects incoming size ${entry.size}, compressed ${entry.compressed}',
        () async {
      await GetStorage.init();
      final harness = PeerHarness();
      Zap.put<ReceivePreferencesService>(ReceivePreferencesService());
      addTearDown(harness.dispose);
      final channel = (await harness.connect()).channel..open();
      final requests = <IncomingTransferRequest>[];
      harness.manager.addIncomingFileRequestHandler((request) {
        requests.add(request);
        return true;
      });
      channel.receive({
        'type': 'metadata',
        'id': 'file',
        'name': 'data.bin',
        'size': entry.size,
        'compressed': entry.compressed,
      });
      await flushPeerCallbacks();
      expect(requests, isEmpty);
      if (entry.size < 0) {
        // The metadata parser rejects negative lengths before admission.
        expect(harness.manager.debugEvents.map((event) => event.stage),
            contains('data_channel_message_malformed'));
      } else {
        expect(
            channel.sent
                .where((m) => !m.isBinary)
                .map((m) => jsonDecode(m.text)['type']),
            contains('reject'));
      }
    });
  }
}
