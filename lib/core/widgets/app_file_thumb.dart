import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_file_glyph.dart';

/// File thumbnail with MIME/extension fallback icon.
///
/// Props: `fileName`, optional `imageProvider`, optional local image `path`,
/// `size`, and `mimeType`. A local jpg/jpeg/png/webp/gif `path` is decoded at
/// about 3x the logical size once the file is confirmed to exist; any failure
/// falls back to the type icon.
///
/// Example:
/// ```dart
/// const AppFileThumb(fileName: 'report.pdf')
/// ```
class AppFileThumb extends StatefulWidget {
  final String fileName;
  final String? mimeType;
  final ImageProvider? imageProvider;
  final String? path;
  final double size;

  /// Existence check seam; defaults to `File(path).exists()`.
  @visibleForTesting
  final Future<bool> Function(String path)? fileExists;

  const AppFileThumb({
    super.key,
    required this.fileName,
    this.mimeType,
    this.imageProvider,
    this.path,
    this.size = 48,
    this.fileExists,
  });

  static const _imageExts = {'jpg', 'jpeg', 'png', 'webp', 'gif'};

  /// Whether [name] is an image type that can be thumbnailed from disk.
  static bool isThumbnailable(String name) =>
      _imageExts.contains(name.split('.').last.toLowerCase());

  @override
  State<AppFileThumb> createState() => _AppFileThumbState();
}

class _AppFileThumbState extends State<AppFileThumb> {
  bool _fileExists = false;

  @override
  void initState() {
    super.initState();
    _checkFile();
  }

  @override
  void didUpdateWidget(covariant AppFileThumb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path ||
        oldWidget.fileName != widget.fileName) {
      _checkFile();
    }
  }

  void _checkFile() {
    _fileExists = false;
    final path = widget.path;
    if (kIsWeb ||
        path == null ||
        path.isEmpty ||
        !AppFileThumb.isThumbnailable(widget.fileName)) {
      return;
    }
    (widget.fileExists?.call(path) ?? File(path).exists()).then((exists) {
      if (mounted &&
          widget.path == path &&
          AppFileThumb.isThumbnailable(widget.fileName) &&
          exists) {
        setState(() => _fileExists = true);
      }
    }).catchError((Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    if (widget.imageProvider != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        child: Image(
          image: widget.imageProvider!,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }

    final icon = _iconFor(widget.fileName, widget.mimeType);
    final tone = AppFileGlyph.toneOf(context, widget.fileName, widget.mimeType);
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTokens.r12),
      ),
      child: Icon(icon, color: tone, size: size * 0.5),
    );
    if (!_fileExists) return fallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTokens.r12),
      child: Image.file(
        File(widget.path!),
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: (size * 3).round(),
        errorBuilder: (_, __, ___) => fallback,
      ),
    );
  }

  IconData _iconFor(String name, String? mime) {
    final lowered = '${mime ?? ''} ${name.toLowerCase()}';
    if (lowered.contains('image') ||
        lowered.endsWith('.png') ||
        lowered.endsWith('.jpg') ||
        lowered.endsWith('.jpeg') ||
        lowered.endsWith('.webp') ||
        lowered.endsWith('.gif')) {
      return LucideIcons.image;
    }
    if (lowered.contains('video') || lowered.endsWith('.mp4')) {
      return LucideIcons.video;
    }
    if (lowered.contains('audio') || lowered.endsWith('.mp3')) {
      return LucideIcons.eighth_notes;
    }
    if (lowered.endsWith('.pdf') ||
        lowered.endsWith('.doc') ||
        lowered.endsWith('.docx')) {
      return LucideIcons.file_text;
    }
    if (lowered.endsWith('.zip') || lowered.endsWith('.rar')) {
      return LucideIcons.archive;
    }
    return LucideIcons.file;
  }
}
