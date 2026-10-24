import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'transfer_workflow_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TransferHarness harness;
  setUp(() async {
    harness = TransferHarness();
    await harness.init();
  });
  tearDown(() => harness.dispose());

  void acceptMetadata(RTCDataChannelMessage message) {
    if (!message.isBinary && jsonDecode(message.text)['type'] == 'metadata') {
      harness.channel.receive({'type': 'accept', 'offset': 0});
    }
  }

  Future<void> send(int size) async {
    await harness.manager.sendData(
      name: 'example.apk',
      size: size,
      transferId: 'file',
      transferSessionId: 'session',
      createStream: (_) => Stream.value(List.filled(size, 1)),
    );
  }

  test('a closed channel with bytes queued fails instead of spinning the UI',
      () async {
    harness.channel.respond = (message) {
      acceptMetadata(message);
      if (message.isBinary) {
        harness.channel.bufferedAmount = 1024;
        harness.channel.state = RTCDataChannelState.RTCDataChannelClosed;
      }
    };
    await expectLater(
        send(4).timeout(const Duration(seconds: 2)),
        throwsA(isA<StateError>()
            .having((e) => e.message, 'message', contains('closed'))));
    expect(harness.controlMessages.where((m) => m['type'] == 'end'), isEmpty);
    expect(harness.history.rows, isEmpty);
    // A timer must still run; an immediate-Future drain loop would starve it.
    await Future<void>.delayed(Duration.zero);
  });

  test('closing during backpressure unblocks a large APK send with an error',
      () async {
    Timer? close;
    addTearDown(() => close?.cancel());
    harness.channel.respond = (message) {
      acceptMetadata(message);
      if (message.isBinary && close == null) {
        harness.channel.bufferedAmount = 16 * 1024 * 1024;
        close = Timer(const Duration(milliseconds: 10), () {
          harness.channel.state = RTCDataChannelState.RTCDataChannelClosed;
        });
      }
    };
    await expectLater(send(2 * 1024 * 1024).timeout(const Duration(seconds: 2)),
        throwsA(isA<StateError>()));
    expect(harness.controlMessages.where((m) => m['type'] == 'end'), isEmpty);
    expect(harness.history.rows, isEmpty);
  });

  test('polling drains bytes when the native low-buffer callback is missed',
      () async {
    Timer? drain;
    addTearDown(() => drain?.cancel());
    harness.channel.respond = (message) {
      acceptMetadata(message);
      if (message.isBinary) {
        harness.channel.bufferedAmount = 1024;
        drain = Timer(const Duration(milliseconds: 10), () {
          harness.channel.bufferedAmount = 0;
        });
      } else if (jsonDecode(message.text)['type'] == 'end') {
        expect(harness.channel.bufferedAmount, 0);
        harness.channel.receive({
          'type': 'receive_finalized',
          'id': 'file',
          'status': 'completed',
          'path': '/saved/example.apk'
        });
      }
    };
    await send(4).timeout(const Duration(seconds: 2));
    expect(harness.history.rows.single.status.value, 'completed');
  });
}
