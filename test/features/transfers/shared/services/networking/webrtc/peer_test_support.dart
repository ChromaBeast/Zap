import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:zap/features/transfers/shared/services/transfer/cancel/transfer_cancel_router.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/turn/turn_credentials_service.dart';
import 'package:zap/shared/state/zap.dart';

import 'webrtc_manager_test_fakes.dart';

class RecordingChannel extends Fake implements RTCDataChannel {
  @override
  RTCDataChannelState state = RTCDataChannelState.RTCDataChannelConnecting;
  @override
  String get label => 'fileTransfer';
  @override
  int bufferedAmount = 0;
  @override
  int? bufferedAmountLowThreshold = 0;
  @override
  void Function(RTCDataChannelState)? onDataChannelState;
  @override
  void Function(RTCDataChannelMessage)? onMessage;
  @override
  void Function(int, int)? onBufferedAmountChange;
  final sent = <RTCDataChannelMessage>[];
  void Function(RTCDataChannelMessage)? respond;
  int closeCalls = 0;

  @override
  Future<void> send(RTCDataChannelMessage message) async {
    sent.add(message.isBinary
        ? RTCDataChannelMessage.fromBinary(Uint8List.fromList(message.binary))
        : message);
    respond?.call(message);
  }

  void receive(Map<String, dynamic> message) =>
      onMessage?.call(RTCDataChannelMessage(jsonEncode(message)));

  void open() {
    state = RTCDataChannelState.RTCDataChannelOpen;
    onDataChannelState?.call(state);
  }

  @override
  Future<void> close() async {
    closeCalls++;
    state = RTCDataChannelState.RTCDataChannelClosed;
  }
}

class RecordingPeer extends Fake implements RTCPeerConnection {
  final channel = RecordingChannel();
  @override
  RTCPeerConnectionState connectionState =
      RTCPeerConnectionState.RTCPeerConnectionStateNew;
  @override
  RTCIceConnectionState iceConnectionState =
      RTCIceConnectionState.RTCIceConnectionStateNew;
  @override
  void Function(RTCPeerConnectionState)? onConnectionState;
  @override
  void Function(RTCIceConnectionState)? onIceConnectionState;
  @override
  void Function(RTCIceGatheringState)? onIceGatheringState;
  @override
  void Function(RTCDataChannel)? onDataChannel;
  @override
  void Function(RTCIceCandidate)? onIceCandidate;
  final descriptions = <RTCSessionDescription>[];
  RTCSessionDescription? remoteDescription;
  final offers = <Map<String, dynamic>?>[];
  final candidates = <RTCIceCandidate>[];
  List<StatsReport> reports = [];
  Map<String, dynamic>? configuration;
  RTCDataChannelInit? channelInit;
  int closeCalls = 0;
  @override
  Future<RTCDataChannel> createDataChannel(
      String label, RTCDataChannelInit init) async {
    channelInit = init;
    return channel;
  }

  @override
  Future<RTCSessionDescription> createOffer(
      [Map<String, dynamic>? constraints]) async {
    offers.add(constraints);
    return RTCSessionDescription('test-sdp', 'offer');
  }

  @override
  Future<void> setLocalDescription(RTCSessionDescription description) async {
    descriptions.add(description);
  }

  @override
  Future<void> setRemoteDescription(RTCSessionDescription description) async {
    remoteDescription = description;
    descriptions.add(description);
  }

  @override
  Future<RTCSessionDescription?> getRemoteDescription() async =>
      remoteDescription;

  @override
  Future<RTCSessionDescription> createAnswer(
          [Map<String, dynamic>? constraints]) async =>
      RTCSessionDescription('test-answer', 'answer');

  @override
  Future<void> addCandidate(RTCIceCandidate candidate) async {
    candidates.add(candidate);
  }

  @override
  Future<List<StatsReport>> getStats([MediaStreamTrack? track]) async =>
      reports;

  @override
  Future<void> setConfiguration(Map<String, dynamic> config) async {
    configuration = config;
  }

  @override
  Future<void> close() async {
    closeCalls++;
    connectionState = RTCPeerConnectionState.RTCPeerConnectionStateClosed;
  }
}

class PeerHarness {
  final logs = ZapLogCapture();
  final db = FakeSignalFirebaseDatabase();
  final peers = <RecordingPeer>[];
  final configurations = <Map<String, dynamic>>[];
  late final WebRTCManager manager;
  PeerHarness(
      {String uid = 'me',
      bool failCreation = false,
      TurnCredentialsService? turnCredentialsService,
      TransferCancelRouter? cancelRouter}) {
    logs.install();
    Zap.testMode = true;
    manager = WebRTCManager(
      auth: FakeWebRTCAuthService(uid: uid),
      db: db,
      turnCredentialsService:
          turnCredentialsService ?? FakeTurnCredentialsService(),
      peerConnectionFactory: (configuration) async {
        if (failCreation) throw StateError('Native plugin unavailable');
        configurations.add(configuration);
        final peer = RecordingPeer();
        peers.add(peer);
        return peer;
      },
      cancelRouter: cancelRouter,
    );
  }

  Future<RecordingPeer> connect(
      {String session = 'session', String? targetUserId}) async {
    await manager.startConnection('remote-device',
        transferSessionId: session, targetUserId: targetUserId);
    return peers.last;
  }

  void dispose() {
    manager.dispose();
    db.dispose();
    Zap.reset();
    logs.restore();
  }
}

Future<void> flushPeerCallbacks() =>
    Future<void>.delayed(const Duration(milliseconds: 20));
