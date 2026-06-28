import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';

class ActiveTransferItem extends StatefulWidget {
  final ActiveTransfer transfer;

  const ActiveTransferItem({
    super.key,
    required this.transfer,
  });

  @override
  State<ActiveTransferItem> createState() => _ActiveTransferItemState();
}

class _ActiveTransferItemState extends State<ActiveTransferItem>
    with SingleTickerProviderStateMixin {
  late double _lastProgress;
  bool _flashing = false;
  bool _collapsing = false;

  @override
  void initState() {
    super.initState();
    _lastProgress = widget.transfer.progress;
  }

  @override
  void didUpdateWidget(covariant ActiveTransferItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    final currentProgress = widget.transfer.progress;
    final completed = currentProgress >= 1.0 ||
        TransferStringUtils.isTerminalStatus(widget.transfer.status);

    if (completed && _lastProgress < 1.0 && !_flashing && !_collapsing) {
      _triggerCompletionSequence();
    }
    _lastProgress = currentProgress;
  }

  void _triggerCompletionSequence() {
    setState(() {
      _flashing = true;
    });
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() {
          _flashing = false;
          _collapsing = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final transfer = widget.transfer;
    final speed = transfer.currentSpeedBps ?? transfer.averageSpeedBps;
    final speedText = speed != null && speed > 0
        ? '${(speed / 1024 / 1024).toStringAsFixed(1)} MB/s'
        : '0.0 MB/s';
    final progressLabel = '${(transfer.progress * 100).toInt()}%';

    final child = AnimatedContainer(
      duration: ZapMotion.normal,
      curve: ZapMotion.ease,
      decoration: BoxDecoration(
        color: _flashing
            ? ZapTokens.signalGreen.withValues(alpha: 0.30)
            : ZapTokens.cardFor(context),
        borderRadius: BorderRadius.circular(ZapTokens.r16),
      ),
      child: ZapCard(
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ZapFileGlyph(
                  mimeType: transfer.fileName.contains('.')
                      ? 'image/${transfer.fileName.split('.').last}'
                      : null,
                  size: 40,
                ),
                const SizedBox(width: ZapTokens.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transfer.fileName,
                        style: ZapTokens.titleMd.copyWith(
                          color: ZapTokens.textFor(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: ZapTokens.space4),
                      Text(
                        transfer.targetLabel ?? 'Unknown device',
                        style: ZapTokens.bodyMd.copyWith(
                          color: ZapTokens.mutedTextFor(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: ZapTokens.space12),
                ZapProgressRing(
                  value: transfer.progress,
                  size: 36,
                  color: _flashing ? ZapTokens.signalGreen : Theme.of(context).colorScheme.primary,
                  child: Text(
                    progressLabel,
                    style: ZapTokens.label.copyWith(
                      fontSize: 9,
                      color: ZapTokens.textFor(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: ZapTokens.space12),
            Row(
              children: [
                Expanded(
                  child: ZapProgressBar(
                    value: transfer.progress,
                    color: _flashing ? ZapTokens.signalGreen : Theme.of(context).colorScheme.primary,
                    height: 6,
                  ),
                ),
                const SizedBox(width: ZapTokens.space12),
                Text(
                  speedText,
                  style: ZapTokens.label.copyWith(
                    color: ZapTokens.mutedTextFor(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return AnimatedSize(
      duration: ZapMotion.normal,
      curve: ZapMotion.ease,
      child: _collapsing ? const SizedBox.shrink() : child,
    );
  }
}
