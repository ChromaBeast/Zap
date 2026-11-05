import 'dart:io';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/database/database.dart';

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

class HistoryFileIcon extends StatefulWidget {
  const HistoryFileIcon({
    super.key,
    required this.item,
  });

  final TransferHistoryTableData item;

  @override
  State<HistoryFileIcon> createState() => _HistoryFileIconState();
}

class _HistoryFileIconState extends State<HistoryFileIcon> {
  bool _fileExists = false;

  @override
  void initState() {
    super.initState();
    _checkFileAvailability();
  }

  @override
  void didUpdateWidget(covariant HistoryFileIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.filePath != widget.item.filePath) {
      _checkFileAvailability();
    }
  }

  void _checkFileAvailability() {
    _fileExists = false;
    final path = widget.item.filePath;
    if (path == null || path.isEmpty) return;
    File(path).exists().then((exists) {
      if (mounted && widget.item.filePath == path) {
        setState(() => _fileExists = exists);
      }
    }).catchError((Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = widget.item;
    final path = item.filePath;
    final fileExists = _fileExists;
    final ext = item.fileName.split('.').last.toLowerCase();

    final isImage = ['jpg', 'jpeg', 'png', 'webp', 'gif'].contains(ext);
    final isVideo = ['mp4', 'mkv', 'mov', 'avi', 'webm'].contains(ext);
    final isPdf = ext == 'pdf';

    Widget iconWidget;

    if (isImage && fileExists) {
      iconWidget = Image.file(
        File(path!),
        fit: BoxFit.cover,
        width: 44,
        height: 44,
        cacheWidth: 132,
      );
    } else if (isVideo) {
      iconWidget = Container(
        color: Colors.black.withValues(alpha: 0.3),
        child: const Center(
          child: Icon(
            Icons.play_arrow_rounded,
            color: Colors.white,
            size: 24,
          ),
        ),
      );
    } else if (isPdf) {
      iconWidget = Container(
        color: AppTokens.signalRose.withValues(alpha: 0.1),
        child: const Center(
          child: Icon(
            Icons.picture_as_pdf_outlined,
            color: AppTokens.signalRose,
            size: 22,
          ),
        ),
      );
    } else {
      final iconData = _getFileTypeIcon(item.fileName);
      Color bgTint;
      Color iconColor;

      if (['jpg', 'jpeg', 'png', 'gif', 'webp', 'heic'].contains(ext)) {
        bgTint = AppTokens.signalPurple.withValues(alpha: 0.08);
        iconColor = AppTokens.signalPurple;
      } else if (['mp4', 'mkv', 'mov', 'avi', 'webm'].contains(ext)) {
        bgTint = AppTokens.signalRose.withValues(alpha: 0.08);
        iconColor = AppTokens.signalRose;
      } else if (['mp3', 'wav', 'm4a', 'aac', 'flac'].contains(ext)) {
        bgTint = AppTokens.signalAmber.withValues(alpha: 0.08);
        iconColor = AppTokens.signalAmber;
      } else if ([
        'pdf',
        'doc',
        'docx',
        'txt',
        'csv',
        'xls',
        'xlsx',
        'ppt',
        'pptx',
        'md'
      ].contains(ext)) {
        bgTint = AppTokens.signalBlue.withValues(alpha: 0.08);
        iconColor = AppTokens.signalBlue;
      } else if (['zip', 'rar', '7z', 'tar', 'gz'].contains(ext)) {
        bgTint = AppTokens.signalAmber.withValues(alpha: 0.12);
        iconColor = AppTokens.signalAmber;
      } else if (ext == 'apk') {
        bgTint = AppTokens.signalGreen.withValues(alpha: 0.08);
        iconColor = AppTokens.signalGreen;
      } else {
        bgTint = AppTokens.mutedTextFor(context).withValues(alpha: 0.08);
        iconColor = AppTokens.mutedTextFor(context);
      }

      iconWidget = Container(
        color: bgTint,
        child: Icon(
          iconData,
          color: iconColor,
          size: 22,
        ),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Hero(
          tag: 'history_media_${item.id}',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.r12),
            child: SizedBox(
              width: 44,
              height: 44,
              child: iconWidget,
            ),
          ),
        ),
        Positioned(
          bottom: -2,
          right: -2,
          child: Container(
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              color:
                  item.isSender ? AppTokens.signalBlue : AppTokens.signalGreen,
              shape: BoxShape.circle,
              border: Border.all(
                color: theme.cardColor,
                width: 1.5,
              ),
            ),
            child: Icon(
              item.isSender
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
              color: Colors.white,
              size: 9,
            ),
          ),
        ),
      ],
    );
  }
}
