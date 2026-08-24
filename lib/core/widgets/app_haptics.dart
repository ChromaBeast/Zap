import 'package:flutter/services.dart';
import 'package:zap/shared/services/system/feedback/feedback_sound_service.dart';
import 'package:zap/shared/state/zap.dart';

/// Central haptic vocabulary. Every interaction picks a tier from here so
/// intensity stays meaningful across the app (and can be disabled in one
/// place via feedback settings).
enum AppHapticTier {
  /// Subtle confirmation of a selection change (chips, toggles, tabs).
  selection,

  /// Light tick for small confirmations (copy, dismiss).
  light,

  /// Medium impact paired with primary actions.
  medium,

  /// Success pattern for completed outcomes.
  success,

  /// Warning pattern for failures and destructive confirmations.
  warning,
}

class AppHaptics {
  AppHaptics._();

  static bool get _enabled {
    try {
      return Zap.find<FeedbackSettingsState>().hapticsEnabled;
    } catch (_) {
      return true;
    }
  }

  static void fire(AppHapticTier tier) {
    if (!_enabled) return;
    switch (tier) {
      case AppHapticTier.selection:
        HapticFeedback.selectionClick();
        break;
      case AppHapticTier.light:
        HapticFeedback.lightImpact();
        break;
      case AppHapticTier.medium:
        HapticFeedback.mediumImpact();
        break;
      case AppHapticTier.success:
        HapticFeedback.heavyImpact();
        break;
      case AppHapticTier.warning:
        HapticFeedback.vibrate();
        break;
    }
  }
}
