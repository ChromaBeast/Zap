import 'package:zap/l10n/app_copy.dart';
import 'dart:io';
import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/models/history_peer_label.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/utils/file_type_utils.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/transfers/history/widgets/bounded_file_image.dart';
import 'package:zap/features/transfers/history/widgets/file_exists_builder.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class FilePreviewContextMenu extends StatelessWidget {
  final TransferHistoryTableData item;
  final HistoryFeatureState controller;

  const FilePreviewContextMenu({
    super.key,
    required this.item,
    required this.controller,
  });

  /// Opens the menu growing out of the row that was long-pressed, so it reads
  /// as that file's menu rather than something unrelated popping in.
  static void show(
    BuildContext context,
    TransferHistoryTableData item,
    HistoryFeatureState controller,
  ) {
    final origin = _originOf(context);
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: AppCopy.text('uiDismissPreview'),
      barrierColor: Colors.black.withValues(alpha: 0.4),
      // Reduced motion keeps a short fade so the menu never hard-cuts.
      transitionDuration: AppMotion.fadeFor(context, AppMotion.normal),
      pageBuilder: (context, animation, secondaryAnimation) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: AppMotion.emphasizedOut,
          reverseCurve: AppMotion.easeIn,
        );
        Widget menu = Center(
          child: FilePreviewContextMenu(item: item, controller: controller),
        );
        // Under reduced motion the menu only fades; nothing grows or travels.
        if (!AppMotion.isReduced(context)) {
          menu = ScaleTransition(
            alignment: origin,
            scale: Tween<double>(begin: 0.5, end: 1).animate(curved),
            child: menu,
          );
        }
        return AnimatedBuilder(
          animation: curved,
          builder: (context, child) => BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: 8 * curved.value,
              sigmaY: 8 * curved.value,
            ),
            child: child,
          ),
          child: FadeTransition(opacity: curved, child: menu),
        );
      },
    );
  }

  /// Where [context]'s widget sits on screen, as an [Alignment] for scaling
  /// from it. Falls back to the centre when it has no size yet.
  static Alignment _originOf(BuildContext context) {
    final box = context.findRenderObject();
    final screen = MediaQuery.sizeOf(context);
    if (box is! RenderBox || !box.hasSize || screen.isEmpty) {
      return Alignment.center;
    }
    final centre = box.localToGlobal(box.size.center(Offset.zero));
    return Alignment(
      (centre.dx / screen.width * 2 - 1).clamp(-1.0, 1.0),
      (centre.dy / screen.height * 2 - 1).clamp(-1.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FileExistsBuilder(
      path: item.filePath,
      builder: (context, exists) => _buildMenu(context, exists ?? false),
    );
  }

  Widget _buildMenu(BuildContext context, bool fileExists) {
    final dialogBg = AppTokens.elevatedSurfaceFor(context);
    final hairline = AppTokens.subtleBorderFor(context);
    final path = item.filePath;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Material(
        color: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ContextMenuPreview(
              hairline: hairline,
              dialogBg: dialogBg,
              fileExists: fileExists,
              path: path,
              item: item,
              peer: controller.peerLabelFor(item.userOrDeviceName),
            ),
            const SizedBox(height: 12),
            _ContextMenuActions(
              fileExists: fileExists,
              hairline: hairline,
              dialogBg: dialogBg,
              buildMenuAction: _buildMenuAction,
              item: item,
              controller: controller,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive
        ? AppTokens.dangerFor(context)
        : AppTokens.textFor(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 14),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContextMenuPreview extends StatelessWidget {
  const _ContextMenuPreview({
    required this.hairline,
    required this.dialogBg,
    required this.fileExists,
    required this.path,
    required this.item,
    required this.peer,
  });

  final Color hairline;
  final Color dialogBg;
  final bool fileExists;
  final String? path;
  final TransferHistoryTableData item;

  /// The peer as History shows it, with own-device ids named.
  final String peer;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: dialogBg,
        borderRadius: BorderRadius.circular(AppTokens.r28),
        border: Border.all(color: hairline),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTokens.r28),
        child: Column(
          children: [
            if (fileExists && FileTypeUtils.isImage(item.fileName))
              SizedBox(
                height: 180,
                width: double.infinity,
                child: Image(
                  image: ResizeImage(
                    BoundedFileImage(File(path!)),
                    width: 900,
                    height: 900,
                    policy: ResizeImagePolicy.fit,
                  ),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Icon(LucideIcons.image, size: 48),
                ),
              )
            else
              Container(
                height: 120,
                width: double.infinity,
                color: AppTokens.cardFor(context),
                child: Icon(
                  FileTypeUtils.isVideo(item.fileName)
                      ? LucideIcons.circle_play
                      : FileTypeUtils.isAudio(item.fileName)
                          ? LucideIcons.eighth_notes
                          : LucideIcons.file,
                  size: 48,
                  color: AppTokens.accentFor(context),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.fileName,
                    style: AppTokens.titleMd
                        .copyWith(color: AppTokens.textFor(context)),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${FileSizeFormatter.format(item.fileSize)} · ${historyPeerLine(
                      isSender: item.isSender,
                      peer: peer,
                    )}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTokens.bodyMd.copyWith(
                      color: AppTokens.mutedTextFor(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContextMenuActions extends StatelessWidget {
  const _ContextMenuActions({
    required this.fileExists,
    required this.hairline,
    required this.dialogBg,
    required this.buildMenuAction,
    required this.item,
    required this.controller,
  });

  final bool fileExists;
  final Color hairline;
  final Color dialogBg;
  final Widget Function(BuildContext,
      {required IconData icon,
      bool isDestructive,
      required String label,
      required void Function() onTap}) buildMenuAction;
  final TransferHistoryTableData item;
  final HistoryFeatureState controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: dialogBg,
        borderRadius: BorderRadius.circular(AppTokens.r20),
        border: Border.all(color: hairline),
      ),
      child: Column(
        children: [
          if (fileExists) ...[
            buildMenuAction(
              context,
              icon: LucideIcons.external_link,
              label: AppCopy.text('ui9c85df05'),
              onTap: () {
                Zap.back();
                FileTypeUtils.handleTap(item, controller);
              },
            ),
            const Divider(height: 1),
          ],
          buildMenuAction(
            context,
            icon: LucideIcons.info,
            label: AppCopy.text('ui136a35ae'),
            onTap: () {
              Zap.back();
              Zap.toNamed(AppRoutes.fileDetails, arguments: item);
            },
          ),
          const Divider(height: 1),
          buildMenuAction(
            context,
            icon: LucideIcons.square_check,
            label: AppCopy.text('uiSelect'),
            onTap: () {
              Zap.back();
              controller.toggleBulkSelectionMode(true);
              controller.toggleBulkEntry(item.id);
            },
          ),
          const Divider(height: 1),
          buildMenuAction(
            context,
            icon: LucideIcons.trash,
            label: AppCopy.text('ui5f9ef9c3'),
            isDestructive: true,
            onTap: () {
              Zap.back();
              controller.removeEntry(item);
            },
          ),
        ],
      ),
    );
  }
}
