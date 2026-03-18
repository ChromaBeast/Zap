import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/auth/auth_service.dart';
import 'package:unishare_app/core/services/device/device_service.dart';

/// A single peer who has opened their 15-minute discovery window.
class DiscoveryPeer {
  final String uid;
  final String displayName;
  final String deviceId;
  final DateTime expiresAt;

  const DiscoveryPeer({
    required this.uid,
    required this.displayName,
    required this.deviceId,
    required this.expiresAt,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  factory DiscoveryPeer.fromSnapshot(String uid, Map data) {
    return DiscoveryPeer(
      uid: uid,
      displayName: data['displayName'] as String? ?? 'Unknown',
      deviceId: data['deviceId'] as String? ?? '',
      expiresAt:
          DateTime.fromMillisecondsSinceEpoch((data['expiresAt'] as int?) ?? 0),
    );
  }
}

/// Manages the RTDB `discovery/{uid}` node.
///
/// Recipient side: call [enable] to open a 15-min window. The node is
/// removed automatically when the timer fires or the app disconnects.
///
/// Sender side: watch [nearbyPeers] — it filters out expired entries.
class DiscoveryService extends GetxService {
  static const _windowMinutes = 15;
  static const _windowDuration = Duration(minutes: _windowMinutes);

  final FirebaseDatabase _db;
  final AuthService _auth;
  StreamSubscription? _authSub;
  DiscoveryService({FirebaseDatabase? db, AuthService? auth})
      : _db = db ?? FirebaseDatabase.instance,
        _auth = auth ?? Get.find<AuthService>();

  // ── Observables ───────────────────────────────────────────────
  final isDiscoverable = false.obs;
  final remainingSeconds = 0.obs;
  final nearbyPeers = <DiscoveryPeer>[].obs;

  Timer? _countdownTimer;
  Timer? _expiryTimer;
  StreamSubscription? _nearbySubscription;
  DatabaseReference? _myRef;

  @override
  void onInit() {
    super.onInit();
    _authSub = _auth.userChanges.listen((user) {
      if (user != null) {
        _startWatchingNearbyInternal();
      } else {
        stopWatchingNearby();
        nearbyPeers.clear();
      }
    });

    if (_auth.currentUser != null) {
      _startWatchingNearbyInternal();
    }
  }

  // ── Recipient API ─────────────────────────────────────────────

  Future<void> enable() async {
    if (isDiscoverable.value) return;

    final auth = Get.find<AuthService>();
    final user = auth.currentUser;
    if (user == null) return;

    final name = user.displayName ?? user.email?.split('@').first ?? 'Someone';
    final expiresAt =
        DateTime.now().add(_windowDuration).millisecondsSinceEpoch;

    final deviceId = Get.find<DeviceService>().currentDeviceId;
    if (deviceId == null) return;

    _myRef = _db.ref('discovery/${user.uid}');

    await _myRef!.set({
      'displayName': name,
      'deviceId': deviceId,
      'expiresAt': expiresAt,
      'openedAt': ServerValue.timestamp,
    });

    // Clean up if the app disconnects mid-session.
    await _myRef!.onDisconnect().remove();

    isDiscoverable.value = true;
    remainingSeconds.value = _windowDuration.inSeconds;

    // Countdown every second.
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (remainingSeconds.value > 0) {
        remainingSeconds.value--;
      }
    });

    // Auto-disable after the full window.
    _expiryTimer?.cancel();
    _expiryTimer = Timer(_windowDuration, disable);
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

  // ── Sender API ────────────────────────────────────────────────

  void startWatchingNearby() {
    _startWatchingNearbyInternal();
  }

  void _startWatchingNearbyInternal() {
    if (_auth.currentUser == null) return;
    _nearbySubscription?.cancel();
    _nearbySubscription = _db.ref('discovery').onValue.listen((event) {
      final raw = event.snapshot.value as Map?;
      if (raw == null) {
        nearbyPeers.value = [];
        return;
      }

      final myUid = Get.find<AuthService>().currentUser?.uid;
      final now = DateTime.now();

      final peers = raw.entries
          .where((e) => e.key != myUid) // exclude self
          .map((e) {
            final data = Map<String, dynamic>.from(e.value as Map);
            return DiscoveryPeer.fromSnapshot(e.key as String, data);
          })
          .where((p) => p.expiresAt.isAfter(now))
          .toList();

      nearbyPeers.value = peers;
    }, onError: (e) {
      Get.log('Discovery: failed to read nearby peers: $e');
      stopWatchingNearby();
      nearbyPeers.clear();
    });
  }

  void stopWatchingNearby() {
    _nearbySubscription?.cancel();
    _nearbySubscription = null;
  }

  @override
  void onClose() {
    _authSub?.cancel();
    _countdownTimer?.cancel();
    _expiryTimer?.cancel();
    _nearbySubscription?.cancel();
    super.onClose();
  }
}
