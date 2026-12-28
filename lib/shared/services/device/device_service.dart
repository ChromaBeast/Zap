import 'dart:async';
import 'dart:convert';
import 'dart:io' show InternetAddressType, NetworkInterface;
import 'package:zap/shared/utils/platform_detector.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'device_installation_identity.dart';

part 'device_service_registration.dart';
part 'device_service_network_context.dart';
part 'device_service_presence.dart';
part 'device_service_visibility.dart';
part 'device_service_utils.dart';

class DeviceService extends AppResource
    with WidgetsBindingObserver
    implements SmartTransferDeviceGateway {
  final FirebaseDatabase _db;
  final FirebaseAuth _auth;
  GetStorage? _injectedPrefsStorage;
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  String? _currentDeviceId;
  String? _lastRegisteredUid;
  String? _pendingRegistrationUid;
  String? _currentIpAddress;
  String? _currentLocalNetworkPrefix;
  StreamSubscription<User?>? _authSub;

  DeviceService({FirebaseDatabase? db, FirebaseAuth? auth, GetStorage? storage})
      : _db = db ?? FirebaseDatabase.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _injectedPrefsStorage = storage;

  /// Base prefix of the per-account [GetStorage] cache key holding the
  /// "share online status" preference; the signed-in UID is appended so
  /// accounts sharing a device never inherit each other's visibility.
  static const _shareOnlineStatusKey = 'presence.shareOnlineStatus';

  /// Resolved lazily: constructing a [GetStorage] container needs the Flutter
  /// binding, and tests build a DeviceService before one exists.
  GetStorage get _prefsStorage => _injectedPrefsStorage ??= GetStorage();

  final _myDevices = <DeviceModel>[].signal;
  final _isLoading = false.signal;
  final Map<String, DeviceModel> _devicesById = {};

  /// Whether this account's presence is published to friends. See
  /// `device_service_visibility.dart` — the flag gates every write to
  /// `presence/{uid}/{deviceId}`.
  final shareOnlineStatus = true.signal;

  /// The account whose preference [shareOnlineStatus] holds. Null or another
  /// uid means the preference is not known yet.
  String? _visibilityKnownForUid;

  /// True between [DeviceServicePresence.goOffline] and the next goOnline, so
  /// a preference that arrives late cannot show an app in the background.
  bool _isAway = false;

  /// True when goOnline ran before the visibility choice was confirmed: the
  /// confirmed choice then publishes presence itself.
  bool _presenceHeldBack = false;

  /// Whether friends may see this device online: the user shares their status
  /// and that choice is known, not assumed.
  bool get publishesPresence {
    final uid = _auth.currentUser?.uid;
    return uid != null &&
        _visibilityKnownForUid == uid &&
        shareOnlineStatus.value;
  }

  @override
  AppSignalList<DeviceModel> get myDevices => _myDevices;
  bool get isLoading => _isLoading.value;
  @override
  String? get currentDeviceId => _currentDeviceId;
  @override
  String? get currentLocalNetworkPrefix => _currentLocalNetworkPrefix;
  String? get currentNetworkHintHash =>
      _hashLocalNetworkPrefix(_currentLocalNetworkPrefix);

  @override
  bool isLikelySameLocalNetwork(DeviceModel? device) {
    if (device == null) return false;
    final prefix = _currentLocalNetworkPrefix;
    if (prefix == null || prefix.isEmpty) return false;
    return device.isLikelySameLocalNetworkAs(prefix);
  }

  @override
  Future<DeviceModel?> fetchDeviceForUser(String uid, String deviceId) async {
    try {
      final snapshot = await _db.ref('users/$uid/devices/$deviceId').get();
      final raw = snapshot.value;
      if (raw is! Map) return null;
      return DeviceModel.fromJson(deviceId, raw);
    } catch (e) {
      Zap.log(
          'DeviceService: fetchDeviceForUser failed for users/$uid/devices/$deviceId: $e');
      return null;
    }
  }

  final List<StreamSubscription<DatabaseEvent>> _deviceSubs = [];

  @override
  Future<void> refreshNetworkContext({bool syncToDatabase = true}) {
    return DeviceServiceNetworkContext(this)
        .refreshNetworkContext(syncToDatabase: syncToDatabase);
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    // Must run before any presence write so a hidden user never flashes online.
    hydrateOnlineStatusVisibility();
    _authSub = _auth.authStateChanges().listen((user) {
      if (user != null) {
        // Prevent redundant registration if UID hasn't changed
        if (_lastRegisteredUid == user.uid && _currentDeviceId != null) {
          return;
        }

        if (_pendingRegistrationUid == user.uid) {
          return;
        }

        _pendingRegistrationUid = user.uid;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_auth.currentUser?.uid != user.uid) {
            if (_pendingRegistrationUid == user.uid) {
              _pendingRegistrationUid = null;
            }
            return;
          }

          _pendingRegistrationUid = null;
          if (_lastRegisteredUid == user.uid && _currentDeviceId != null) {
            return;
          }

          _lastRegisteredUid = user.uid;
          _listenToDevices(user.uid);
          unawaited(_registerCurrentDevice(user.uid).catchError((Object error) {
            Zap.log('DeviceService: registration failed: $error');
            if (_auth.currentUser?.uid == user.uid &&
                _lastRegisteredUid == user.uid) {
              // A later auth event must be allowed to retry registration.
              _lastRegisteredUid = null;
              if (_pendingRegistrationUid == user.uid) {
                _pendingRegistrationUid = null;
              }
            }
          }));
        });
      } else {
        _lastRegisteredUid = null;
        _pendingRegistrationUid = null;
        _currentIpAddress = null;
        _currentLocalNetworkPrefix = null;
        for (final sub in _deviceSubs) {
          sub.cancel();
        }
        _deviceSubs.clear();
        _devicesById.clear();
        _myDevices.clear();
      }
    });
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _authSub?.cancel();
    for (final sub in _deviceSubs) {
      sub.cancel();
    }
    _deviceSubs.clear();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(refreshNetworkContext());
    }
  }
}
