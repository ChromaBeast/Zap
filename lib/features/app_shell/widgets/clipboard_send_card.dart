import 'package:zap/l10n/app_copy.dart';
import 'package:zap/features/transfers/shared/widgets/text_share_composer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

class ClipboardSendCard extends StatelessWidget {
  const ClipboardSendCard({
    super.key,
    required this.text,
    required this.onDismiss,
  });

  final String text;
  final VoidCallback onDismiss;

  bool get _isUrl => text.startsWith('http://') || text.startsWith('https://');

  Future<void> _handleSend(BuildContext context) async {
    await TextShareComposer.show(context, initialText: text);
    onDismiss();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Lighter opacity than FirstTransferCard (0.45/0.65) â signals transience.
    return AppGlassCard(
      blur: 14,
      opacity: isDark ? 0.28 : 0.45,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Dashed accent line â visual cue that this is a suggestion, not a
          // persistent card.
          _DashedAccentLine(),
          const SizedBox(height: AppTokens.space12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppTokens.signalBlue
                      .withValues(alpha: isDark ? 0.15 : 0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _isUrl ? LucideIcons.link : LucideIcons.clipboard_paste,
                  color: AppTokens.signalBlue,
                  size: 18,
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isUrl
                          ? AppCopy.text('uicc810ae4')
                          : AppCopy.text('ui27e1123'),
                      style: AppTokens.titleMd.copyWith(
                        color: AppTokens.textFor(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppTokens.space4),
                    Text(
                      text.trim(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTokens.bodyMd.copyWith(
                        color: AppTokens.mutedTextFor(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTokens.space8),
              AppIconButton(
                icon: LucideIcons.x,
                color: AppTokens.mutedTextFor(context),
                iconSize: 18,
                size: 28,
                onTap: onDismiss,
                tooltip: AppCopy.text('ui265915f3'),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space12),
          Row(
            children: [
              Icon(
                LucideIcons.timer,
                size: 11,
                color: AppTokens.tertiaryTextFor(context),
              ),
              const SizedBox(width: 4),
              Text(
                AppCopy.text('ui4b0fd830'),
                style: AppTokens.label.copyWith(
                  color: AppTokens.tertiaryTextFor(context),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space12),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: AppCopy.text('uib057c8ee'),
                  icon: LucideIcons.send,
                  onTap: () => _handleSend(context),
                  size: AppButtonSize.sm,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A short dashed horizontal line in brand cyan â marks this card as a
/// transient suggestion rather than a structural onboarding element.
class _DashedAccentLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 2,
      child: CustomPaint(
        painter:
            _DashPainter(color: AppTokens.signalBlue.withValues(alpha: 0.35)),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  final Color color;
  _DashPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    double x = 0;
    const dashWidth = 6.0;
    const dashGap = 4.0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dashWidth, 0), paint);
      x += dashWidth + dashGap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter old) => old.color != color;
}
