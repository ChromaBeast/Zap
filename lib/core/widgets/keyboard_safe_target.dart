import 'package:material_ui/material_ui.dart';

/// Keeps [child], usually a form's submit button, scrolled into view above
/// the keyboard while [focusNode] has focus.
///
/// Flutter only scrolls the focused field itself into view, so a button a
/// few rows below it stays behind the keyboard. Wrap the button and pass the
/// last field's focus node; the nearest [Scrollable] does the scrolling.
class KeyboardSafeTarget extends StatefulWidget {
  const KeyboardSafeTarget({
    super.key,
    required this.focusNode,
    required this.child,
  });

  final FocusNode focusNode;
  final Widget child;

  @override
  State<KeyboardSafeTarget> createState() => _KeyboardSafeTargetState();
}

class _KeyboardSafeTargetState extends State<KeyboardSafeTarget>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.focusNode.addListener(_schedule);
    _schedule();
  }

  @override
  void didUpdateWidget(covariant KeyboardSafeTarget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_schedule);
      widget.focusNode.addListener(_schedule);
    }
    // The form above may have grown (an error banner, say) while the field
    // kept focus, which can push the target back under the keyboard.
    _schedule();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.focusNode.removeListener(_schedule);
    super.dispose();
  }

  /// The keyboard opening or closing changes the window metrics.
  @override
  void didChangeMetrics() => _schedule();

  void _schedule() {
    if (!widget.focusNode.hasFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  void _reveal() {
    if (!mounted || !widget.focusNode.hasFocus) return;
    Scrollable.ensureVisible(
      context,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
