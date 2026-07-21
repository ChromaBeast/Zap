import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:path/path.dart' as p;
import 'package:file_picker/file_picker.dart' show PlatformFile;
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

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
    final workflow = Zap.maybeFind<RemoteShareWorkflow>(
      from: 'ClipboardSendCard._handleSend',
    );
    if (workflow == null) {
      AppToast.error('Could not find transfer workflow');
      return;
    }

    try {
      final tempDir = Directory.systemTemp;
      final fileName = _isUrl ? 'clipboard_link.txt' : 'clipboard_note.txt';
      final tempFile = File(p.join(tempDir.path, fileName));
      await tempFile.writeAsString(text);

      final platformFile = PlatformFile(
        name: p.basename(tempFile.path),
        size: await tempFile.length(),
        path: tempFile.path,
      );
      final shareableFile = ShareableFile.fromPlatformFile(platformFile);

      workflow.selectedFiles
        ..clear()
        ..add(shareableFile);

      await workflow.beginUnifiedSendFlow();
      onDismiss();
    } catch (e) {
      AppToast.error('Failed to prepare clipboard content', detail: e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Lighter opacity than FirstTransferCard (0.45/0.65) — signals transience.
    return AppGlassCard(
      blur: 14,
      opacity: isDark ? 0.28 : 0.45,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Dashed accent line — visual cue that this is a suggestion, not a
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
                  color: AppTokens.signalBlue.withValues(alpha: isDark ? 0.15 : 0.08),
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
                      _isUrl ? 'Share Copied Link' : 'Share Copied Text',
                      style: AppTokens.titleMd.copyWith(
                        color: AppTokens.textFor(context),
                        fontWeight: FontWeight.w800,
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
              IconButton(
                icon: Icon(
                  LucideIcons.x,
                  color: AppTokens.mutedTextFor(context),
                  size: 18,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: onDismiss,
                tooltip: 'Dismiss',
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
                'Tap × to dismiss',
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
                  label: 'Send to Device',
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

/// A short dashed horizontal line in brand cyan — marks this card as a
/// transient suggestion rather than a structural onboarding element.
class _DashedAccentLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 2,
      child: CustomPaint(
        painter: _DashPainter(color: AppTokens.signalBlue.withValues(alpha: 0.35)),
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
