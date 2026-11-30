import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Shared interaction wrapper for tappable surfaces: pointer hover tracking,
/// keyboard focus traversal with a visible focus highlight (desktop), and
/// Space/Enter activation.
///
/// Wrap the visual representation in [builder]; use [hovered]/[pressed]/
/// [focused] to drive styling rather than local state.
class AppPressable extends StatefulWidget {
  final Widget Function(
    BuildContext context, {
    required bool hovered,
    required bool pressed,
    required bool focused,
  }) builder;
  final VoidCallback? onTap;

  const AppPressable({
    super.key,
    required this.builder,
    required this.onTap,
  });

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  final FocusNode _focusNode = FocusNode();
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  bool get _enabled => widget.onTap != null;

  void _setHovered(bool value) {
    if (!_enabled || _hovered == value) return;
    setState(() => _hovered = value);
  }

  void _setFocused(bool value) {
    if (_focused == value) return;
    setState(() => _focused = value);
  }

  void _setPressed(bool value) {
    if (!_enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      enabled: _enabled,
      focusNode: _focusNode,
      mouseCursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onShowHoverHighlight: _setHovered,
      onShowFocusHighlight: _setFocused,
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
      },
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => widget.onTap?.call(),
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: _enabled ? () => widget.onTap!() : null,
        child: widget.builder(
          context,
          hovered: _hovered,
          pressed: _pressed,
          focused: _focused,
        ),
      ),
    );
  }
}
