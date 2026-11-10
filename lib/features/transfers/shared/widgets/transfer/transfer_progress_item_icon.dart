part of 'transfer_progress_item.dart';

/// Tinted rounded-square file icon tile for transfer progress rows.
class _TransferProgressItemIcon extends StatelessWidget {
  const _TransferProgressItemIcon({
    required this.fileName,
    required this.accentColor,
    this.size = 46.0,
  });

  final String fileName;
  final Color accentColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accentColor.withValues(
            alpha: AppTokens.isDark(context) ? 0.16 : 0.12),
        borderRadius: BorderRadius.circular(AppTokens.r12),
      ),
      alignment: Alignment.center,
      child: AppFileGlyph(
        fileName: fileName,
        size: size * 0.56,
        glow: false,
      ),
    );
  }
}
