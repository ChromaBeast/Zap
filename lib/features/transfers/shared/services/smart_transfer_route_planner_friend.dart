part of 'smart_transfer_route_planner.dart';

extension SmartTransferRoutePlannerFriendPlanning on SmartTransferRoutePlanner {
  Future<SmartTransferRouteResult> planForFriend(Friend friend) async {
    if (_lanDiscoveryService != null) {
      final friendEndpoints = _lanDiscoveryService!.resolvedEndpoints.values
          .where((endpoint) => endpoint.ownerUid == friend.friendUserId)
          .toList();
      if (friendEndpoints.isNotEmpty) {
        friendEndpoints.sort((a, b) => b.discoveredAt.compareTo(a.discoveredAt));
        final endpoint = friendEndpoints.first;
        final reachable = await _lanDiscoveryService!.pingEndpoint(
          endpoint,
          timeout: const Duration(milliseconds: 1500),
        );
        if (reachable) {
          return SmartTransferRouteResult(
            selectedRoute: SmartTransferRouteKind.lan,
            connectionSubtype: SmartTransferConnectionSubtype.lanSocket,
            fallbackChain: const <String>[
              SmartTransferRouteKind.nearby,
              SmartTransferRouteKind.remote
            ],
            autoAcceptPolicy: SmartTransferAutoAcceptPolicy.manual,
            sameAccount: false,
            sameLocalNetwork: true,
            notes: const <String>['lan_endpoint_matched_for_friend'],
          );
        }
      }
    }

    if (_nearbyNativeTransportService.isAvailable) {
      final nativePeer = await _nearbyNativeTransportService.waitForUserPeer(
        friend.friendUserId,
      );
      if (nativePeer != null) {
        return SmartTransferRouteResult(
          selectedRoute: SmartTransferRouteKind.nearby,
          connectionSubtype: SmartTransferConnectionSubtype.nearbyNative,
          fallbackChain: const <String>[SmartTransferRouteKind.remote],
          autoAcceptPolicy: SmartTransferAutoAcceptPolicy.manual,
          sameAccount: false,
          sameLocalNetwork: false,
          matchedNearbyPeer: true,
          matchedUserId: friend.friendUserId,
          notes: const <String>['nearby_native_peer_matched'],
        );
      }
    }

    final nearbyPeer =
        await _localNearbyService.waitForUserPeer(friend.friendUserId);
    if (nearbyPeer != null) {
      return SmartTransferRouteResult(
        selectedRoute: SmartTransferRouteKind.nearby,
        connectionSubtype: SmartTransferConnectionSubtype.nearbyCompat,
        fallbackChain: <String>[SmartTransferRouteKind.remote],
        autoAcceptPolicy: SmartTransferAutoAcceptPolicy.manual,
        sameAccount: false,
        sameLocalNetwork: false,
        matchedNearbyPeer: true,
        matchedUserId: friend.friendUserId,
        notes: const <String>['nearby_compat_peer_matched'],
      );
    }

    return SmartTransferRouteResult(
      selectedRoute: SmartTransferRouteKind.remote,
      connectionSubtype: SmartTransferConnectionSubtype.webrtcDirect,
      fallbackChain: <String>[],
      autoAcceptPolicy: SmartTransferAutoAcceptPolicy.manual,
      sameAccount: false,
      sameLocalNetwork: false,
      matchedUserId: friend.friendUserId,
      notes: const <String>['remote_fallback'],
    );
  }
}
