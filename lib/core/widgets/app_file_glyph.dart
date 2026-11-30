import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';

class AppFileGlyph extends StatelessWidget {
  final String? fileName;
  final String? mimeType;
  final double size;

  /// Kept for API compatibility; the redesign draws no halos.
  final bool glow;

  /// Draws the glyph on a radius-12 tone-tint tile (redesign icon tile).
  final bool tile;

  const AppFileGlyph({
    super.key,
    this.fileName,
    this.mimeType,
    this.size = 40,
    this.glow = true,
    this.tile = false,
  });

  /// AA-safe tone for [color] on the current brightness.
  static Color toneFor(BuildContext context, Color color) {
    if (AppTokens.isDark(context)) return color;
    if (color == AppTokens.signalPurple) return AppTokens.friendStrong;
    if (color == AppTokens.signalAmber) return AppTokens.warningStrong;
    if (color == AppTokens.signalGreen) return AppTokens.successStrong;
    if (color == AppTokens.tealSignal) return AppTokens.nearbyStrong;
    return AppTokens.primaryDark;
  }

  static Color toneOf(BuildContext context, String? name, String? mime) =>
      toneFor(context, _resolveGlyph(name, mime).$2);

  @override
  Widget build(BuildContext context) {
    final (icon, raw) = _resolveGlyph(fileName, mimeType);
    final color = toneFor(context, raw);

    return Semantics(
      label: AppCopy.text('uia0fee571'),
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: tile
            ? BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppTokens.r12),
              )
            : null,
        child: Icon(icon, color: color, size: size * (tile ? 0.5 : 0.62)),
      ),
    );
  }

  static (IconData, Color) _resolveGlyph(String? name, String? mime) {
    final combined = '${mime ?? ''} ${(name ?? '').toLowerCase()}'.trim();
    if (combined.isEmpty) {
      return (LucideIcons.file, AppTokens.signalBlue);
    }

    if (combined.startsWith('image/') ||
        _hasExt(combined, const [
          '.png',
          '.jpg',
          '.jpeg',
          '.gif',
          '.webp',
          '.svg',
          '.heic',
          '.avif',
          '.bmp'
        ])) {
      return (LucideIcons.image, AppTokens.signalPurple);
    }
    if (combined.startsWith('video/') ||
        _hasExt(combined, const [
          '.mp4',
          '.mkv',
          '.mov',
          '.avi',
          '.webm',
          '.flv',
          '.wmv',
          '.m4v'
        ])) {
      return (LucideIcons.video, AppTokens.signalBlue);
    }
    if (combined.startsWith('audio/') ||
        _hasExt(combined, const [
          '.mp3',
          '.wav',
          '.flac',
          '.aac',
          '.m4a',
          '.ogg',
          '.opus',
          '.wma'
        ])) {
      return (LucideIcons.eighth_notes, AppTokens.signalGreen);
    }
    if (combined.contains('pdf') || _hasExt(combined, const ['.pdf'])) {
      return (LucideIcons.file_text, AppTokens.tealSignal);
    }
    if (_hasExt(combined, const ['.xls', '.xlsx', '.csv', '.numbers'])) {
      return (LucideIcons.file_spreadsheet, AppTokens.signalGreen);
    }
    if (_hasExt(combined,
        const ['.zip', '.rar', '.7z', '.tar', '.gz', '.bz2', '.xz', '.iso'])) {
      return (LucideIcons.archive, AppTokens.signalAmber);
    }
    if (_hasExt(combined, const [
      '.dart',
      '.js',
      '.ts',
      '.html',
      '.css',
      '.json',
      '.xml',
      '.py',
      '.java',
      '.cpp',
      '.rs',
      '.go'
    ])) {
      return (LucideIcons.file_code, AppTokens.signalPurple);
    }
    if (_hasExt(
        combined, const ['.apk', '.exe', '.dmg', '.deb', '.msi', '.pkg'])) {
      return (LucideIcons.box, AppTokens.signalPurple);
    }
    if (combined.contains('document') ||
        combined.contains('text') ||
        _hasExt(combined, const ['.doc', '.docx', '.txt', '.rtf', '.md'])) {
      return (LucideIcons.file_text, AppTokens.tealSignal);
    }

    return (LucideIcons.file, AppTokens.signalBlue);
  }

  static bool _hasExt(String value, List<String> extensions) {
    for (final ext in extensions) {
      if (value.endsWith(ext) || value.contains('$ext ')) return true;
    }
    return false;
  }
}
