import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/zap_tokens.dart';

/// File thumbnail with MIME/extension fallback icon.
///
/// Props: `fileName`, optional `imageProvider`, `size`, and `mimeType`.
///
/// Example:
/// ```dart
/// const ZapFileThumb(fileName: 'report.pdf')
/// ```
class ZapFileThumb extends StatelessWidget {
  final String fileName;
  final String? mimeType;
  final ImageProvider? imageProvider;
  final double size;

  const ZapFileThumb({
    super.key,
    required this.fileName,
    this.mimeType,
    this.imageProvider,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    if (imageProvider != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(ZapTokens.radiusMd),
        child: Image(
          image: imageProvider!,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }

    final icon = _iconFor(fileName, mimeType);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: ZapTokens.signalBlue.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(ZapTokens.radiusMd),
        border: Border.all(
          color: ZapTokens.signalBlue.withValues(alpha: 0.22),
        ),
        boxShadow: ZapTokens.glow(ZapTokens.signalBlue, 12),
      ),
      child: Icon(icon, color: ZapTokens.signalBlue, size: size * 0.45),
    );
  }

  IconData _iconFor(String name, String? mime) {
    final lowered = '${mime ?? ''} ${name.toLowerCase()}';
    if (lowered.contains('image') ||
        lowered.endsWith('.png') ||
        lowered.endsWith('.jpg') ||
        lowered.endsWith('.jpeg') ||
        lowered.endsWith('.webp')) {
      return LucideIcons.image;
    }
    if (lowered.contains('video') || lowered.endsWith('.mp4')) {
      return LucideIcons.video;
    }
    if (lowered.contains('audio') || lowered.endsWith('.mp3')) {
      return LucideIcons.music;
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
