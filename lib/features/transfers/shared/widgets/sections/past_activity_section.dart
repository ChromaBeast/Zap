import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/shared/widgets/common/home_icon_tile.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/utils/file_type_utils.dart';

/// Rows shown on home; "See all" opens the full history.
const _maxRows = 3;

/// Home's "Recent activity": the latest finished transfers as compact rows.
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

    return AppSignalBuilder(() {
      final files = historyController.recentTerminalHistory;
      if (files.isEmpty) return const SizedBox.shrink();
      final displayFiles = files.take(_maxRows).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeSectionHeader(
            title: AppCopy.text('ui8fd4cc07'),
            actionLabel: AppCopy.text('uia475d9f3'),
            onAction: mainController.showHistory,
          ),
          const SizedBox(height: AppTokens.space8),
          for (final file in displayFiles)
            _RecentActivityRow(
              file: file,
              onTap: () => FileTypeUtils.handleTap(file, historyController),
            ),
        ],
      );
    });
  }
}

class _RecentActivityRow extends StatelessWidget {
  const _RecentActivityRow({required this.file, required this.onTap});

  final TransferHistoryTableData file;
  final VoidCallback onTap;

  static (IconData, HomeTone) _visualFor(String fileName) {
    final ext =
        fileName.contains('.') ? fileName.split('.').last.toLowerCase() : '';
    const images = {'jpg', 'jpeg', 'png', 'webp', 'gif', 'heic', 'heif'};
    const videos = {'mp4', 'mov', 'mkv', 'avi', 'webm'};
    const audio = {'mp3', 'wav', 'm4a', 'aac', 'flac', 'ogg'};
    const archives = {'zip', 'rar', '7z', 'tar', 'gz'};
    const docs = {'pdf', 'doc', 'docx', 'txt', 'md', 'rtf'};
    if (images.contains(ext)) return (LucideIcons.image, HomeTone.blue);
    if (videos.contains(ext)) return (LucideIcons.video, HomeTone.purple);
    if (audio.contains(ext)) return (LucideIcons.eighth_notes, HomeTone.purple);
    if (archives.contains(ext)) {
      return (LucideIcons.file_archive, HomeTone.amber);
    }
    if (docs.contains(ext)) return (LucideIcons.file_text, HomeTone.teal);
    return (LucideIcons.file, HomeTone.neutral);
  }

  @override
  Widget build(BuildContext context) {
    final (icon, tone) = _visualFor(file.fileName);
    final peer = file.userOrDeviceName.trim();
    final subtitle = peer.isEmpty
        ? AppCopy.text(file.isSender ? 'uie28dfb9f' : 'ui5cf817d2')
        : AppCopy.text(
            file.isSender ? 'uiSentToPeer' : 'uiReceivedFromPeer', [peer]);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTokens.r12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppTokens.space8),
        child: Row(
          children: [
            HomeIconTile(icon: icon, tone: tone),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    file.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTokens.titleMd
                        .copyWith(color: AppTokens.textFor(context)),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTokens.bodyMd
                        .copyWith(color: AppTokens.mutedTextFor(context)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space12),
            Text(
              FileSizeFormatter.format(file.fileSize),
              style: TextStyle(
                fontFamily: AppTokens.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTokens.mutedTextFor(context),
                fontFeatures: AppTokens.tabularNums,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
