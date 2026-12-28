import 'package:zap/l10n/app_copy.dart';
import 'package:zap/features/transfers/qr_share/services/scan_code_gate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/shared/utils/platform_detector.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/sender_label.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/core/widgets/app_page_header.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';

part 'scanner/qr_scanner_manager.dart';
part 'ui/qr_module_manager_ui.dart';
part 'ui/qr_confirm_send_parts.dart';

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

    if (PlatformDetector.isWeb) {
      return await _performScan();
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
  /// [uriString] The connection URI to process.
  /// When [onError] is given, failures are reported there instead of a toast
  /// so the caller can show a single inline message.
  ///
  QRConnectionTarget? parseConnectionTarget(
    String uriString, {
    void Function(String message)? onError,
  }) {
    void fail(String message) =>
        onError != null ? onError(message) : AppToast.error(message);

    if (!uriString.toLowerCase().startsWith('zap://connect')) {
      fail(AppCopy.text('ui26237259'));
      return null;
    }

    final uri = Uri.tryParse(uriString);
    if (uri == null) {
      fail(AppCopy.text('uia726bd10'));
      return null;
    }

    final id = uri.queryParameters['id'];
    final claimedUid = uri.queryParameters['uid'];

    if (id == null || id.isEmpty) {
      fail(AppCopy.text('uid1dcc966'));
      return null;
    }

    final known = _knownTarget(id, claimedUid);
    if (known != null) return known;

    if (claimedUid == null || claimedUid.isEmpty) {
      fail(AppCopy.text('ui1db070cf'));
      return null;
    }

    return QRConnectionTarget(
      uid: claimedUid,
      deviceId: id,
      displayName: sanitizeSenderLabel(
        uri.queryParameters['name'],
        fallback: 'Scanned Device',
      ),
      isKnown: false,
    );
  }

  /// The user's own device or friend that a code points at, under the name
  /// this app knows them by. The name in the code is whatever its maker typed,
  /// so it never stands in for a contact's.
  QRConnectionTarget? _knownTarget(String id, String? claimedUid) {
    final claimed = claimedUid ?? '';
    final myUid = Zap.isRegistered<AuthService>()
        ? Zap.find<AuthService>().currentUser?.uid
        : null;
    if (myUid != null &&
        (claimed.isEmpty || claimed == myUid) &&
        Zap.isRegistered<DeviceService>()) {
      final device = Zap.find<DeviceService>()
          .myDevices
          .where((d) => d.id == id)
          .firstOrNull;
      if (device != null) {
        return QRConnectionTarget(
          uid: myUid,
          deviceId: id,
          displayName: sanitizeSenderLabel(device.name, fallback: 'Device'),
        );
      }
    }
    if (!Zap.isRegistered<FriendsService>()) return null;
    final friendUid = claimed.isEmpty ? id : claimed;
    final friend = Zap.find<FriendsService>()
        .friends
        .where((f) => f.friendUserId == friendUid)
        .firstOrNull;
    if (friend == null) return null;
    return QRConnectionTarget(
      uid: friendUid,
      deviceId: id,
      displayName:
          sanitizeSenderLabel(friend.friendDisplayName, senderId: friendUid),
    );
  }

  /// Returns true if the connection was initiated successfully, false otherwise.
  Future<bool> processConnectionUri(String uriString) async {
    try {
      final target = parseConnectionTarget(uriString);
      if (target == null) return false;

      AppToast.info(
          AppCopy.text('uifeb00abc', [(target.displayName).toString()]));

      final deviceService = Zap.find<DeviceService>();
      final authService = Zap.find<AuthService>();
      final sessionService = Zap.find<TransferSessionService>();
      final myDeviceId = deviceService.currentDeviceId;
      if (myDeviceId == null) {
        AppToast.error(AppCopy.text('uidfbac333'));
        return false;
      }
      final myUid = authService.currentUser?.uid;
      if (myUid == null) {
        AppToast.error(AppCopy.text('ui91379574'));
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
      AppToast.error(AppCopy.text('ui70048249'),
          detail: ErrorFeedbackMapper.toastDetail(e));
      return false;
    }
  }
}

/// Target parsed from a `Zap://connect` QR code.
///
/// The uid/deviceId here are *identifiers*, not secrets. Never auto-send
/// files to a scanned target: always ask the user to confirm first
/// (see [QRModuleManagerUI.confirmQrSend]).
class QRConnectionTarget {
  final String uid;
  final String deviceId;
  final String displayName;

  /// False when neither the user's devices nor friends contain this target:
  /// [displayName] is then only what the code itself claims.
  final bool isKnown;

  const QRConnectionTarget({
    required this.uid,
    required this.deviceId,
    required this.displayName,
    this.isKnown = true,
  });

  /// Short, log-safe preview (first 6 chars). Never log the full id.
  String get shortUid => uid.length <= 6 ? uid : '${uid.substring(0, 6)}…';
  String get shortDeviceId =>
      deviceId.length <= 6 ? deviceId : '${deviceId.substring(0, 6)}…';
}
