import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Drives the ambient background animation shared by `AppScaffold` and
/// `AppPageBody`.
///
/// `pulse` (active states) keeps looping. Every other mode plays one cycle and
/// then holds a static frame, so an idle screen stops repainting. The breathe
/// painter is periodic, so the held frame matches the start frame. Under
/// reduced motion the controller rests at 0 and never starts.
class AmbientLoop {
  AmbientLoop(TickerProvider vsync, AmbientMode mode)
      : controller = AnimationController(
          vsync: vsync,
          duration: _durationFor(mode),
        );

  final AnimationController controller;

  static Duration _durationFor(AmbientMode mode) => mode == AmbientMode.pulse
      ? const Duration(seconds: 2)
      : const Duration(seconds: 8);

  /// Reconciles the controller with the current mode and motion setting.
  /// [modeChanged] restarts the cycle for modes that settle.
  void sync({
    required AmbientMode mode,
    required bool reduced,
    bool modeChanged = false,
  }) {
    if (modeChanged) controller.duration = _durationFor(mode);
    if (mode == AmbientMode.none || reduced) {
      if (controller.isAnimating) controller.stop();
      controller.value = 0;
      return;
    }
    if (mode == AmbientMode.pulse) {
      // A one-shot cycle may still be running from the previous mode.
      if (modeChanged || !controller.isAnimating) {
        controller.repeat(reverse: true);
      }
      return;
    }
    if (modeChanged || controller.value == 0 && !controller.isAnimating) {
      controller.forward(from: 0);
    }
  }

  void dispose() => controller.dispose();
}
