import 'package:zap/l10n/app_copy.dart';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/utils/file_type_utils.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';

class FilePreviewContextMenu extends StatelessWidget {
  final TransferHistoryTableData item;
  final HistoryFeatureState controller;

  const FilePreviewContextMenu({
    super.key,
    required this.item,
    required this.controller,
  });

  static void show(
    BuildContext context,
    TransferHistoryTableData item,
    HistoryFeatureState controller,
  ) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss preview',
      barrierColor: Colors.black.withValues(alpha: 0.4),
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, animation, secondaryAnimation) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Center(
              child: FilePreviewContextMenu(item: item, controller: controller),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dialogBg = isDark ? AppTokens.raisedDark : AppTokens.raised;
    final path = item.filePath;
    final fileExists =
        path != null && path.isNotEmpty && File(path).existsSync();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Material(
        color: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: dialogBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                    color: theme.dividerColor.withValues(alpha: 0.08)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Column(
                  children: [
                    if (fileExists && FileTypeUtils.isImage(item.fileName))
                      SizedBox(
                        height: 180,
                        width: double.infinity,
                        child: Image.file(File(path),
                            fit: BoxFit.cover, cacheHeight: 540),
                      )
                    else
                      Container(
                        height: 120,
                        width: double.infinity,
                        color: theme.dividerColor.withValues(alpha: 0.03),
                        child: Icon(
                          FileTypeUtils.isVideo(item.fileName)
                              ? Icons.play_circle_fill_rounded
                              : FileTypeUtils.isAudio(item.fileName)
                                  ? Icons.audiotrack_rounded
                                  : Icons.insert_drive_file_outlined,
                          size: 48,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.fileName,
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${FileSizeFormatter.format(item.fileSize)} • ${item.isSender ? "Sent to" : "Received from"} ${item.userOrDeviceName}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.55),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: dialogBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: theme.dividerColor.withValues(alpha: 0.08)),
              ),
              child: Column(
                children: [
                  if (fileExists) ...[
                    _buildMenuAction(
                      context,
                      icon: Icons.open_in_new_rounded,
                      label: AppCopy.text('ui9c85df05'),
                      onTap: () {
                        Zap.back();
                        FileTypeUtils.handleTap(item, controller);
                      },
                    ),
                    const Divider(height: 1),
                  ],
                  _buildMenuAction(
                    context,
                    icon: Icons.info_outline_rounded,
                    label: AppCopy.text('ui136a35ae'),
                    onTap: () {
                      Zap.back();
                      Zap.toNamed(AppRoutes.fileDetails, arguments: item);
                    },
                  ),
                  const Divider(height: 1),
                  _buildMenuAction(
                    context,
                    icon: Icons.check_box_outlined,
                    label: AppCopy.text('uib26d54ce'),
                    onTap: () {
                      Zap.back();
                      controller.toggleBulkSelectionMode(true);
                      controller.toggleBulkEntry(item.id);
                    },
                  ),
                  const Divider(height: 1),
                  _buildMenuAction(
                    context,
                    icon: Icons.delete_outline_rounded,
                    label: AppCopy.text('ui5f9ef9c3'),
                    isDestructive: true,
                    onTap: () {
                      Zap.back();
                      controller.removeEntry(item);
                    },
                  ),
                ],
              ),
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
    final theme = Theme.of(context);
    final color =
        isDestructive ? AppTokens.signalRose : theme.colorScheme.onSurface;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color.withValues(alpha: 0.8)),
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
