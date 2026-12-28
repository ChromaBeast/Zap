import 'package:zap/features/transfers/shared/services/nearby_send_result.dart';
import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'package:zap/shared/services/device/foreground_service_manager.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:io'
    show
        ContentType,
        Directory,
        File,
        FileMode,
        HttpClient,
        HttpClientResponse,
        HttpHeaders,
        HttpRequest,
        HttpResponse,
        HttpServer,
        HttpStatus,
        InternetAddress,
        RawDatagramSocket,
        RawSocketEvent,
        RandomAccessFile,
        SocketException;
import 'package:drift/drift.dart' as d;
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:crypto/crypto.dart' as legacy_crypto;
import 'package:cryptography/cryptography.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/network/local_network_platform_service.dart';
import 'package:zap/shared/services/system/history/history_file_actions_service.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';
import 'package:zap/shared/services/system/storage/secure_storage_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/admission/transfer_admission_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/cancel/transfer_cancel_router.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_diagnostics_policy.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/auto_accept_guard.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/sender_label.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/utils/macos_quarantine.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transport_transfer_support.dart';
import 'package:zap/shared/utils/download_directory.dart';
import 'package:zap/shared/utils/transfer_checksum.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_request_payload.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart'
    show TransferRequest;
import 'offline_nearby_cipher_factory.dart';
import 'offline_nearby_friend_approval.dart';
import 'offline_nearby_request_guard.dart';
import 'offline_nearby_receive_digest.dart';
import 'offline_nearby_pairing.dart';
import 'offline_nearby_dialog_gate.dart';
import 'offline_nearby_presence_limits.dart';
import 'offline_nearby_request_limiter.dart';
import 'offline_nearby_saved_write.dart';
import 'offline_nearby_stream_frames.dart';
part 'offline_nearby_internal_models.dart';
part 'offline_nearby_security_identity.dart';
part 'offline_nearby_security_crypto.dart';
part 'offline_nearby_security_dialogs.dart';
part 'offline_nearby_security_client.dart';
part 'offline_nearby_friend_lan_auth.dart';
part 'offline_nearby_availability.dart';
part 'offline_nearby_discovery.dart';
part 'offline_nearby_discovery_socket.dart';
part 'offline_nearby_discovery_presence.dart';
part 'offline_nearby_matching.dart';
part 'offline_nearby_readiness.dart';
part 'offline_nearby_service_lifecycle.dart';
part 'offline_nearby_receive.dart';
part 'offline_nearby_receive_upload.dart';
part 'offline_nearby_receive_secure.dart';
part 'offline_nearby_receive_finalize.dart';
part 'offline_nearby_receive_paths.dart';
part 'offline_nearby_send.dart';
part 'offline_nearby_send_support.dart';
part 'offline_nearby_secure_upload.dart';
part 'offline_nearby_secure_upload_stream.dart';
part 'offline_nearby_receive_stream.dart';
part 'offline_nearby_stream_debug.dart';
part 'offline_nearby_server.dart';
part 'offline_nearby_server_confirm.dart';
part 'offline_nearby_transfers.dart';
part 'offline_nearby_transfer_cancellation.dart';
part 'offline_nearby_recovery.dart';

