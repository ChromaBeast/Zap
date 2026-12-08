import 'dart:async';
import 'dart:io' hide BytesBuilder;
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';

import 'lan_loopback_harness.dart';

/// Cuts the first connection towards the receiver after [dropAfter] bytes,
/// but delivers the last [lag] bytes it carried only after [delay], once the
/// sender has already reconnected. This is what a busy network stack does
/// with data still in flight when a link drops.
class _LaggingProxy {
  _LaggingProxy._(this._server, this._targetPort);

  static const dropAfter = 3 * 1024 * 1024;
  static const lag = 1024 * 1024;
  static const delay = Duration(milliseconds: 400);

  final ServerSocket _server;
  final int _targetPort;
  int connections = 0;

  int get port => _server.port;

  static Future<_LaggingProxy> start(int targetPort) async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final proxy = _LaggingProxy._(server, targetPort);
    server.listen(proxy._accept);
    return proxy;
  }

  Future<void> _accept(Socket client) async {
    final doomed = connections++ == 0;
    final upstream =
        await Socket.connect(InternetAddress.loopbackIPv4, _targetPort);
    var carried = 0;
    var cut = false;
    final held = BytesBuilder(copy: false);
    client.listen((data) {
      if (cut) return;
      carried += data.length;
      if (!doomed || carried < dropAfter - lag) {
        upstream.add(data);
        return;
      }
      held.add(data);
      if (carried < dropAfter) return;
      cut = true;
      client.destroy();
      final late = held.takeBytes();
      Timer(delay, () async {
        upstream.add(late);
        await upstream.flush().catchError((Object _) {});
        upstream.destroy();
      });
    }, onDone: () {
      if (!cut) upstream.destroy();
    }, onError: (Object _) => upstream.destroy());
    upstream.listen((data) {
      if (!cut) client.add(data);
    }, onDone: () {
      if (!cut) client.destroy();
    }, onError: (Object _) => client.destroy());
  }

  Future<void> close() => _server.close();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LanLoopback lan;

  setUp(() async {
    lan = await LanLoopback.start();
    lan.sender.retryDelays = const [
      Duration(milliseconds: 20),
      Duration(milliseconds: 20),
    ];
  });
  tearDown(() async => lan.dispose());

  test('bytes from a dropped attempt that land late do not corrupt the resume',
      () async {
    final random = Random(7);
    final bytes =
        List<int>.generate(6 * 1024 * 1024, (_) => random.nextInt(256));
    final path = '${lan.directory.path}/outbox/late.bin';
    await File(path).create(recursive: true);
    await File(path).writeAsBytes(bytes);
    final file = ShareableFile(
      name: 'late.bin',
      size: bytes.length,
      path: path,
    );
    final proxy = await _LaggingProxy.start(lan.port);

    final sent =
        await lan.sender.sendFilesToDevice(lan.targetOn(proxy.port), [file]);

    expect(sent, isTrue);
    expect(proxy.connections, 2);
    expect(await File('${lan.inbox}/late.bin').readAsBytes(), bytes);
    expect(lan.sender.activeTransfers.single.phase, TransferUiPhase.completed);
    await proxy.close();
  });
}
