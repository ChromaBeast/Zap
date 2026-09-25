import 'package:flutter/material.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/core/widgets/app_page_header.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/core/widgets/app_toast.dart';

part 'scanner/qr_scanner_manager.dart';
part 'qr_module_manager_models.dart';
part 'ui/qr_module_manager_ui.dart';

/// QR Module Manager for handling QR code scanning and generation
/// with platform-appropriate behavior.
///
/// Provides:
/// - Full QR scanning and generation on mobile platforms (Android, iOS)
/// - QR generation only on desktop platforms (Windows, macOS, Linux)
/// - Alternative connection methods when scanning is unavailable
class QRModuleManager extends AppResource {
  static QRModuleManager get to => Zap.find<QRModuleManager>();

  final PermissionService _permissionService = Zap.find<PermissionService>();

  /// Returns true if the platform supports QR code scanning
  bool get canScan => CapabilityDetector.hasCameraSupport();

  /// Returns true if the platform supports QR code generation
  bool get canGenerate => CapabilityDetector.hasQRGenerationSupport();

  /// Scans a QR code using the device camera.
  ///
  /// On platforms without camera support, shows an alternative
  /// connection method dialog instead.
  ///
  /// Returns the scanned QR code data, or null if scanning was cancelled
  /// or failed.
  Future<String?> scanQRCode() async {
    if (!canScan) {
      return await _showAlternativeConnectionMethod();
    }

    final currentStatus = await Permission.camera.status;
    if (currentStatus.isGranted) {
      return await _performScan();
    }

    if (currentStatus.isPermanentlyDenied || currentStatus.isRestricted) {
      return await _recoverCameraAccess(currentStatus);
    }

    final requestedStatus = await Permission.camera.request();
    if (requestedStatus.isGranted) {
      return await _performScan();
    }

    return await _recoverCameraAccess(requestedStatus);
  }

  /// Processes a connection URI from a scanned QR code or manual entry.
  ///
  /// Expected format: Zap://connect?id=DEVICE_ID&name=DeviceName&uid=USER_ID
  ///
  /// [uriString] The connection URI to process
  ///
  QRConnectionTarget? parseConnectionTarget(String uriString) {
    if (!uriString.toLowerCase().startsWith('zap://connect')) {
      AppToast.error('The connection code must start with "Zap://connect"');
      return null;
    }

    final uri = Uri.tryParse(uriString);
    if (uri == null) {
      AppToast.error('Invalid connection code format');
      return null;
    }

    final id = uri.queryParameters['id'];
    var name = uri.queryParameters['name'];
    var uid = uri.queryParameters['uid'];

    if (id == null || id.isEmpty) {
      AppToast.error('The connection code is missing required information');
      return null;
    }

    if (uid == null || uid.isEmpty) {
      if (Zap.isRegistered<DeviceService>()) {
        final device = Zap.find<DeviceService>()
            .myDevices
            .where((d) => d.id == id)
            .firstOrNull;
        if (device != null) {
          uid = Zap.isRegistered<AuthService>()
              ? Zap.find<AuthService>().currentUser?.uid
              : null;
          name ??= device.name;
        }
      }
      if ((uid == null || uid.isEmpty) && Zap.isRegistered<FriendsService>()) {
        final friend = Zap.find<FriendsService>()
            .friends
            .where((f) => f.friendUserId == id)
            .firstOrNull;
        if (friend != null) {
          uid = friend.friendUserId;
          name ??= friend.friendDisplayName;
        }
      }
    }

    if (uid == null || uid.isEmpty) {
      AppToast.error('The connection code is missing user information. Please paste the full link.');
      return null;
    }

    return QRConnectionTarget(
      uid: uid,
      deviceId: id,
      displayName: name ?? 'Scanned Device',
    );
  }

  /// Returns true if the connection was initiated successfully, false otherwise.
  Future<bool> processConnectionUri(String uriString) async {
    try {
      final target = parseConnectionTarget(uriString);
      if (target == null) return false;

      AppToast.info('Connecting to ${target.displayName}…');

      final deviceService = Zap.find<DeviceService>();
      final authService = Zap.find<AuthService>();
      final sessionService = Zap.find<TransferSessionService>();
      final myDeviceId = deviceService.currentDeviceId;
      if (myDeviceId == null) {
        AppToast.error('Device not registered yet. Try again in a moment.');
        return false;
      }
      final myUid = authService.currentUser?.uid;
      if (myUid == null) {
        AppToast.error('You must be signed in to connect');
        return false;
      }

      final sessionId = await sessionService.createSession(
        recipientUid: target.uid,
        recipientDeviceId: target.deviceId,
        senderDeviceId: myDeviceId,
      );

      // Initiate WebRTC connection
      WebRTCManager.to.startConnection(
        target.deviceId,
        targetUserId: target.uid,
        transferSessionId: sessionId,
      );

      return true;
    } catch (e) {
      AppToast.error('Failed to process connection code', detail: e.toString());
      return false;
    }
  }
}
