import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';

class AppFileGlyph extends StatelessWidget {
  final String? mimeType;
  final double size;
  final bool glow;

  const AppFileGlyph({
    super.key,
    this.mimeType,
    this.size = 40,
    this.glow = true,
  });

  @override
  Widget build(BuildContext context) {
    final type = (mimeType ?? '').toLowerCase();
    final (icon, color) = type.startsWith('image/')
        ? (LucideIcons.image, AppTokens.signalPurple)
        : type.startsWith('video/')
            ? (LucideIcons.video, AppTokens.signalAmber)
            : type.startsWith('audio/')
                ? (LucideIcons.music, AppTokens.signalGreen)
                : type.contains('pdf') || type.contains('document')
                    ? (LucideIcons.file_text, AppTokens.signalBlue)
                    : (LucideIcons.file, AppTokens.signalBlue);

    return Semantics(
      label: 'File type',
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: glow ? AppTokens.glow(color, size * 0.48) : null,
        ),
        child: Icon(icon, color: color, size: size * 0.62),
      ),
    );
  }
}
