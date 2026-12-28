import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/signaling/webrtc_signaling_models.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';

import 'peer_test_support.dart';
import 'transfer_workflow_support.dart';

const _fileSize = 6 * 1024 * 1024;

final Uint8List _content = () {
  final rng = Random(7);
  return Uint8List.fromList(List.generate(_fileSize, (_) => rng.nextInt(256)));
}();

class _Pair {
  _Pair(this.receiver, this.sender, this.channel);
  final TransferHarness receiver;
  final PeerHarness sender;
  final RecordingChannel channel;

  int get channelBinaryFrames => channel.sent.where((m) => m.isBinary).length;

  Set<String> get receiverControl =>
      receiver.controlMessages.map((m) => m['type'] as String).toSet();
  Set<String> get senderControl => channel.sent
      .where((m) => !m.isBinary)
      .map((m) => m.text)
      .map((t) => RegExp(r'"type":"([a-z_]+)"').firstMatch(t)!.group(1)!)
      .toSet();
}

Future<_Pair> _connect({bool lan = true}) async {
  final receiver = TransferHarness();
  await receiver.init();
  final sender = PeerHarness(uid: 'sender');
  final peer = await sender.connect(targetUserId: 'me');
  peer.channel.open();
  peer.channel.respond = (message) => receiver.channel.onMessage!(
      message.isBinary
          ? RTCDataChannelMessage.fromBinary(Uint8List.fromList(message.binary))
          : message);
  receiver.channel.respond = peer.channel.onMessage;
  receiver.manager.lanHostResolver = () async => '127.0.0.1';
  sender.manager.lanConnectTimeout = const Duration(milliseconds: 400);
  sender.manager.lanAllowLoopback = true;
  if (lan) {
    receiver.manager.debugEnableLanFastPath('session');
    sender.manager.debugEnableLanFastPath('session');
  }
  addTearDown(() async {
    sender.dispose();
    await receiver.dispose();
  });
  return _Pair(receiver, sender, peer.channel);
}

Future<void> _send(
  _Pair pair, {
  Stream<List<int>> Function(int offset)? source,
}) async {
  pair.receiver.plan(size: _fileSize);
  final result = await pair.sender.manager
      .sendData(
        name: 'file.txt',
        size: _fileSize,
        transferId: 'file',
        transferSessionId: 'session',
        sha256: sha256.convert(_content).toString(),
        createStream: source ??
            (_) => Stream.fromIterable([
                  for (var i = 0; i < _fileSize; i += 100000)
                    _content.sublist(i, min(i + 100000, _fileSize)),
                ]),
      )
      .timeout(const Duration(seconds: 30));
  expect(result.isCompleted, isTrue);
  expect(await File('${pair.receiver.directory.path}/file.txt').readAsBytes(),
      _content);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a LAN friend transfer moves its bytes over the socket', () async {
    final pair = await _connect();
    await _send(pair);
    expect(pair.receiverControl, contains('lan_upgrade_offer'));
    expect(pair.senderControl, contains('lan_flush'));
    expect(pair.channelBinaryFrames, 0);
    expect(pair.sender.manager.debugEvents.map((e) => e.stage),
        contains('lan_upgrade_connected'));
    expect(pair.receiver.manager.debugEvents.map((e) => e.stage),
        isNot(contains('lan_upgrade_dropped')));
  });

  test('an offer is not dialed once ICE has settled on an internet route',
      () async {
    final pair = await _connect();
    pair.sender.peers.single.reports = [
      StatsReport('pair', 'candidate-pair', 0, {
        'localCandidateId': 'local',
        'remoteCandidateId': 'remote',
        'state': 'succeeded',
        'selected': true,
      }),
      for (final side in ['local', 'remote'])
        StatsReport(side, '$side-candidate', 0,
            {'candidateType': 'srflx', 'address': '203.0.113.7'}),
    ];
    await _send(pair);
    expect(pair.receiverControl, contains('lan_upgrade_offer'));
    expect(pair.channelBinaryFrames, greaterThan(0));
    expect(pair.sender.manager.debugEvents.map((e) => e.stage),
        isNot(contains('lan_upgrade_connected')));
  });

  test('an unreachable offer falls back to the data channel', () async {
    final pair = await _connect();
    pair.receiver.manager.lanHostResolver = () async => '10.255.255.1';
    await _send(pair);
    expect(pair.sender.manager.debugEvents.map((e) => e.stage),
        contains('lan_upgrade_connect_failed'));
    expect(pair.channelBinaryFrames, greaterThan(0));
    expect(pair.senderControl, isNot(contains('lan_flush')));
  });

  test('a socket drop mid-file resumes on the data channel', () async {
    final pair = await _connect();
    Stream<List<int>> source(int offset) async* {
      for (var i = offset; i < _fileSize; i += 100000) {
        if (i >= 3 * 1024 * 1024 && i < 3 * 1024 * 1024 + 100000) {
          expect(pair.sender.manager.debugHasLanSocket('session'), isTrue);
          pair.sender.manager.debugDropLanSocket('session');
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
        yield _content.sublist(i, min(i + 100000, _fileSize));
      }
    }

    await _send(pair, source: source);
    expect(pair.sender.manager.debugEvents.map((e) => e.stage),
        contains('lan_upgrade_fallback'));
    expect(pair.channelBinaryFrames, greaterThan(0));
    expect(pair.channelBinaryFrames, lessThan(_fileSize ~/ (256 * 1024)));
  });

  test('a peer without the flag is sent exactly as before', () async {
    final pair = await _connect(lan: false);
    await _send(pair);
    expect(pair.receiverControl, isNot(contains('lan_upgrade_offer')));
    expect(pair.senderControl, isNot(contains('lan_flush')));
    expect(pair.channelBinaryFrames, greaterThan(0));
    expect(
        webRtcLocalTransferFeatures.contains(webRtcFeatureLanFastPath), isTrue);
  });
}
