import 'dart:async';

import 'package:flutter/services.dart';
import 'package:zap/shared/state/app_runtime.dart';

/// Provides haptic and audio feedback for transfer events.
///
/// This service enhances the user experience by providing
/// tactile and audio feedback during transfer operations,
/// making the app feel more responsive and native-like.
class TransferFeedbackService extends AppResource {
  TransferFeedbackService({
    this.enableHaptics = true,
    this.enableSounds = true,
  });

  /// Whether haptic feedback is enabled.
  final bool enableHaptics;

  /// Whether sound feedback is enabled.
  final bool enableSounds;

  /// Called when a transfer starts.
  void onTransferStarted() {
    if (enableHaptics) {
      HapticFeedback.lightImpact();
    }
    _playClick();
  }

  /// Called when a transfer makes progress (throttled).
  /// Use sparingly to avoid overwhelming the user.
  void onTransferProgress() {
    // No haptic for progress - would be too frequent
  }

  /// Called when a transfer completes successfully.
  void onTransferCompleted() {
    if (enableHaptics) {
      HapticFeedback.mediumImpact();
    }
    _playClick();
  }

  /// Called when a transfer fails.
  void onTransferFailed() {
    if (enableHaptics) {
      HapticFeedback.heavyImpact();
    }
    _playAlert();
  }

  /// Called when a transfer is cancelled.
  void onTransferCancelled() {
    if (enableHaptics) {
      HapticFeedback.lightImpact();
    }
    _playAlert();
  }

  /// Called when a file is received.
  void onFileReceived() {
    if (enableHaptics) {
      HapticFeedback.selectionClick();
    }
    _playClick();
  }

  /// Called when a batch transfer completes.
  void onBatchCompleted(int fileCount) {
    if (enableHaptics) {
      // Double pulse for batch completion
      HapticFeedback.mediumImpact();
      Future.delayed(const Duration(milliseconds: 100), () {
        HapticFeedback.mediumImpact();
      });
    }
    _playClick();
  }

  /// Called when a peer is discovered.
  void onPeerDiscovered() {
    if (enableHaptics) {
      HapticFeedback.selectionClick();
    }
    _playClick();
  }

  /// Called when a connection is established.
  void onConnectionEstablished() {
    if (enableHaptics) {
      HapticFeedback.lightImpact();
    }
    _playClick();
  }

  /// Called when a connection is lost.
  void onConnectionLost() {
    if (enableHaptics) {
      HapticFeedback.heavyImpact();
    }
    _playAlert();
  }

  /// Called when an error occurs (non-transfer).
  void onError() {
    if (enableHaptics) {
      HapticFeedback.vibrate();
    }
    _playAlert();
  }

  /// Called for a successful action (e.g., file saved).
  void onSuccess() {
    if (enableHaptics) {
      HapticFeedback.mediumImpact();
    }
    _playClick();
  }

  void _playClick() {
    if (!enableSounds) return;
    unawaited(SystemSound.play(SystemSoundType.click));
  }

  void _playAlert() {
    if (!enableSounds) return;
    unawaited(SystemSound.play(SystemSoundType.alert));
  }
}
