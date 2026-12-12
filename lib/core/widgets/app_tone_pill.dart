import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// The one status pill: a 6px dot and a 12/500 label on a tinted fill.
///
/// Feature pills (history status, friend status) decide their own colours and
/// hand them here, so every pill in the app shares one shape, size and type.
class AppTonePill extends StatelessWidget {
  const AppTonePill({
    super.key,
    required this.label,
    required this.foreground,
    required this.background,
  });

  /// Colour of the dot and the label; must be AA-legible on [background].
  final Color foreground;
  final Color background;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppTokens.rFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration:
                BoxDecoration(color: foreground, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTokens.label.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 0,
              height: 1.33,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
