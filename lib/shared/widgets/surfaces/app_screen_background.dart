import 'package:material_ui/material_ui.dart';

/// Plain page background. The Figma screens use the flat scaffold colour; the
/// earlier blue accent wash is not part of the design.
class AppScreenBackground extends StatelessWidget {
  final Widget child;

  const AppScreenBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: SizedBox.expand(child: child),
      );
}
