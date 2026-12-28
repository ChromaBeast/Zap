part of 'device_service.dart';

extension DeviceServiceRegistration on DeviceService {
  Future<void> _registerCurrentDevice(String uid) async {
    // Re-hydrate now that the UID is known: onInit runs before Firebase may
    // have restored the session, and the presence write below must reflect
    // THIS account's cached preference, never another account's.
    hydrateOnlineStatusVisibility(uid: uid);
    // A previous account's sign-out left it away.
    _isAway = false;
    final identity = await _readDeviceIdentity();
    var deviceId = identity.id;
    final deviceName = identity.name;
    final os = identity.os;
    final networkContext = await _captureNetworkContext();
    final ipAddress = networkContext.ipAddress;
    final localNetworkPrefix = networkContext.localNetworkPrefix;

    // Sanitize deviceId for Firebase path (no slashes, dots, etc)
    deviceId = deviceId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    _currentDeviceId = deviceId;
    _currentLocalNetworkPrefix = localNetworkPrefix;

    final deviceRef = _db.ref('users/$uid/devices/$deviceId');
    final presenceRef = _db.ref('presence/$uid/$deviceId');

    final fcmToken = await _readFcmToken();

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
      'localNetworkPrefix': localNetworkPrefix,
      'fcmToken': fcmToken,
      // This installation is alive; drop any uninstall mark from the backend.
      'appRemovedAt': null,
    });

    // The account may have changed while the writes above were waiting.
    if (_auth.currentUser?.uid != uid) return;

    // Minimal public presence (used for friends online status). Stays false
    // when the user has turned off online-status sharing or the choice is not
    // known yet, and lastSeen is not advanced then so friends cannot track
    // activity. FriendsService applies the Firestore choice once it loads.
    final online = publishesPresence && !_isAway;
    await presenceRef.update({
      'isOnline': online,
      if (online) 'lastSeen': ServerValue.timestamp,
    });

    // Initialize WebRTC signaling
    try {
      WebRTCManager.to.init(deviceId);
    } catch (e) {
      Zap.log('Error initializing WebRTCManager: $e');
    }

    unawaited(refreshNetworkContext(syncToDatabase: true));

    // When I disconnect, set isOnline to false
    deviceRef.onDisconnect().update({
      'isOnline': false,
      'lastSeen': ServerValue.timestamp,
    });
    // No lastSeen here: the server runs this later, when the user may have
    // gone hidden. Friends read lastSeen only for a device that is online.
    presenceRef.onDisconnect().update({'isOnline': false});
  }

  /// This installation's device id (unsanitised), display name and OS tag.
  Future<({String id, String name, String os})> _readDeviceIdentity() async {
    String deviceId = '';
    String deviceName = '';
    String os = '';

    if (kIsWeb) {
      final webInfo = await _deviceInfo.webBrowserInfo;
      // Fix #18: use a persisted UUID instead of userAgent to avoid
      // collision after sanitisation between similar browsers.
      final prefs = await SharedPreferences.getInstance();
      const prefKey = 'zap_web_device_id';
      // Non-secret random identifier (not an auth token). It only names
      // this browser in the device list, so plaintext prefs are fine.
      String? storedId = prefs.getString(prefKey);
      if (storedId == null) {
        storedId = const Uuid().v4();
        await prefs.setString(prefKey, storedId);
      }
      deviceId = storedId;
      deviceName = webInfo.browserName.name;
      os = 'web';
    } else if (PlatformDetector.isAndroid) {
      final androidInfo = await _deviceInfo.androidInfo;
      deviceId = await DeviceInstallationIdentity.android.getOrCreate();
      deviceName = androidInfo.model;
      os = 'android';
    } else if (PlatformDetector.isIOS) {
      final iosInfo = await _deviceInfo.iosInfo;
      deviceId = iosInfo.identifierForVendor ?? 'ios-unknown';
      deviceName = iosInfo.name;
      os = 'ios';
    } else if (PlatformDetector.isWindows) {
      final windowsInfo = await _deviceInfo.windowsInfo;
      deviceId = windowsInfo.deviceId;
      deviceName = windowsInfo.computerName;
      os = 'windows';
    } else if (PlatformDetector.isMacOS) {
      final macInfo = await _deviceInfo.macOsInfo;
      deviceId = macInfo.systemGUID ?? 'macos-unknown';
      deviceName = macInfo.computerName;
      os = 'macos';
    } else if (PlatformDetector.isLinux) {
      deviceId = 'linux-unknown';
      deviceName = 'Linux Device';
      os = 'linux';
    }
    return (id: deviceId, name: deviceName, os: os);
  }

  Future<String?> _readFcmToken() async {
    try {
      if (CapabilityDetector.hasFirebaseMessagingSupport() &&
          Zap.isRegistered<NotificationService>()) {
        return await NotificationService.to.getToken();
      }
    } catch (e) {
      Zap.log('Error getting FCM token: $e');
    }
    return null;
  }
}
