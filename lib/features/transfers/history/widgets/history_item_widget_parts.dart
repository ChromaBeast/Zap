import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';

IconData _getFileTypeIcon(String fileName) {
  final ext = fileName.split('.').last.toLowerCase();
  switch (ext) {
    case 'jpg':
    case 'jpeg':
    case 'png':
    case 'gif':
    case 'webp':
    case 'bmp':
    case 'heic':
      return Icons.image_outlined;
    case 'mp4':
    case 'mkv':
    case 'mov':
    case 'avi':
    case 'webm':
      return Icons.movie_outlined;
    case 'mp3':
    case 'wav':
    case 'm4a':
    case 'aac':
    case 'flac':
      return Icons.audiotrack_outlined;
    case 'pdf':
      return Icons.picture_as_pdf_outlined;
    case 'doc':
    case 'docx':
    case 'txt':
    case 'csv':
    case 'xls':
    case 'xlsx':
    case 'ppt':
    case 'pptx':
    case 'md':
      return Icons.description_outlined;
    case 'zip':
    case 'rar':
    case '7z':
    case 'tar':
    case 'gz':
      return Icons.inventory_2_outlined;
    case 'apk':
      return Icons.android_outlined;
    default:
      return Icons.insert_drive_file_outlined;
  }
}

class HistoryFileIcon extends StatelessWidget {
  const HistoryFileIcon({
    super.key,
    required this.item,
  });

  final TransferHistoryTableData item;

  @override
  Widget build(BuildContext context) {
    final iconData = _getFileTypeIcon(item.fileName);
    final theme = Theme.of(context);
    
    Color bgTint;
    Color iconColor;
    final ext = item.fileName.split('.').last.toLowerCase();
    
    if (['jpg', 'jpeg', 'png', 'gif', 'webp', 'heic'].contains(ext)) {
      bgTint = ZapTokens.signalPurple.withValues(alpha: 0.08);
      iconColor = ZapTokens.signalPurple;
    } else if (['mp4', 'mkv', 'mov', 'avi', 'webm'].contains(ext)) {
      bgTint = ZapTokens.signalRose.withValues(alpha: 0.08);
      iconColor = ZapTokens.signalRose;
    } else if (['mp3', 'wav', 'm4a', 'aac', 'flac'].contains(ext)) {
      bgTint = ZapTokens.signalAmber.withValues(alpha: 0.08);
      iconColor = ZapTokens.signalAmber;
    } else if (['pdf', 'doc', 'docx', 'txt', 'csv', 'xls', 'xlsx', 'ppt', 'pptx', 'md'].contains(ext)) {
      bgTint = ZapTokens.signalBlue.withValues(alpha: 0.08);
      iconColor = ZapTokens.signalBlue;
    } else if (['zip', 'rar', '7z', 'tar', 'gz'].contains(ext)) {
      bgTint = ZapTokens.signalAmber.withValues(alpha: 0.12);
      iconColor = ZapTokens.signalAmber;
    } else if (ext == 'apk') {
      bgTint = ZapTokens.signalGreen.withValues(alpha: 0.08);
      iconColor = ZapTokens.signalGreen;
    } else {
      bgTint = ZapTokens.mutedTextFor(context).withValues(alpha: 0.08);
      iconColor = ZapTokens.mutedTextFor(context);
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: bgTint,
            borderRadius: BorderRadius.circular(ZapTokens.r12),
          ),
          child: Icon(
            iconData,
            color: iconColor,
            size: 22,
          ),
        ),
        Positioned(
          bottom: -2,
          right: -2,
          child: Container(
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              color: item.isSender ? ZapTokens.signalBlue : ZapTokens.signalGreen,
              shape: BoxShape.circle,
              border: Border.all(
                color: theme.cardColor,
                width: 1.5,
              ),
            ),
            child: Icon(
              item.isSender ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
              color: Colors.white,
              size: 9,
            ),
          ),
        ),
      ],
    );
  }
}

class HistoryItemText extends StatelessWidget {
  const HistoryItemText({
    super.key,
    required this.item,
  });

  final TransferHistoryTableData item;

  @override
  Widget build(BuildContext context) {
    final peerName = item.userOrDeviceName.trim();
    final direction = item.isSender ? 'Sent' : 'Received';
    final peerPart = peerName.isNotEmpty
        ? (item.isSender ? 'Sent to $peerName' : 'Received from $peerName')
        : direction;
    final sizeLabel = FileSizeFormatter.format(item.fileSize);
    
    final rawStatus = item.status.toLowerCase();
    final statusText = (rawStatus == 'completed' || rawStatus == 'success')
        ? 'Success'
        : (rawStatus == 'failed' ? 'Failed' : (rawStatus == 'cancelled' ? 'Cancelled' : item.status));

    final subtitle = '$peerPart  •  $sizeLabel  •  $statusText';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          item.fileName,
          style: ZapTokens.bodyLg.copyWith(
            fontWeight: FontWeight.w700,
            color: ZapTokens.textFor(context),
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: ZapTokens.bodyMd.copyWith(
            color: ZapTokens.mutedTextFor(context),
            fontSize: 12,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ],
    );
  }
}

class HistoryItemMeta extends StatelessWidget {
  const HistoryItemMeta({
    super.key,
    required this.item,
    required this.statusColor,
    required this.statusText,
  });

  final TransferHistoryTableData item;
  final Color statusColor;
  final String statusText;

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
