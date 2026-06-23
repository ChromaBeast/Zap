part of 'smart_transfer_route_planner.dart';

extension SmartTransferRoutePlannerFriendPlanning on SmartTransferRoutePlanner {
  Future<SmartTransferRouteResult> planForFriend(Friend friend) async {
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
