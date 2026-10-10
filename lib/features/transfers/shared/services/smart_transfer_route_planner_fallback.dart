part of 'smart_transfer_route_planner.dart';

extension SmartTransferRoutePlannerFallbacks on SmartTransferRoutePlanner {
  List<String> _deviceFallbackChain() {
    if (_nearbyNativeTransportService.isAvailable) {
      return const <String>[
        SmartTransferRouteKind.nearby,
        SmartTransferRouteKind.remote,
      ];
    }
    return const <String>[SmartTransferRouteKind.remote];
  }

  Future<SmartTransferRouteResult?> _resolveNearbyDeviceRoute({
    required String? myUid,
    required DeviceModel device,
    required bool sameAccount,
    required bool sameLocalNetwork,
    required SmartTransferAutoAcceptPolicy autoAcceptPolicy,
    required List<String> notes,
  }) async {
    if (myUid == null) return null;

    if (_nearbyNativeTransportService.isAvailable) {
      final nativePeer = await _nearbyNativeTransportService.waitForDevicePeer(
        uid: myUid,
        deviceId: device.id,
        timeout: const Duration(milliseconds: 300),
      );
      if (nativePeer != null) {
        return SmartTransferRouteResult(
          selectedRoute: SmartTransferRouteKind.nearby,
          connectionSubtype: SmartTransferConnectionSubtype.nearbyNative,
          fallbackChain: const <String>[SmartTransferRouteKind.remote],
          autoAcceptPolicy: autoAcceptPolicy,
          sameAccount: sameAccount,
          sameLocalNetwork: sameLocalNetwork,
          matchedNearbyPeer: true,
          matchedDeviceId: device.id,
          matchedUserId: myUid,
          notes: <String>[
            ...notes,
            'nearby_native_peer_matched',
          ],
        );
      }
    }

    final compatPeer = await _localNearbyService.waitForDevicePeer(
      uid: myUid,
      deviceId: device.id,
      timeout: const Duration(milliseconds: 300),
    );

    if (compatPeer != null) {
      return SmartTransferRouteResult(
        selectedRoute: SmartTransferRouteKind.nearby,
        connectionSubtype: SmartTransferConnectionSubtype.nearbyCompat,
        fallbackChain: const <String>[SmartTransferRouteKind.remote],
        autoAcceptPolicy: autoAcceptPolicy,
        sameAccount: sameAccount,
        sameLocalNetwork: sameLocalNetwork,
        matchedNearbyPeer: true,
        matchedDeviceId: device.id,
        matchedUserId: myUid,
        notes: <String>[
          ...notes,
          'nearby_compat_peer_matched',
        ],
      );
    }

    return null;
  }
}
