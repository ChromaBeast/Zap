import 'package:zap/l10n/app_copy.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/file_type_utils.dart';

class PastActivitySection extends StatefulWidget {
  const PastActivitySection({super.key});

  @override
  State<PastActivitySection> createState() => _PastActivitySectionState();
}

class _PastActivitySectionState extends State<PastActivitySection> {
  bool _isActivated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _isActivated = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isActivated) return const SizedBox.shrink();

    final historyController = Zap.maybeFind<HistoryFeatureState>();
    final mainController = Zap.maybeFind<MainShellState>();
    if (historyController == null || mainController == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AppSignalBuilder(() {
      final files = historyController.recentTerminalHistory;
      if (files.isEmpty) return const SizedBox.shrink();
      // Show up to 6 most recent files; tiles cap at ~132px wide so the grid
      // stays thumbnail-sized on wide windows instead of ballooning.
      final displayFiles = files.take(6).toList();

      return AppGlassCard(
        opacity: isDark ? 0.45 : 0.65,
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    AppCopy.text('ui8fd4cc07'),
                    style: AppTokens.titleMd.copyWith(
                      color: AppTokens.textFor(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: mainController.showHistory,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Text(
                      AppCopy.text('uia475d9f3'),
                      style: AppTokens.bodyMd.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: displayFiles.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 132,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                final file = displayFiles[index];
                return _GridFilePreview(
                  file: file,
                  onTap: () {
                    FileTypeUtils.handleTap(file, historyController);
                  },
                );
              },
            ),
          ],
        ),
      );
    });
  }
}

class _GridFilePreview extends StatelessWidget {
  final TransferHistoryTableData file;
  final VoidCallback onTap;

  const _GridFilePreview({
    required this.file,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    final path = file.filePath;
    final hasPath = path != null && path.isNotEmpty;
    final ext = file.fileName.split('.').last.toLowerCase();

    final isImage = ['jpg', 'jpeg', 'png', 'webp', 'gif'].contains(ext);
    final isVideo = ['mp4', 'mov', 'mkv', 'avi', 'webm'].contains(ext);
    final isPdf = ext == 'pdf';

    // Generic tile, also shown when an image file is missing or unreadable.
    final Widget fallbackContent = Container(
          color: primaryColor.withValues(alpha: 0.08),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  LucideIcons.file,
                  color: primaryColor.withValues(alpha: 0.7),
                  size: 24,
                ),
                const SizedBox(height: 4),
                Text(
                  ext.toUpperCase(),
                  style: AppTokens.label.copyWith(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
        );

    Widget previewContent;

    if (isImage && hasPath) {
      // Decode at tile size rather than full photo resolution; a missing file
      // falls back via errorBuilder instead of a blocking existsSync().
      previewContent = Image.file(
        File(path),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        cacheWidth: 400,
        errorBuilder: (_, __, ___) => fallbackContent,
      );
    } else if (isVideo) {
      previewContent = Container(
        color: Colors.black.withValues(alpha: 0.4),
        child: Center(
          child: Icon(
            LucideIcons.circle_play,
            color: Colors.white.withValues(alpha: 0.85),
            size: 32,
          ),
        ),
      );
    } else if (isPdf) {
      previewContent = Container(
        color: AppTokens.signalRose.withValues(alpha: 0.1),
        child: const Center(
          child: Icon(
            LucideIcons.file_text,
            color: AppTokens.signalRose,
            size: 28,
          ),
        ),
      );
    } else {
      previewContent = fallbackContent;
    }

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.03)
                : Colors.black.withValues(alpha: 0.03),
            border: Border.all(
              color: AppTokens.textFor(context).withValues(alpha: 0.08),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            children: [
              Positioned.fill(child: previewContent),
              // File type badge for videos / PDFs on top
              if (isVideo || isPdf)
                Positioned(
                  top: 6,
                  left: 6,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: (isVideo
                              ? AppTokens.signalBlue
                              : AppTokens.signalRose)
                          .withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      ext.toUpperCase(),
                      style: AppTokens.label.copyWith(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              // Subtly overlay file name at the bottom
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withValues(alpha: 0.85),
                        Colors.black.withValues(alpha: 0.0),
                      ],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                  child: Text(
                    file.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTokens.label.copyWith(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
