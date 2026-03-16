import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:unishare_app/core/models/device_model.dart';
import 'package:unishare_app/core/services/notification_service.dart';
import 'package:unishare_app/core/services/webrtc_manager.dart';

class DeviceService extends GetxService {
  final FirebaseDatabase _db;
  final FirebaseAuth _auth;
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  String? _currentDeviceId;
  String? _lastRegisteredUid;

  DeviceService({FirebaseDatabase? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseDatabase.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final _myDevices = <DeviceModel>[].obs;
  final _isLoading = false.obs;

  RxList<DeviceModel> get myDevices => _myDevices;
  bool get isLoading => _isLoading.value;
  String? get currentDeviceId => _currentDeviceId;

  StreamSubscription? _devicesSub;

  @override
  void onInit() {
    super.onInit();
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        // Prevent redundant registration if UID hasn't changed
        if (_lastRegisteredUid == user.uid && _currentDeviceId != null) {
          return;
        }

        _lastRegisteredUid = user.uid;
        _registerCurrentDevice(user.uid);
        _listenToDevices(user.uid);
      } else {
        _lastRegisteredUid = null;
        _devicesSub?.cancel();
        _myDevices.clear();
      }
    });
  }

  Future<void> _registerCurrentDevice(String uid) async {
    String deviceId = '';
    String deviceName = '';
    String os = '';

    if (kIsWeb) {
      final webInfo = await _deviceInfo.webBrowserInfo;
      // Fix #18: use a persisted UUID instead of userAgent to avoid
      // collision after sanitisation between similar browsers.
      final prefs = await SharedPreferences.getInstance();
      const prefKey = 'unishare_web_device_id';
      String? storedId = prefs.getString(prefKey);
      if (storedId == null) {
        storedId = const Uuid().v4();
        await prefs.setString(prefKey, storedId);
      }
      deviceId = storedId;
      deviceName = webInfo.browserName.name;
      os = 'web';
    } else if (Platform.isAndroid) {
      final androidInfo = await _deviceInfo.androidInfo;
      deviceId = androidInfo.id;
      deviceName = androidInfo.model;
      os = 'android';
    } else if (Platform.isIOS) {
      final iosInfo = await _deviceInfo.iosInfo;
      deviceId = iosInfo.identifierForVendor ?? 'ios-unknown';
      deviceName = iosInfo.name;
      os = 'ios';
    } else if (Platform.isWindows) {
      final windowsInfo = await _deviceInfo.windowsInfo;
      deviceId = windowsInfo.deviceId;
      deviceName = windowsInfo.computerName;
      os = 'windows';
    } else if (Platform.isMacOS) {
      final macInfo = await _deviceInfo.macOsInfo;
      deviceId = macInfo.systemGUID ?? 'macos-unknown';
      deviceName = macInfo.computerName;
      os = 'macos';
    } else if (Platform.isLinux) {
      deviceId = 'linux-unknown';
      deviceName = 'Linux Device';
      os = 'linux';
    }

    String? ipAddress;
    try {
      if (!kIsWeb) {
        final info = NetworkInfo();
        ipAddress = await info.getWifiIP();
      }
    } catch (e) {
      Get.log('Error getting IP: $e');
    }

    // Sanitize deviceId for Firebase path (no slashes, dots, etc)
    deviceId = deviceId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    _currentDeviceId = deviceId;

    final deviceRef = _db.ref('users/$uid/devices/$deviceId');
    final presenceRef = _db.ref('presence/$uid/$deviceId');

    // Get FCM Token
    String? fcmToken;
    try {
      fcmToken = await NotificationService.to.getToken();
    } catch (e) {
      Get.log('Error getting FCM token: $e');
    }

    // Write public presence fields (readable by any authenticated user).
    await deviceRef.update({
      'name': deviceName,
      'os': os,
      'lastSeen': ServerValue.timestamp,
      'isOnline': true,
    });

    // Write private fields (owner-only) into the 'private' sub-node.
    // This matches the RTDB rule that locks devices/$deviceId/private to the owner.
    await deviceRef.child('private').update({
      'ipAddress': ipAddress,
      'fcmToken': fcmToken,
    });

    // Minimal public presence (used for friends online status).
    await presenceRef.update({
      'isOnline': true,
      'lastSeen': ServerValue.timestamp,
    });

    // Initialize WebRTC signaling
    try {
      WebRTCManager.to.init(deviceId);
    } catch (e) {
      Get.log('Error initializing WebRTCManager: $e');
    }

    // When I disconnect, set isOnline to false
    deviceRef.onDisconnect().update({
      'isOnline': false,
      'lastSeen': ServerValue.timestamp,
    });
    presenceRef.onDisconnect().update({
      'isOnline': false,
      'lastSeen': ServerValue.timestamp,
    });
  }

  /// Explicitly mark device offline in RTDB.
  /// Called by AuthService.signOut() before the SDK disconnects cleanly,
  /// because onDisconnect only fires on connection loss, not clean close.
  Future<void> goOffline() async {
    final user = _auth.currentUser;
    if (user == null || _currentDeviceId == null) return;
    await _db.ref('users/${user.uid}/devices/$_currentDeviceId').update({
      'isOnline': false,
      'lastSeen': ServerValue.timestamp,
    });
    await _db.ref('presence/${user.uid}/$_currentDeviceId').update({
      'isOnline': false,
      'lastSeen': ServerValue.timestamp,
    });
  }

  Future<void> removeCurrentDevice() async {
    final user = _auth.currentUser;
    if (user == null || _currentDeviceId == null) return;
    final deviceId = _currentDeviceId!;
    try {
      await _db.ref('users/${user.uid}/devices/$deviceId').remove();
    } catch (e) {
      Get.log('Error removing device entry: $e');
    }
    try {
      await _db.ref('presence/${user.uid}/$deviceId').remove();
    } catch (e) {
      Get.log('Error removing presence entry: $e');
    }
  }

  Future<void> updateFcmToken(String token) async {
    final user = _auth.currentUser;
    if (user == null || _currentDeviceId == null) return;

    await _db
        .ref('users/${user.uid}/devices/$_currentDeviceId/private')
        .update({'fcmToken': token});
    Get.log('FCM token updated in database');
  }

  /// Clears the FCM token from the current device's database entry.
  /// Call this when user logs out to stop receiving notifications.
  Future<void> clearFcmToken() async {
    final user = _auth.currentUser;
    if (user == null || _currentDeviceId == null) return;

    await _db
        .ref('users/${user.uid}/devices/$_currentDeviceId/private')
        .update({'fcmToken': null});
    Get.log('FCM token cleared from database');
  }

  Future<void> updateSharingStatus(int port, String fileName) async {
    final user = _auth.currentUser;
    if (user == null || _currentDeviceId == null) return;

    await _db
        .ref('users/${user.uid}/devices/$_currentDeviceId/private')
        .update({'sharingPort': port, 'sharedFileName': fileName});
  }

  Future<void> clearSharingStatus() async {
    final user = _auth.currentUser;
    if (user == null || _currentDeviceId == null) return;

    await _db
        .ref('users/${user.uid}/devices/$_currentDeviceId/private')
        .update({'sharingPort': null, 'sharedFileName': null});
  }

  void _listenToDevices(String uid) {
    _devicesSub?.cancel();
    _isLoading.value = true;
    final devicesRef = _db.ref('users/$uid/devices');
    devicesRef.keepSynced(true);

    _devicesSub = devicesRef.onValue.listen((event) {
      _isLoading.value = false;
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) {
        _myDevices.clear();
        return;
      }

      final devices = data.entries
          .map((e) {
            return DeviceModel.fromJson(
                e.key as String, e.value as Map<dynamic, dynamic>);
          })
          .where((element) => element.id != _currentDeviceId)
          .toList();

      // Sort by last seen
      devices.sort((a, b) => b.lastSeen.compareTo(a.lastSeen));
      _myDevices.assignAll(devices);
    });
  }

  @override
  void onClose() {
    _devicesSub?.cancel();
    super.onClose();
  }
}
