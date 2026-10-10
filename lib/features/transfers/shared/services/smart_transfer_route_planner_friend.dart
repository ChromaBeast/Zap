part of 'smart_transfer_route_planner.dart';

extension SmartTransferRoutePlannerFriendPlanning on SmartTransferRoutePlanner {
  Future<SmartTransferRouteResult> planForFriend(Friend friend) async {
    final nativeFuture = _nearbyNativeTransportService.isAvailable
        ? _nearbyNativeTransportService.waitForUserPeer(
            friend.friendUserId,
            timeout: const Duration(milliseconds: 600),
          )
        : Future<LocalNearbyPeer?>.value(null);

    final compatFuture = _localNearbyService.waitForUserPeer(
      friend.friendUserId,
      timeout: const Duration(milliseconds: 600),
    );

    final results = await Future.wait([nativeFuture, compatFuture]);
    final nativePeer = results[0];
    final compatPeer = results[1];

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

    if (compatPeer != null) {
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
