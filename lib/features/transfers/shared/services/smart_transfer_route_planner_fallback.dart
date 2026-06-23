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
}
