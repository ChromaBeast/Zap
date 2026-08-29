part of 'transfer_progress_item.dart';

/// Enlarged, beautifully framed file icon container for transfer progress rows.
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
        color: accentColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTokens.r12),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.24),
          width: 1.2,
        ),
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
