import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/lan/webrtc_lan_frame_socket.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/lan/webrtc_lan_handshake.dart';

void main() {
  test('the right token connects and frames round-trip', () async {
    final listener = await WebRTCLanListener.bind(transferId: 't');
    final accepted = listener.acceptOne();
    final client = await connectWebRtcLan(
        host: '127.0.0.1',
        allowLoopback: true,
        port: listener.port,
        token: listener.token,
        transferId: 't');
    final server = await accepted;
    expect(client, isNotNull);
    expect(server, isNotNull);
    final received = server!.frames.first;
    await client!.sendFrame(Uint8List.fromList([1, 2, 3]));
    expect(await received, [1, 2, 3]);
    client.close();
    server.close();
  });

  test('a wrong token is refused and the real one still works', () async {
    final listener = await WebRTCLanListener.bind(transferId: 't');
    final accepted = listener.acceptOne();
    final wrong = await connectWebRtcLan(
        host: '127.0.0.1',
        allowLoopback: true,
        port: listener.port,
        token: newWebRtcLanToken(),
        transferId: 't',
        timeout: const Duration(milliseconds: 600));
    expect(wrong, isNull);
    final right = await connectWebRtcLan(
        host: '127.0.0.1',
        allowLoopback: true,
        port: listener.port,
        token: listener.token,
        transferId: 't');
    expect(right, isNotNull);
    expect(await accepted, isNotNull);
    right!.close();
  });

  test('a token is single use: the listener is closed after one connection',
      () async {
    final listener = await WebRTCLanListener.bind(transferId: 't');
    final port = listener.port;
    final accepted = listener.acceptOne();
    final first = await connectWebRtcLan(
        host: '127.0.0.1',
        allowLoopback: true,
        port: port,
        token: listener.token,
        transferId: 't');
    expect(first, isNotNull);
    await accepted;
    final second = await connectWebRtcLan(
        host: '127.0.0.1',
        allowLoopback: true,
        port: port,
        token: listener.token,
        transferId: 't',
        timeout: const Duration(milliseconds: 500));
    expect(second, isNull);
    first!.close();
  });

  test('a token for another transfer id is refused', () async {
    final listener = await WebRTCLanListener.bind(transferId: 't');
    final accepted = listener.acceptOne(timeout: const Duration(seconds: 1));
    final other = await connectWebRtcLan(
        host: '127.0.0.1',
        allowLoopback: true,
        port: listener.port,
        token: listener.token,
        transferId: 'other',
        timeout: const Duration(milliseconds: 500));
    expect(other, isNull);
    expect(await accepted, isNull);
  });

  test('the listener gives up when nobody connects', () async {
    final listener = await WebRTCLanListener.bind(transferId: 't');
    expect(await listener.acceptOne(timeout: const Duration(milliseconds: 100)),
        isNull);
  });

  test('only private hosts are dialed', () {
    expect(isWebRtcLanHostAllowed('192.168.1.5'), isTrue);
    expect(isWebRtcLanHostAllowed('10.0.0.2'), isTrue);
    expect(isWebRtcLanHostAllowed('172.20.1.1'), isTrue);
    expect(isWebRtcLanHostAllowed('8.8.8.8'), isFalse);
    expect(isWebRtcLanHostAllowed('172.32.0.1'), isFalse);
    expect(isWebRtcLanHostAllowed('example.com'), isFalse);
    expect(isWebRtcLanHostAllowed('::1'), isFalse);
    expect(isWebRtcLanHostAllowed('127.0.0.1'), isFalse);
  });

  test('a loopback offer is not dialed', () async {
    final listener = await WebRTCLanListener.bind(transferId: 't');
    addTearDown(listener.close);
    expect(
        await connectWebRtcLan(
            host: '127.0.0.1',
            port: listener.port,
            token: listener.token,
            transferId: 't'),
        isNull);
  });

  test('frames split into many reads arrive whole and in order', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(server.close);
    final accepted = server.first;
    final client = await Socket.connect(server.address, server.port);
    addTearDown(client.destroy);
    final framed = WebRTCLanFrameSocket(await accepted)
      ..start()
      ..startFraming();
    addTearDown(framed.close);
    final frames = framed.frames.take(3).toList();
    // Frames of 5, 0 and 3 bytes, cut inside headers and bodies.
    final wire = [0, 0, 0, 5, 1, 2, 3, 4, 5, 0, 0, 0, 0, 0, 0, 0, 3, 6, 7, 8];
    for (var i = 0; i < wire.length; i += 3) {
      client.add(wire.sublist(i, min(i + 3, wire.length)));
      await client.flush();
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(await frames.timeout(const Duration(seconds: 5)), [
      [1, 2, 3, 4, 5],
      <int>[],
      [6, 7, 8],
    ]);
  });
}
