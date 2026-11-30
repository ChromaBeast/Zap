import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:zap/core/theme/desktop_platform.dart';

/// Ctrl/Cmd + 1..[tabCount] switches tabs on desktop; a no-op elsewhere.
class DesktopTabShortcuts extends StatelessWidget {
  const DesktopTabShortcuts({
    super.key,
    required this.onTabSelected,
    required this.child,
    this.tabCount = 3,
  });

  final ValueChanged<int> onTabSelected;
  final Widget child;
  final int tabCount;

  static const _digits = [
    LogicalKeyboardKey.digit1,
    LogicalKeyboardKey.digit2,
    LogicalKeyboardKey.digit3,
    LogicalKeyboardKey.digit4,
    LogicalKeyboardKey.digit5,
  ];

  @override
  Widget build(BuildContext context) {
    if (!isDesktopTarget) return child;
    final command = usesCommandModifier;
    return CallbackShortcuts(
      bindings: {
        for (var i = 0; i < tabCount && i < _digits.length; i++)
          SingleActivator(_digits[i], meta: command, control: !command): () =>
              onTabSelected(i),
      },
      child: Focus(autofocus: true, child: child),
    );
  }
}
