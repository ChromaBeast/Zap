import 'package:material_ui/material_ui.dart';

/// A widget that limits the text scaling factor to a maximum value.
///
/// This is used to ensure the UI layout doesn't break when users set very
/// large text size settings in their operating system.
class AppTextScaleLimiter extends StatelessWidget {
  const AppTextScaleLimiter({
    super.key,
    this.maxScaleFactor = 2.0,
    required this.child,
  });

  final double maxScaleFactor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mediaQueryData = MediaQuery.of(context);
    return MediaQuery(
      data: mediaQueryData.copyWith(
        textScaler:
            mediaQueryData.textScaler.clamp(maxScaleFactor: maxScaleFactor),
      ),
      child: child,
    );
  }
}
