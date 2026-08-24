import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/transfers/file_selection/widgets/add_files_zone.dart';
import 'package:zap/features/transfers/file_selection/widgets/category_chips_row.dart';
import 'package:zap/features/transfers/file_selection/widgets/file_selection_composer_summary.dart';
import 'package:zap/features/transfers/file_selection/widgets/selected_files_list.dart';
import 'package:zap/features/transfers/file_selection/widgets/sticky_bottom_bar.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class FileSelectionScreen extends ConsumerWidget {
  const FileSelectionScreen({super.key});

  Future<void> _closeSelectionScreen(
    BuildContext context,
    RemoteShareWorkflow controller,
  ) async {
    if (controller.selectedFiles.isEmpty) {
      Zap.back();
      return;
    }

    final discard = await Zap.dialog<bool>(
      AppConfirmDialog(
        titleText: 'Discard selected files?',
        contentText:
            'You have a transfer batch ready. Leaving now will remove the selected files.',
        primaryLabel: 'Discard',
        onPrimary: () => Zap.back<bool>(result: true),
        primaryDestructive: true,
        secondaryLabel: 'Keep editing',
        onSecondary: () => Zap.back<bool>(result: false),
      ),
    );

    if (discard == true) {
      controller.clearSelectedFiles();
      if (context.mounted) {
        Zap.back();
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(remoteShareWorkflowProvider);
    return AppSignalBuilder(
      () => PopScope(
        canPop: controller.selectedFiles.isEmpty,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          _closeSelectionScreen(context, controller);
        },
        child: AppScaffold(
          ambient: AmbientMode.none,
          padding: EdgeInsets.zero,
          bottomNavigationBar: StickyBottomBar(controller: controller),
          appBar: AppAppBar(
            titleText: 'Select files',
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => _closeSelectionScreen(context, controller),
            ),
          ),
          body: _FileSelectionDropSurface(
            controller: controller,
            child: ResponsiveContent(
              padding: EdgeInsets.zero,
              child: Column(
              children: [
                CategoryChipsRow(controller: controller),
                AddFilesZone(controller: controller),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.space20,
                  ),
                  child: FileSelectionComposerSummary(controller: controller),
                ),
                const SizedBox(height: AppTokens.space8),
                SelectedFilesList(controller: controller),
              ],
            ),
              ),
          ),
        ),
      ),
    );
  }
}

class _FileSelectionDropSurface extends StatefulWidget {
  const _FileSelectionDropSurface({
    required this.controller,
    required this.child,
  });

  final RemoteShareWorkflow controller;
  final Widget child;

  @override
  State<_FileSelectionDropSurface> createState() =>
      _FileSelectionDropSurfaceState();
}

class _FileSelectionDropSurfaceState extends State<_FileSelectionDropSurface> {
  bool _isDragOver = false;
  bool _isHovering = false;

  void _setDragOver(bool value) {
    if (_isDragOver == value) return;
    setState(() => _isDragOver = value);
  }

  void _setHovering(bool value) {
    if (_isHovering == value) return;
    setState(() => _isHovering = value);
  }

  @override
  Widget build(BuildContext context) {
    final active = _isDragOver || _isHovering;

    return DragTarget<Object>(
      onWillAcceptWithDetails: (_) {
        _setDragOver(true);
        return true;
      },
      onLeave: (_) => _setDragOver(false),
      onAcceptWithDetails: (_) => _setDragOver(false),
      builder: (context, _, __) {
        return MouseRegion(
          onEnter: (_) => _setHovering(true),
          onExit: (_) => _setHovering(false),
          child: AnimatedContainer(
            duration: AppMotion.hoverDuration,
            curve: AppMotion.ease,
            decoration: BoxDecoration(
              color: active
                  ? AppTokens.signalBlue.withValues(alpha: 0.04)
                  : Colors.transparent,
              border: Border.all(
                color: active
                    ? AppTokens.signalBlue.withValues(alpha: 0.32)
                    : Colors.transparent,
                width: 2,
              ),
              boxShadow: [
                if (active)
                  BoxShadow(
                    color: AppTokens.signalBlue.withValues(alpha: 0.16),
                    blurRadius: 40,
                    spreadRadius: -12,
                  ),
              ],
            ),
            child: Stack(
              children: [
                widget.child,
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: active ? 1 : 0,
                      duration: AppMotion.hoverDuration,
                      child: CustomPaint(
                        painter: _MagneticDropPainter(
                          color: AppTokens.signalBlue.withValues(alpha: 0.18),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MagneticDropPainter extends CustomPainter {
  const _MagneticDropPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final center = Offset(size.width / 2, size.height * 0.38);
    for (final radius in const [72.0, 128.0, 196.0]) {
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MagneticDropPainter oldDelegate) =>
      oldDelegate.color != color;
}
