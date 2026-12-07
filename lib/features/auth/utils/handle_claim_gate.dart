import 'package:zap/app/routes/app_routes.dart';

/// What the handle gate does with a navigation.
enum HandleGateAction {
  /// Leave the navigation alone.
  none,

  /// Send the user to claim a handle.
  claimHandle,

  /// Leave handle setup: the account already has one.
  leaveSetup;

  /// Where the router sends the navigation, or null to leave it alone.
  String? get route => switch (this) {
        none => null,
        claimHandle => AppRoutes.handleSetup,
        leaveSetup => AppRoutes.navigation,
      };
}

/// Decides the handle gate for a navigation.
///
/// [hasHandle] is null when the lookup failed. An unknown answer never
/// redirects: treating it as "no handle" would strand an existing account
/// on handle setup whenever it starts offline, and claiming there renames it.
HandleGateAction handleGateAction({
  required bool hasVerifiedSession,
  required bool? hasHandle,
  required bool onHandleSetup,
}) {
  if (!hasVerifiedSession || hasHandle == null) return HandleGateAction.none;
  if (!hasHandle && !onHandleSetup) return HandleGateAction.claimHandle;
  if (hasHandle && onHandleSetup) return HandleGateAction.leaveSetup;
  return HandleGateAction.none;
}
