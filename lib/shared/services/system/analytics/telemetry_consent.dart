import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/bootstrap/firebase_emulator.dart';
import 'package:zap/shared/services/system/analytics/analytics_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/capability_detector.dart';

/// Single source of truth for the user's telemetry consent (GDPR / DPDP).
///
/// Telemetry is opt-in: an unset value means "no collection". [apply] pushes
/// the value to Firebase Analytics, Crashlytics and Performance; call it at
/// startup after Firebase init and whenever the user changes the toggle
/// (via [setEnabled]).
class TelemetryConsent {
  const TelemetryConsent._();

  /// Storage key shared with the Settings -> Privacy toggle.
  static const String storageKey = 'help_improve_product';

  /// Whether the user opted in. Defaults to false when unset.
  static bool isEnabled() => GetStorage().read<bool>(storageKey) ?? false;

  /// Set once the one-time consent prompt has been shown (or made moot by
  /// onboarding's own toggle), so it never appears again.
  static const String promptedKey = 'telemetry.consent.prompted.v1';

  /// Whether the user ever chose on or off (Settings, onboarding or prompt).
  static bool hasDecided() => GetStorage().read<bool>(storageKey) != null;

  /// Whether to show the one-time prompt: only to people who finished
  /// onboarding before it had a consent toggle and never chose since.
  static bool shouldPrompt({required bool onboardingCompleted}) =>
      onboardingCompleted &&
      !hasDecided() &&
      GetStorage().read<bool>(promptedKey) != true;

  static Future<void> markPrompted() => GetStorage().write(promptedKey, true);

  /// Persists the user's choice and applies it to every Firebase SDK.
  static Future<void> setEnabled(bool enabled) async {
    await GetStorage().write(storageKey, enabled);
    await apply(enabled);
  }

  /// Applies [enabled] (default: the stored value) to Analytics, Crashlytics
  /// and Performance. Unsupported platforms are skipped; errors are logged.
  static Future<void> apply([bool? enabled]) async {
    // Emulator builds (demo footage) never send telemetry, whatever the
    // stored consent says.
    final value = firebaseEmulatorEnabled ? false : (enabled ?? isEnabled());
    await _guarded('analytics', () async {
      if (Zap.isRegistered<AnalyticsService>()) {
        await AnalyticsService.to.setCollectionEnabled(value);
      }
    });
    await _guarded('crashlytics', () => crashlyticsApplier(value));
    await _guarded('performance', () => performanceApplier(value));
  }

  static Future<void> _guarded(String name, Future<void> Function() run) async {
    try {
      await run();
    } catch (e) {
      Zap.log('TelemetryConsent: applying $name consent failed: $e');
    }
  }

  @visibleForTesting
  static Future<void> Function(bool) crashlyticsApplier = (value) async {
    if (!CapabilityDetector.hasFirebaseCrashlyticsSupport() ||
        Firebase.apps.isEmpty) {
      return;
    }
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(value);
  };

  @visibleForTesting
  static Future<void> Function(bool) performanceApplier = (value) async {
    if (!CapabilityDetector.hasFirebasePerformanceSupport() ||
        Firebase.apps.isEmpty) {
      return;
    }
    await FirebasePerformance.instance.setPerformanceCollectionEnabled(value);
  };
}
