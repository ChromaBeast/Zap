import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

/// Remote Config key holding a comma-separated list of transport ids
/// (`lan_socket`, `nearby_native`, `nearby_compat`, `webrtc_direct`) that
/// automatic routing must skip. Empty by default.
const String disabledTransferRoutesKey = 'disabled_transfer_routes';

/// Parses the Remote Config value into a set of transport ids.
Set<String> parseDisabledTransferRoutes(String? raw) {
  if (raw == null) return const <String>{};
  return raw
      .split(',')
      .map((id) => id.trim().toLowerCase())
      .where((id) => id.isNotEmpty)
      .toSet();
}

/// Reads the currently activated kill-switch list. Never throws: any failure
/// (Firebase not ready, unsupported platform) yields an empty set so routing
/// keeps working.
Set<String> activeDisabledTransferRoutes({FirebaseRemoteConfig? remoteConfig}) {
  try {
    if (remoteConfig == null && Firebase.apps.isEmpty) {
      return const <String>{};
    }
    final config = remoteConfig ?? FirebaseRemoteConfig.instance;
    return parseDisabledTransferRoutes(
      config.getString(disabledTransferRoutesKey),
    );
  } catch (_) {
    return const <String>{};
  }
}

/// Removes disabled routes. Fails open: if that would leave no route at all
/// the original list is returned, so a bad config can never block sending.
List<T> withoutDisabledRoutes<T>(
  List<T> routes,
  Set<String> disabled,
  String Function(T route) idOf,
) {
  if (disabled.isEmpty) return routes;
  final remaining =
      routes.where((route) => !disabled.contains(idOf(route))).toList();
  return remaining.isEmpty ? routes : remaining;
}
