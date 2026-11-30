import 'package:desktop_drop/desktop_drop.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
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
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTokens.primaryDark.withValues(alpha: 0.9),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.85),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(AppTokens.r28),
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(LucideIcons.download,
                          color: Colors.white, size: 30),
                    ),
                    const SizedBox(height: AppTokens.space16),
                    Text(
                      widget.label,
                      textAlign: TextAlign.center,
                      style: AppTokens.displayMd.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ]),
    );
  }
}
