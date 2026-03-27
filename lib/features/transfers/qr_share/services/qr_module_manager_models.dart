part of 'qr_module_manager.dart';

class QRConnectionTarget {
  final String uid;
  final String deviceId;
  final String displayName;

  const QRConnectionTarget({
    required this.uid,
    required this.deviceId,
    required this.displayName,
  });
}

class QRPersonTarget {
  final String uid;
  final String email;
  final String displayName;

  const QRPersonTarget({
    required this.uid,
    required this.email,
    required this.displayName,
  });
}
