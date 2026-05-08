import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';

part 'device_service_registration.dart';
part 'device_service_network_context.dart';
part 'device_service_presence.dart';
part 'device_service_utils.dart';

class DeviceService extends AppResource
    with WidgetsBindingObserver
    implements SmartTransferDeviceGateway {
  final FirebaseDatabase _db;
  final FirebaseAuth _auth;
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  String? _currentDeviceId;
  String? _lastRegisteredUid;
  String? _pendingRegistrationUid;
  String? _currentIpAddress;
  String? _currentLocalNetworkPrefix;
  StreamSubscription<User?>? _authSub;

  DeviceService({FirebaseDatabase? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseDatabase.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final _myDevices = <DeviceModel>[].signal;
  final _isLoading = false.signal;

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
      AppResources.log(
          'DeviceService: fetchDeviceForUser failed for users/$uid/devices/$deviceId: $e');
      return null;
    }
  }

  StreamSubscription? _devicesSub;

  @override
  Future<void> refreshNetworkContext({bool syncToDatabase = true}) {
    return DeviceServiceNetworkContext(this)
        .refreshNetworkContext(syncToDatabase: syncToDatabase);
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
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
          unawaited(_registerCurrentDevice(user.uid));
        });
      } else {
        _lastRegisteredUid = null;
        _pendingRegistrationUid = null;
        _currentIpAddress = null;
        _currentLocalNetworkPrefix = null;
        _devicesSub?.cancel();
        _myDevices.clear();
      }
    });
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _authSub?.cancel();
    _devicesSub?.cancel();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(refreshNetworkContext());
    }
  }
}
