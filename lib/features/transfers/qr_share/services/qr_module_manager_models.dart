part of 'qr_module_manager.dart';

/// Target parsed from a `Zap://connect` QR code.
///
/// The uid/deviceId here are *identifiers*, not secrets. Never auto-send
/// files to a scanned target: always ask the user to confirm first
/// (see [QRModuleManagerUI.confirmQrSend]).
class QRConnectionTarget {
  final String uid;
  final String deviceId;
  final String displayName;

  const QRConnectionTarget({
    required this.uid,
    required this.deviceId,
    required this.displayName,
  });

  /// Short, log-safe preview (first 6 chars). Never log the full id.
  String get shortUid => uid.length <= 6 ? uid : '${uid.substring(0, 6)}…';
  String get shortDeviceId =>
      deviceId.length <= 6 ? deviceId : '${deviceId.substring(0, 6)}…';
}
