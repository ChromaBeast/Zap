import 'package:flutter/foundation.dart';
import 'package:nearby_connections/nearby_connections.dart';

/// What ships: every released build advertises and discovers with this.
const Strategy kDefaultNearbyStrategy = Strategy.P2P_CLUSTER;

/// Debug/profile-only override for measuring Nearby strategies on real phones:
/// `flutter run --dart-define=ZAP_NEARBY_STRATEGY=point_to_point`.
/// Accepted values: `cluster`, `star`, `point_to_point` (an optional `p2p_`
/// prefix is ignored). Both phones must be built with the same value.
const String kNearbyStrategyDefine = String.fromEnvironment(
  'ZAP_NEARBY_STRATEGY',
);

/// Resolves the strategy for [name]. Release builds ignore [name] entirely, so
/// they always behave as [kDefaultNearbyStrategy]. Unknown names fall back to it.
Strategy resolveNearbyStrategy({
  String name = kNearbyStrategyDefine,
  bool allowOverride = !kReleaseMode,
}) {
  if (!allowOverride) return kDefaultNearbyStrategy;
  final key = name.trim().toLowerCase().replaceFirst('p2p_', '');
  switch (key) {
    case 'point_to_point':
    case 'pointtopoint':
      return Strategy.P2P_POINT_TO_POINT;
    case 'star':
      return Strategy.P2P_STAR;
    case 'cluster':
      return Strategy.P2P_CLUSTER;
    default:
      return kDefaultNearbyStrategy;
  }
}
