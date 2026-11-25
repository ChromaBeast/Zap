import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';

import 'lan_loopback_harness.dart';

/// Forwards to the receiver and cuts the first [dropCount] connections once
/// they have carried [dropAfter] bytes towards it.
class _DroppingProxy {
  _DroppingProxy._(this._server, this._targetPort, this.dropAfter,
      this.dropCount);

  final ServerSocket _server;
  final int _targetPort;
  final int dropAfter;
  final int dropCount;
  int connections = 0;

  int get port => _server.port;

  static Future<_DroppingProxy> start(int targetPort,
      {required int dropAfter, required int dropCount}) async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final proxy = _DroppingProxy._(server, targetPort, dropAfter, dropCount);
    server.listen(proxy._accept);
    return proxy;
  }

  Future<void> _accept(Socket client) async {
    final doomed = connections++ < dropCount;
    final upstream =
        await Socket.connect(InternetAddress.loopbackIPv4, _targetPort);
    var carried = 0;
    void cut() {
      client.destroy();
      upstream.destroy();
    }

    client.listen((data) {
      carried += data.length;
      upstream.add(data);
      if (doomed && carried >= dropAfter) cut();
    }, onDone: upstream.destroy, onError: (Object _) => cut());
    upstream.listen(client.add,
        onDone: client.destroy, onError: (Object _) => cut());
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

  Future<ShareableFile> outgoing(String name, int size, int seed) async {
    final random = Random(seed);
    final bytes = List<int>.generate(size, (_) => random.nextInt(256));
    final file = File('${lan.directory.path}/outbox/$name');
    await file.create(recursive: true);
    await file.writeAsBytes(bytes);
    return ShareableFile(name: name, size: size, path: file.path);
  }

  test('a connection dropped mid-file reconnects and resumes', () async {
    final file = await outgoing('movie.bin', 6 * 1024 * 1024, 1);
    final proxy = await _DroppingProxy.start(lan.port,
        dropAfter: 3 * 1024 * 1024, dropCount: 1);

    final sent = await lan.sender
        .sendFilesToDevice(lan.targetOn(proxy.port), [file]);

    expect(sent, isTrue);
    expect(proxy.connections, 2);
    expect(await File('${lan.inbox}/movie.bin').readAsBytes(),
        await File(file.path!).readAsBytes());
    // One card per file across attempts, ending completed.
    expect(lan.sender.activeTransfers, hasLength(1));
    expect(lan.sender.activeTransfers.single.phase, TransferUiPhase.completed);
    expect(lan.tempLeftovers(), isEmpty);
    await proxy.close();
  });

  test('files that already finished are not sent again', () async {
    final done = await outgoing('a_done.txt', 10, 2);
    final big = await outgoing('b_big.bin', 6 * 1024 * 1024, 3);
    // The bundle with the small file goes first on its own connection, then
    // the large file is cut once.
    final proxy = await _DroppingProxy.start(lan.port,
        dropAfter: 3 * 1024 * 1024, dropCount: 1);

    final sent = await lan.sender
        .sendFilesToDevice(lan.targetOn(proxy.port), [done, big]);

    expect(sent, isTrue);
    expect(await File('${lan.inbox}/a_done.txt').length(), 10);
    expect(File('${lan.inbox}/a_done (1).txt').existsSync(), isFalse);
    expect(await File('${lan.inbox}/b_big.bin').length(), big.size);
    expect(lan.sender.activeTransfers.map((t) => t.phase),
        everyElement(TransferUiPhase.completed));
    await proxy.close();
  });

  test('gives up after the last retry and fails the card', () async {
    final file = await outgoing('movie.bin', 6 * 1024 * 1024, 4);
    // Each retry resumes from the receiver's partial, so the cut must stay
    // well below a third of the file or three attempts can finish it.
    final proxy = await _DroppingProxy.start(lan.port,
        dropAfter: 512 * 1024, dropCount: 99);

    await expectLater(
      lan.sender.sendFilesToDevice(lan.targetOn(proxy.port), [file]),
      throwsA(isA<LanDirectTransferStartedException>()),
    );

    // The first try plus one per configured delay.
    expect(proxy.connections, 3);
    expect(lan.sender.activeTransfers.single.phase, TransferUiPhase.failed);
    await proxy.close();
  });

  test('a rejection from the receiver is not retried', () async {
    lan.storage.enoughSpace = false;
    final file = await outgoing('movie.bin', 1024 * 1024 + 7, 5);
    final proxy =
        await _DroppingProxy.start(lan.port, dropAfter: 1 << 40, dropCount: 0);

    await expectLater(
      lan.sender.sendFilesToDevice(lan.targetOn(proxy.port), [file]),
      throwsA(isA<LanDirectTransferStartedException>()),
    );

    expect(proxy.connections, 1);
    expect(lan.sender.activeTransfers.single.phase, TransferUiPhase.failed);
    await proxy.close();
  });
}
