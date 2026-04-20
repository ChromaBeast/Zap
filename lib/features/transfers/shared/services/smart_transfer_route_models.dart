class SmartTransferRouteKind {
  static const String lan = 'lan';
  static const String nearby = 'nearby';
  static const String remote = 'remote';
  static const String unknown = 'unknown';
}

class SmartTransferConnectionSubtype {
  static const String lanSocket = 'lan_socket';
  static const String nearbyNative = 'nearby_native';
  static const String nearbyCompat = 'nearby_compat';
  static const String webrtcDirect = 'webrtc_direct';
  static const String webrtcRelay = 'webrtc_relay';
  static const String unknown = 'unknown';
}

enum SmartTransferAutoAcceptPolicy {
  automatic,
  manual,
}

class SmartTransferRouteResult {
  const SmartTransferRouteResult({
    required this.selectedRoute,
    required this.connectionSubtype,
    required this.fallbackChain,
    required this.autoAcceptPolicy,
    required this.sameAccount,
    required this.sameLocalNetwork,
    this.matchedNearbyPeer = false,
    this.matchedDeviceId,
    this.matchedUserId,
    this.notes = const <String>[],
  });

  final String selectedRoute;
  final String connectionSubtype;
  final List<String> fallbackChain;
  final SmartTransferAutoAcceptPolicy autoAcceptPolicy;
  final bool sameAccount;
  final bool sameLocalNetwork;
  final bool matchedNearbyPeer;
  final String? matchedDeviceId;
  final String? matchedUserId;
  final List<String> notes;

  bool get shouldAutoAccept =>
      autoAcceptPolicy == SmartTransferAutoAcceptPolicy.automatic;

  Map<String, dynamic> toJson() {
    return {
      'selectedRoute': selectedRoute,
      'connectionSubtype': connectionSubtype,
      'fallbackChain': fallbackChain,
      'autoAcceptPolicy': autoAcceptPolicy.name,
      'sameAccount': sameAccount,
      'sameLocalNetwork': sameLocalNetwork,
      'matchedNearbyPeer': matchedNearbyPeer,
      if (matchedDeviceId != null) 'matchedDeviceId': matchedDeviceId,
      if (matchedUserId != null) 'matchedUserId': matchedUserId,
      'notes': notes,
    };
  }
}
