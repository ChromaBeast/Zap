import 'desktop_error_log_stub.dart'
    if (dart.library.io) 'desktop_error_log_io.dart' as impl;

/// Rotating local error log for desktop builds (Windows/macOS/Linux).
///
/// Crashlytics is intentionally mobile-only (see
/// `CapabilityDetector.hasFirebaseCrashlyticsSupport`), so uncaught errors on
/// desktop would otherwise leave no field trail. This service appends them to
/// a local `zap-error.log` file and then chains to whatever error handlers
/// were installed before it (bootstrap's Crashlytics wiring), preserving the
/// existing pipeline end to end.
///
/// Rotation policy: when the active log would exceed 512KB, it is renamed to
/// `zap-error.log.1`, shifting any older generation down (`zap-error.log.2`),
/// keeping at most 2 rotated generations.
///
/// All disk IO is buffered and fire-and-forget with try/catch so logging can
/// never crash the app. Web compiles against `desktop_error_log_stub.dart`;
/// on mobile the io variant no-ops via a platform gate, leaving Crashlytics
/// semantics untouched.
class DesktopErrorLog {
  DesktopErrorLog._();

  /// Installs the desktop error-log handlers. Must run after widget binding
  /// initialization (path_provider requires it) and after bootstrap's own
  /// handler assignment so those are captured as the chained "prior" handlers.
  /// Idempotent; fast no-op on web and mobile.
  static Future<void> ensureInitialized() => impl.ensureInitialized();

  /// Records an uncaught zone error (from runZonedGuarded in main.dart).
  /// No-op unless the desktop log is active.
  static void recordUncaught(Object error, StackTrace stackTrace) =>
      impl.recordUncaught(error, stackTrace);
}
