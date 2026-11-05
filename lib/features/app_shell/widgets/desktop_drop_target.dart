import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/desktop_platform.dart';

/// Accepts files dragged onto the window from Finder or Explorer. Inactive on
/// phones and web, where it returns [child] untouched.
class DesktopDropTarget extends StatefulWidget {
  const DesktopDropTarget({
    super.key,
    required this.onPaths,
    required this.label,
    required this.child,
  });

  final ValueChanged<List<String>> onPaths;
  final String label;
  final Widget child;

  @override
  State<DesktopDropTarget> createState() => _DesktopDropTargetState();
}

class _DesktopDropTargetState extends State<DesktopDropTarget> {
  bool _dragging = false;

  void _setDragging(bool value) {
    if (mounted && _dragging != value) setState(() => _dragging = value);
  }

  @override
  Widget build(BuildContext context) {
    if (!isDesktopTarget) return widget.child;
    final scheme = Theme.of(context).colorScheme;
    return DropTarget(
      onDragEntered: (_) => _setDragging(true),
      onDragExited: (_) => _setDragging(false),
      onDragDone: (details) {
        _setDragging(false);
        final paths = [
          for (final file in details.files)
            if (file.path.isNotEmpty) file.path,
        ];
        if (paths.isNotEmpty) widget.onPaths(paths);
      },
      child: Stack(children: [
        widget.child,
        if (_dragging)
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                margin: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.10),
                  border: Border.all(color: scheme.primary, width: 2),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(
                  widget.label,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: scheme.primary),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}
