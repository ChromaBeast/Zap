import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:unishare_app/shared/utils/capability_detector.dart';
import 'package:unishare_app/shared/services/system/permission/service/permission_service.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:unishare_app/shared/services/device/device_service.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/shared/widgets/surfaces/custom_app_bar.dart';
import 'package:unishare_app/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:unishare_app/shared/widgets/feedback/app_toast.dart';

part 'scanner/qr_module_manager_scanner.dart';
part 'qr_module_manager_models.dart';
part 'ui/qr_module_manager_ui.dart';

/// QR Module Manager for handling QR code scanning and generation
/// with platform-appropriate behavior.
///
/// Provides:
/// - Full QR scanning and generation on mobile platforms (Android, iOS)
/// - QR generation only on desktop platforms (Windows, macOS, Linux)
/// - Alternative connection methods when scanning is unavailable
class QRModuleManager extends GetxService {
  static QRModuleManager get to => Get.find<QRModuleManager>();

  final PermissionService _permissionService = Get.find<PermissionService>();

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
  /// Expected format: unishare://connect?id=DEVICE_ID&name=DeviceName&uid=USER_ID
  ///
  /// [uriString] The connection URI to process
  ///
  QRConnectionTarget? parseConnectionTarget(String uriString) {
    if (!uriString.startsWith('unishare://connect')) {
      AppToast.error(
          'The connection code must start with "unishare://connect"');
      return null;
    }

    final uri = Uri.parse(uriString);
    final id = uri.queryParameters['id'];
    final name = uri.queryParameters['name'];
    final uid = uri.queryParameters['uid'];

    if (id == null || id.isEmpty) {
      AppToast.error('The connection code is missing required information');
      return null;
    }
    if (uid == null || uid.isEmpty) {
      AppToast.error('The connection code is missing user information');
      return null;
    }

    return QRConnectionTarget(
      uid: uid,
      deviceId: id,
      displayName: name ?? 'Scanned Device',
    );
  }

  String buildPersonTargetUri({
    required String uid,
    required String email,
    required String displayName,
  }) {
    return 'unishare://person?uid=$uid&email=${Uri.encodeComponent(email)}'
        '&name=${Uri.encodeComponent(displayName)}';
  }

  QRPersonTarget? parsePersonTarget(String uriString) {
    if (!uriString.startsWith('unishare://person')) {
      return null;
    }

    final uri = Uri.parse(uriString);
    final uid = uri.queryParameters['uid']?.trim();
    final email = uri.queryParameters['email']?.trim();
    final displayName = uri.queryParameters['name']?.trim();

    if (uid == null || uid.isEmpty || email == null || email.isEmpty) {
      AppToast.error('The contact code is missing required information');
      return null;
    }

    return QRPersonTarget(
      uid: uid,
      email: email,
      displayName: displayName?.isNotEmpty == true
          ? displayName!
          : email.split('@').first,
    );
  }

  /// Returns true if the connection was initiated successfully, false otherwise.
  Future<bool> processConnectionUri(String uriString) async {
    try {
      if (!uriString.startsWith('unishare://connect')) {
        AppToast.error(
            'The connection code must start with "unishare://connect"');
        return false;
      }

      final uri = Uri.parse(uriString);
      final id = uri.queryParameters['id'];
      final name = uri.queryParameters['name'];
      final uid = uri.queryParameters['uid'];

      if (id == null || id.isEmpty) {
        AppToast.error('The connection code is missing required information');
        return false;
      }
      if (uid == null || uid.isEmpty) {
        AppToast.error('The connection code is missing user information');
        return false;
      }

      AppToast.info('Connecting to ${name ?? "Unknown Device"}â€¦');

      final deviceService = Get.find<DeviceService>();
      final authService = Get.find<AuthService>();
      final sessionService = Get.find<TransferSessionService>();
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
        recipientUid: uid,
        recipientDeviceId: id,
        senderDeviceId: myDeviceId,
      );

      // Initiate WebRTC connection
      WebRTCManager.to
          .startConnection(id, targetUserId: uid, transferSessionId: sessionId);

      return true;
    } catch (e) {
      AppToast.error('Failed to process connection code', detail: e.toString());
      return false;
    }
  }
}
