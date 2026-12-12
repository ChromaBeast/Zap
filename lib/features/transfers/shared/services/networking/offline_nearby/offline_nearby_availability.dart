part of 'offline_nearby_service.dart';

enum LocalNearbyAvailabilityKind {
  ready,
  missingPermission,
  missingNetwork,
  startupError,
}

class LocalNearbyAvailability {
  const LocalNearbyAvailability._(this.kind, this.message);

  final LocalNearbyAvailabilityKind kind;
  final String message;

  factory LocalNearbyAvailability.ready({
    String message = 'Nearby is ready.',
  }) {
    return LocalNearbyAvailability._(
      LocalNearbyAvailabilityKind.ready,
      message,
    );
  }

  factory LocalNearbyAvailability.missingPermission({
    required String message,
  }) {
    return LocalNearbyAvailability._(
      LocalNearbyAvailabilityKind.missingPermission,
      message,
    );
  }

  factory LocalNearbyAvailability.missingNetwork({
    required String message,
  }) {
    return LocalNearbyAvailability._(
      LocalNearbyAvailabilityKind.missingNetwork,
      message,
    );
  }

  factory LocalNearbyAvailability.startupError({
    required String message,
  }) {
    return LocalNearbyAvailability._(
      LocalNearbyAvailabilityKind.startupError,
      message,
    );
  }

  bool get isReady => kind == LocalNearbyAvailabilityKind.ready;

  @override
  String toString() =>
      'LocalNearbyAvailability(kind: $kind, message: $message)';
}

String nearbyAvailabilityTitle(
  LocalNearbyAvailability availability, {
  required bool isDiscoverable,
}) {
  return switch (availability.kind) {
    LocalNearbyAvailabilityKind.ready =>
      isDiscoverable ? 'Visible nearby' : 'Nearby is ready',
    LocalNearbyAvailabilityKind.missingPermission => 'Nearby needs permission',
    LocalNearbyAvailabilityKind.missingNetwork => 'Connect to the same network',
    LocalNearbyAvailabilityKind.startupError => 'Nearby could not start',
  };
}

String nearbyAvailabilitySubtitle(
  LocalNearbyAvailability availability, {
  required bool isDiscoverable,
  String? countdown,
}) {
  if (isDiscoverable) {
    return 'Visible nearby for ${countdown ?? '15:00'}';
  }
  return availability.message;
}

String nearbyAvailabilityActionLabel(
  LocalNearbyAvailability availability, {
  required bool isDiscoverable,
}) {
  if (isDiscoverable) {
    return 'Stop nearby';
  }

  return switch (availability.kind) {
    LocalNearbyAvailabilityKind.ready => 'Enable nearby',
    LocalNearbyAvailabilityKind.missingPermission => 'Grant permission',
    LocalNearbyAvailabilityKind.missingNetwork => 'Retry',
    LocalNearbyAvailabilityKind.startupError => 'Try again',
  };
}

class LocalNearbyPeer {
  final String uid;
  final String displayName;
  final String deviceId;
  final String publicKey;
  final DateTime expiresAt;
  final String address;
  final int port;
  final String visibility;

  const LocalNearbyPeer({
    required this.uid,
    required this.displayName,
    required this.deviceId,
    required this.publicKey,
    required this.expiresAt,
    required this.address,
    required this.port,
    required this.visibility,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  String get key => '$uid::$deviceId::$address::$port';
  bool get isNearbyVisible => visibility == 'nearby';

  /// Friend presence is only parsed when the sender is an accepted friend,
  /// so these peers can be listed and reached over friend LAN sessions.
  bool get isFriendVisible => visibility == 'friend';
}

typedef OfflineNearbyPeer = LocalNearbyPeer;
