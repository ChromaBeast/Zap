import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_file_glyph.dart';

/// File thumbnail with MIME/extension fallback icon.
///
/// Props: `fileName`, optional `imageProvider`, `size`, and `mimeType`.
///
/// Example:
/// ```dart
/// const AppFileThumb(fileName: 'report.pdf')
/// ```
class AppFileThumb extends StatelessWidget {
  final String fileName;
  final String? mimeType;
  final ImageProvider? imageProvider;
  final double size;

  const AppFileThumb({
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
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        child: Image(
          image: imageProvider!,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }

    final icon = _iconFor(fileName, mimeType);
    final tone = AppFileGlyph.toneOf(context, fileName, mimeType);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTokens.r12),
      ),
      child: Icon(icon, color: tone, size: size * 0.5),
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