class LocalNearbyService extends AppResource
    with WidgetsBindingObserver
    implements SmartTransferLocalGateway, SmartTransferLocalResultGateway {
  static const _windowMinutes = 15;
  static const _windowDuration = Duration(minutes: _windowMinutes);
  static const _broadcastInterval = Duration(seconds: 2);
  static const _peerGracePeriod = Duration(seconds: 5);
  static const _discoveryPort = 41541;
  static const _protocolVersion = 3;
  static const _maxTransfers = 25;
  static const _chunkSize = 1024 * 1024;
  static const _maxUploadPayloadBytes = 2 * 1024 * 1024;
  static const _maxRequestPayloadBytes = 64 * 1024;
  static const _maxConfirmPayloadBytes = 16 * 1024;
  static const _maxCancelPayloadBytes = 16 * 1024;
  static const _identityPrivateKeyKey = 'offlineNearby.identity.privateKey';
  static const _identityPublicKeyKey = 'offlineNearby.identity.publicKey';
  static const _friendUsedIdsKey = 'offlineNearby.friendUsedIds';

  /// How long an accept prompt may hold one of the few request slots.
  static const _promptTimeout = Duration(minutes: 1);
  static const _capabilitiesTimeout = Duration(seconds: 5);
  final AuthService _auth;
  final DeviceService _deviceService;
  final GetStorage _storage = GetStorage();
  final SecureStorageService _secureStorage = Zap.find<SecureStorageService>();
  StreamSubscription? _authSub;

  LocalNearbyService({
    AuthService? auth,
    DeviceService? deviceService,
    TransferCancelRouter? cancelRouter,
  })  : _auth = auth ?? Zap.find<AuthService>(),
        _deviceService = deviceService ?? Zap.find<DeviceService>(),
        _cancelRouter = cancelRouter {
    cancelRouter?.register('offline_nearby', _cancelRoute);
  }

  final TransferCancelRouter? _cancelRouter;
  late final TransferCanceller _cancelRoute = _cancelOwnedTransfer;

  final isDiscoverable = false.signal;
  final remainingSeconds = 0.signal;
  final nearbyPeers = <LocalNearbyPeer>[].signal;
  final activeTransfers = <ActiveTransfer>[].signal;
  final availability = LocalNearbyAvailability.ready().signal;

  final Map<String, LocalNearbyPeer> _peerCache = {};
  final OfflineNearbyRequestLimiter _requestLimiter =
      OfflineNearbyRequestLimiter();
  final Map<String, _OfflineNearbyAcceptedRequest> _acceptedRequests = {};
  final Map<String, _OfflineNearbySecureSession> _secureSessions = {};
  final NearbyUsedIds _usedRequestIds = NearbyUsedIds();
  NearbyUsedIds? _loadedFriendUsedIds;
  OfflineNearbyCipher? _cipherPool;
  final Map<String, Timer> _transferCleanupTimers = {};
  final Set<String> _cancelledNearbyTransferIds = <String>{};
  final Set<String> _loggedNearbyCancellationIds = <String>{};
  final Map<String, RandomAccessFile> _activeReceiveFiles = {};
  SimpleKeyPair? _identityKeyPair;
  SimplePublicKey? _identityPublicKey;
  DateTime? _discoveryStartTime;

  Timer? _countdownTimer;
  Timer? _expiryTimer;
  Timer? _broadcastTimer;
  Timer? _peerPruneTimer;
  RawDatagramSocket? _socket;
  HttpServer? _server;
  bool _socketInitialized = false;
  bool _serverInitialized = false;
  Future<void>? _socketInitFuture;
  Future<void>? _serverInitFuture;
  bool _shouldWatchNearby = false;
  bool _shouldAdvertiseOwnDevices = false;
  AppLifecycleState _lifecycleState = AppLifecycleState.resumed;

  bool get _isLifecycleActive =>
      AppPlatform.isWindows ||
      ForegroundServiceManager.isRunning ||
      _lifecycleState == AppLifecycleState.resumed ||
      _lifecycleState == AppLifecycleState.inactive;

  @override
  void startWatchingNearby() {
    OfflineNearbyDiscovery(this).startWatchingNearby();
  }

  @override
  Future<void> startOwnDevicePresence() {
    return OfflineNearbyReadiness(this).startOwnDevicePresence();
  }

  @override
  Future<LocalNearbyPeer?> waitForDevicePeer({
    required String uid,
    required String deviceId,
    Duration timeout = const Duration(milliseconds: 1500),
  }) {
    return OfflineNearbyMatching(this)
        .waitForDevicePeer(uid: uid, deviceId: deviceId, timeout: timeout);
  }

  @override
  Future<LocalNearbyPeer?> waitForUserPeer(
    String uid, {
    Duration timeout = const Duration(milliseconds: 1500),
  }) =>
      OfflineNearbyMatching(this).waitForUserPeer(uid, timeout: timeout);

  @override
  Future<bool> sendFilesToPeer(
    LocalNearbyPeer peer,
    List<ShareableFile> files, {
    List<String>? transferIds,
    Duration handshakeTimeout = const Duration(seconds: 4),
    bool silentFailure = false,
    String? friendSessionId,
    String? friendSecret,
  }) async =>
      (await sendFilesToPeerWithResult(peer, files,
              transferIds: transferIds,
              handshakeTimeout: handshakeTimeout,
              silentFailure: silentFailure,
              friendSessionId: friendSessionId,
              friendSecret: friendSecret))
          .started;

  @override
  Future<NearbySendResult> sendFilesToPeerWithResult(
    LocalNearbyPeer peer,
    List<ShareableFile> files, {
    List<String>? transferIds,
    bool silentFailure = false,
    Duration handshakeTimeout = const Duration(seconds: 4),
    String? friendSessionId,
    String? friendSecret,
    void Function()? onTransferStarted,
  }) =>
      OfflineNearbySend(this).sendFilesToPeerWithResult(
        peer,
        files,
        transferIds: transferIds,
        silentFailure: silentFailure,
        handshakeTimeout: handshakeTimeout,
        friendSessionId: friendSessionId,
        friendSecret: friendSecret,
        onTransferStarted: onTransferStarted,
      );

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _offlineNearbyHandleLifecycleState(this, state);
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _restoreNearbyRecoveryTransfers();
    _authSub = _auth.userChanges.listen((user) async {
      if (user != null && (_shouldWatchNearby || _shouldAdvertiseOwnDevices)) {
        await _offlineNearbyStartWatchingNearbySafely(this);
        if (_shouldAdvertiseOwnDevices) {
          await _ensureServer();
          _restartPresenceBroadcasting();
        }
        return;
      }
      await disable();
      await stopOwnDevicePresence();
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

  bool get _isNearbySessionExpired {
    final start = _discoveryStartTime;
    if (start == null) return false;
    return DateTime.now().isAfter(start.add(_windowDuration));
  }

  @override
  Future<void> cancelTransfer(String transferId) async {
    await _cancelTransferById(transferId);
  }

  @override
  void onClose() {
    _cancelRouter?.unregister('offline_nearby', _cancelRoute);
    _cipherPool?.dispose();
    _cipherPool = null;
    _offlineNearbyOnClose(this);
    super.onClose();
  }

  void _setAvailability(LocalNearbyAvailability value) =>
      _offlineNearbySetAvailability(this, value);
}

typedef OfflineNearbyService = LocalNearbyService;
