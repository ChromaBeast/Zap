import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class ZapFileGlyph extends StatelessWidget {
  final String? mimeType;
  final double size;
  final bool glow;

  const ZapFileGlyph({
    super.key,
    this.mimeType,
    this.size = 40,
    this.glow = true,
  });

  @override
  Widget build(BuildContext context) {
    final type = (mimeType ?? '').toLowerCase();
    final (icon, color) = type.startsWith('image/')
        ? (LucideIcons.image, ZapTokens.signalPurple)
        : type.startsWith('video/')
            ? (LucideIcons.video, ZapTokens.signalAmber)
            : type.startsWith('audio/')
                ? (LucideIcons.music, ZapTokens.signalGreen)
                : type.contains('pdf') || type.contains('document')
                    ? (LucideIcons.file_text, ZapTokens.signalBlue)
                    : (LucideIcons.file, ZapTokens.signalBlue);

    return Semantics(
      label: 'File type',
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: glow ? ZapTokens.glow(color, size * 0.48) : null,
        ),
        child: Icon(icon, color: color, size: size * 0.62),
      ),
    );
  }
}
