import 'dart:async';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:get/get.dart';
import '../models/device_model.dart';

class DeviceService extends GetxService {
  final FirebaseDatabase _db;
  final FirebaseAuth _auth;
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  DeviceService({FirebaseDatabase? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseDatabase.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final _myDevices = <DeviceModel>[].obs;
  List<DeviceModel> get myDevices => _myDevices;

  StreamSubscription? _devicesSub;

  @override
  void onInit() {
    super.onInit();
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        _registerCurrentDevice(user.uid);
        _listenToDevices(user.uid);
      } else {
        _devicesSub?.cancel();
        _myDevices.clear();
      }
    });
  }

  Future<void> _registerCurrentDevice(String uid) async {
    String deviceId = '';
    String deviceName = '';
    String os = '';

    if (Platform.isAndroid) {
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
    }

    // Sanitize deviceId for Firebase path (no dots, etc)
    deviceId = deviceId.replaceAll(RegExp(r'[.#$\[\]]'), '_');

    final deviceRef = _db.ref('users/$uid/devices/$deviceId');

    // Set online status and handle disconnection
    await deviceRef.update({
      'name': deviceName,
      'os': os,
      'lastSeen': ServerValue.timestamp,
      'isOnline': true,
    });

    // When I disconnect, set isOnline to false
    deviceRef.onDisconnect().update({
      'isOnline': false,
      'lastSeen': ServerValue.timestamp,
    });
  }

  void _listenToDevices(String uid) {
    _devicesSub?.cancel();
    _devicesSub = _db.ref('users/$uid/devices').onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) {
        _myDevices.clear();
        return;
      }

      final devices = data.entries.map((e) {
        return DeviceModel.fromJson(e.key as String, e.value as Map<dynamic, dynamic>);
      }).toList();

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
