import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/shared/models/realtime_presence_models.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_function_calls.dart';

part 'discovery_service_nearby.dart';
part 'discovery_service_network_hint.dart';

/// A single nearby device that has an active discovery window.
class DiscoveryPeer {
  final String uid;
  final String displayName;
  final String deviceId;
  final DateTime expiresAt;
  final String networkHintHash;
  final DateTime? webrtcReadyAt;
  final int? webrtcProtocolVersion;
  final bool supportsCandidateBatching;

  const DiscoveryPeer({
    required this.uid,
    required this.displayName,
    required this.deviceId,
    required this.expiresAt,
    required this.networkHintHash,
    required this.webrtcReadyAt,
    required this.webrtcProtocolVersion,
    required this.supportsCandidateBatching,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isWebRtcReady => webrtcReadyAt != null;

  factory DiscoveryPeer.fromPayload(DiscoveryWindowPayload payload) {
    return DiscoveryPeer(
      uid: payload.uid,
      displayName: payload.displayName,
      deviceId: payload.deviceId,
      expiresAt: DateTime.fromMillisecondsSinceEpoch(payload.expiresAtMs),
      networkHintHash: payload.networkHintHash,
      webrtcReadyAt: payload.webrtcReadyAtMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(payload.webrtcReadyAtMs!),
      webrtcProtocolVersion: payload.webrtcProtocolVersion,
      supportsCandidateBatching: payload.supportsCandidateBatching,
    );
  }
}

/// Manages device-scoped discovery windows under `discovery/{networkHash}`.
class DiscoveryService extends AppResource {
  static const _windowMinutes = 15;
  static const _windowDuration = Duration(minutes: _windowMinutes);
  static const _serverNetworkHintTtl = Duration(minutes: 5);

  final FirebaseDatabase _db;
  final AuthService _auth;
  final Future<String?> Function(String deviceId) _fetchNetworkHint;

  StreamSubscription? _authSub;
  StreamSubscription<DatabaseEvent>? _nearbySub;

  DiscoveryService({
    FirebaseDatabase? db,
    AuthService? auth,
    Future<String?> Function(String deviceId)? fetchNetworkHint,
  })  : _db = db ?? FirebaseDatabase.instance,
        _auth = auth ?? Zap.find<AuthService>(),
        _fetchNetworkHint = fetchNetworkHint ?? _fetchNetworkHintFromServer;

  final isDiscoverable = false.signal;
  final remainingSeconds = 0.signal;
  final nearbyPeers = <DiscoveryPeer>[].signal;

  Timer? _countdownTimer;
  Timer? _expiryTimer;
  DatabaseReference? _myRef;
  String? _activeNearbyNetworkHintHash;
  bool _shouldWatchNearby = false;
  int _nearbyWatchGeneration = 0;
  String? _serverNetworkHint;
  String? _serverNetworkHintLocalKey;
  DateTime? _serverNetworkHintFetchedAt;

  @override
  void onInit() {
    super.onInit();
    _authSub = _auth.userChanges.listen((user) {
      if (user != null && _shouldWatchNearby) {
        unawaited(_startWatchingNearbyInternal());
      } else {
        stopWatchingNearby(clearPeers: false);
        _clearNearbyPeersSafely();
      }
    });
  }

  Future<bool> enable() async {
    if (isDiscoverable.value) return true;

    final user = _auth.currentUser;
    if (user == null) return false;

    final deviceService = Zap.find<DeviceService>();
    final deviceId = deviceService.currentDeviceId;
    final networkHintHash = await _resolveDiscoveryNetworkHint();
    if (deviceId == null ||
        deviceId.isEmpty ||
        networkHintHash == null ||
        networkHintHash.isEmpty) {
      return false;
    }

    final name = user.displayName ?? user.email?.split('@').first ?? 'Someone';
    final expiresAt =
        DateTime.now().add(_windowDuration).millisecondsSinceEpoch;
    int? webrtcReadyAtMs;
    if (Zap.isRegistered<WebRTCManager>()) {
      final manager = Zap.find<WebRTCManager>();
      final supported = await manager.verifyPeerConnectionSupport();
      if (supported) {
        webrtcReadyAtMs = DateTime.now().millisecondsSinceEpoch;
      }
    }

    _myRef = _db.ref('discovery/$networkHintHash/${user.uid}/$deviceId');
    final payload = DiscoveryWindowPayload(
      uid: user.uid,
      displayName: name,
      deviceId: deviceId,
      expiresAtMs: expiresAt,
      networkHintHash: networkHintHash,
      webrtcReadyAtMs: webrtcReadyAtMs,
      webrtcProtocolVersion: 1,
      supportsCandidateBatching: true,
    );

    await _myRef!.set({
      ...payload.toJson(),
      'openedAt': ServerValue.timestamp,
    });
    await _myRef!.onDisconnect().remove();

    isDiscoverable.value = true;
    remainingSeconds.value = _windowDuration.inSeconds;

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (remainingSeconds.value > 0) {
        remainingSeconds.value--;
      }
    });

    _expiryTimer?.cancel();
    _expiryTimer = Timer(_windowDuration, disable);
    return true;
  }

  Future<void> disable() async {
    _countdownTimer?.cancel();
    _expiryTimer?.cancel();
    _countdownTimer = null;
    _expiryTimer = null;
    isDiscoverable.value = false;
    remainingSeconds.value = 0;
    await _myRef?.remove();
    _myRef = null;
  }

  String get formattedCountdown {
    final s = remainingSeconds.value;
    final m = s ~/ 60;
    final sec = s % 60;
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  void startWatchingNearby() {
    _shouldWatchNearby = true;
    unawaited(_startWatchingNearbyInternal());
  }

  @override
  void onClose() {
    _authSub?.cancel();
    _countdownTimer?.cancel();
    _expiryTimer?.cancel();
    _nearbySub?.cancel();
    super.onClose();
  }
}
