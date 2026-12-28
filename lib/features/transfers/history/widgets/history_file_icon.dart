import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/features/transfers/history/widgets/bounded_file_image.dart';
import 'package:zap/features/transfers/shared/widgets/common/home_icon_tile.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/database/database.dart';

IconData historyFileTypeIcon(String fileName) {
  final ext = fileName.split('.').last.toLowerCase();
  if (historyFileCategory(ext) == HistoryFileKind.image) {
    return LucideIcons.image;
  }
  return switch (historyFileCategory(ext)) {
    HistoryFileKind.video => LucideIcons.video,
    HistoryFileKind.audio => LucideIcons.eighth_notes,
    HistoryFileKind.archive => LucideIcons.archive,
    HistoryFileKind.document => LucideIcons.file_text,
    _ => ext == 'apk' ? LucideIcons.smartphone : LucideIcons.file,
  };
}

enum HistoryFileKind { image, video, audio, document, archive, other }

HistoryFileKind historyFileCategory(String ext) {
  if (const {'jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp', 'heic'}
      .contains(ext)) {
    return HistoryFileKind.image;
  }
  if (const {'mp4', 'mkv', 'mov', 'avi', 'webm'}.contains(ext)) {
    return HistoryFileKind.video;
  }
  if (const {'mp3', 'wav', 'm4a', 'aac', 'flac'}.contains(ext)) {
    return HistoryFileKind.audio;
  }
  if (const {'zip', 'rar', '7z', 'tar', 'gz'}.contains(ext)) {
    return HistoryFileKind.archive;
  }
  if (const {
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
  }.contains(ext)) {
    return HistoryFileKind.document;
  }
  return HistoryFileKind.other;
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
    final item = widget.item;
    final path = item.filePath;
    final fileExists = _fileExists;
    final ext = item.fileName.split('.').last.toLowerCase();

    final isImage = ['jpg', 'jpeg', 'png', 'webp', 'gif'].contains(ext);

    final (fg, bg) = historyFileTone(context);
    final typeIcon = Container(
      color: bg,
      alignment: Alignment.center,
      child: Icon(historyFileTypeIcon(item.fileName), color: fg, size: 22),
    );
    final iconWidget = isImage && fileExists
        ? Image(
            // Both sides are bounded, so a very long picture stays small too.
            image: ResizeImage(
              BoundedFileImage(File(path!)),
              width: 200,
              height: 200,
              policy: ResizeImagePolicy.fit,
            ),
            fit: BoxFit.cover,
            width: 44,
            height: 44,
            errorBuilder: (_, __, ___) => typeIcon,
          )
        : typeIcon;

    // Direction is already in the subtitle ("Sent to" / "Received from").
    return Hero(
      tag: 'history_media_${item.id}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTokens.r12),
        child: SizedBox(width: 44, height: 44, child: iconWidget),
      ),
    );
  }
}

/// Every file type shares one neutral tile: the glyph already says the type,
/// so colour stays free for the accent and for status.
(Color, Color) historyFileTone(BuildContext context) =>
    (
      HomeToneColors.foreground(context, HomeTone.neutral),
      HomeToneColors.tint(context, HomeTone.neutral),
    );
