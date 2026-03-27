import 'dart:async';
import 'dart:convert';
import 'dart:io'
    show
        ContentType,
        Directory,
        File,
        FileMode,
        HttpClient,
        HttpHeaders,
        HttpRequest,
        HttpResponse,
        HttpServer,
        HttpStatus,
        InternetAddress,
        RawDatagramSocket,
        RawSocketEvent,
        SocketException;

import 'package:drift/drift.dart' as d;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:crypto/crypto.dart' as legacy_crypto;
import 'package:cryptography/cryptography.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:unishare_app/shared/database/database.dart';
import 'package:unishare_app/shared/models/active_transfer.dart';
import 'package:unishare_app/shared/models/shareable_file.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/shared/services/device/device_service.dart';
import 'package:unishare_app/shared/services/system/history/history_file_actions_service.dart';
import 'package:unishare_app/shared/services/system/history/history_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:unishare_app/shared/services/system/storage/storage_health_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/recovery/transfer_recovery_models.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:unishare_app/shared/utils/download_directory.dart';
import 'package:unishare_app/shared/utils/transfer_checksum.dart';
import 'package:unishare_app/shared/utils/transfer_string_utils.dart';
import 'package:unishare_app/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:unishare_app/shared/widgets/dialogs/transfer_accept_dialog.dart';
import 'package:unishare_app/shared/widgets/feedback/app_toast.dart';

part 'offline_nearby_internal_models.dart';
part 'offline_nearby_security_identity.dart';
part 'offline_nearby_security_crypto.dart';
part 'offline_nearby_security_dialogs.dart';
part 'offline_nearby_security_client.dart';
part 'offline_nearby_discovery.dart';
part 'offline_nearby_discovery_presence.dart';
part 'offline_nearby_receive.dart';
part 'offline_nearby_receive_secure.dart';
part 'offline_nearby_receive_finalize.dart';
part 'offline_nearby_receive_paths.dart';
part 'offline_nearby_send.dart';
part 'offline_nearby_send_support.dart';
part 'offline_nearby_secure_upload.dart';
part 'offline_nearby_server.dart';
part 'offline_nearby_transfers.dart';
part 'offline_nearby_recovery.dart';

class OfflineNearbyPeer {
  final String uid;
  final String displayName;
  final String deviceId;
  final String publicKey;
  final DateTime expiresAt;
  final String address;
  final int port;

  const OfflineNearbyPeer({
    required this.uid,
    required this.displayName,
    required this.deviceId,
    required this.publicKey,
    required this.expiresAt,
    required this.address,
    required this.port,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  String get key => '$uid::$deviceId::$address::$port';
}

class OfflineNearbyService extends GetxService {
  static const _windowMinutes = 15;
  static const _windowDuration = Duration(minutes: _windowMinutes);
  static const _broadcastInterval = Duration(seconds: 2);
  static const _peerGracePeriod = Duration(seconds: 5);
  static const _discoveryPort = 41541;
  static const _protocolVersion = 2;
  static const _maxTransfers = 10;
  static const _chunkSize = 128 * 1024;
  static const _identityPrivateKeyKey = 'offlineNearby.identity.privateKey';
  static const _identityPublicKeyKey = 'offlineNearby.identity.publicKey';

  final AuthService _auth;
  final DeviceService _deviceService;
  final GetStorage _storage = GetStorage();
  StreamSubscription? _authSub;

  OfflineNearbyService({AuthService? auth, DeviceService? deviceService})
      : _auth = auth ?? Get.find<AuthService>(),
        _deviceService = deviceService ?? Get.find<DeviceService>();

  final isDiscoverable = false.obs;
  final remainingSeconds = 0.obs;
  final nearbyPeers = <OfflineNearbyPeer>[].obs;
  final activeTransfers = <ActiveTransfer>[].obs;

  final Map<String, OfflineNearbyPeer> _peerCache = {};
  final Map<String, _OfflineNearbyAcceptedRequest> _acceptedRequests = {};
  final Map<String, _OfflineNearbySecureSession> _secureSessions = {};
  final Map<String, Timer> _transferCleanupTimers = {};
  SimpleKeyPair? _identityKeyPair;
  SimplePublicKey? _identityPublicKey;

  Timer? _countdownTimer;
  Timer? _expiryTimer;
  Timer? _broadcastTimer;
  Timer? _peerPruneTimer;
  RawDatagramSocket? _socket;
  HttpServer? _server;
  bool _shouldWatchNearby = false;

  @override
  void onInit() {
    super.onInit();
    _restoreNearbyRecoveryTransfers();
    _authSub = _auth.userChanges.listen((user) async {
      if (user != null && _shouldWatchNearby) {
        await _ensureSocket();
        return;
      }
      await disable();
      stopWatchingNearby(clearPeers: false);
      _clearNearbyPeersSafely();
    });
  }

  String get formattedCountdown {
    final s = remainingSeconds.value;
    final m = s ~/ 60;
    final sec = s % 60;
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  @override
  void onClose() {
    _authSub?.cancel();
    _countdownTimer?.cancel();
    _expiryTimer?.cancel();
    _broadcastTimer?.cancel();
    _peerPruneTimer?.cancel();
    for (final timer in _transferCleanupTimers.values) {
      timer.cancel();
    }
    _transferCleanupTimers.clear();
    _socket?.close();
    _server?.close(force: true);
    super.onClose();
  }
}
