import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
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
    final speedText = (speed != null && speed > 0)
        ? (speed >= 1024 * 1024
            ? '${(speed / 1024 / 1024).toStringAsFixed(1)} MB/s'
            : '${(speed / 1024).toStringAsFixed(0)} KB/s')
        : '';
    final progressLabel = '${(transfer.progress * 100).toInt()}%';

    final child = AnimatedContainer(
      duration: AppMotion.normal,
      curve: AppMotion.ease,
      decoration: BoxDecoration(
        color: _flashing
            ? AppTokens.signalGreen.withValues(alpha: 0.30)
            : AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r16),
      ),
      child: AppCard(
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AppFileGlyph(
                  fileName: transfer.fileName,
                  size: 44,
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transfer.fileName,
                        style: AppTokens.titleMd.copyWith(
                          color: AppTokens.textFor(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppTokens.space4),
                      Text(
                        transfer.targetLabel ?? AppCopy.text('ui14515e31'),
                        style: AppTokens.bodyMd.copyWith(
                          color: AppTokens.mutedTextFor(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppTokens.space12),
                AppProgressRing(
                  value: transfer.progress,
                  size: 36,
                  color: _flashing
                      ? AppTokens.signalGreen
                      : Theme.of(context).colorScheme.primary,
                  child: Text(
                    progressLabel,
                    style: AppTokens.label.copyWith(
                      fontSize: 9,
                      color: AppTokens.textFor(context),
                      fontFeatures: AppTokens.tabularNums,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space12),
            Row(
              children: [
                Expanded(
                  child: AppProgressBar(
                    value: transfer.progress,
                    color: _flashing
                        ? AppTokens.signalGreen
                        : Theme.of(context).colorScheme.primary,
                    height: 6,
                  ),
                ),
                if (speedText.isNotEmpty) ...[
                  const SizedBox(width: AppTokens.space12),
                  Text(
                    speedText,
                    style: AppTokens.label.copyWith(
                      color: AppTokens.mutedTextFor(context),
                      fontFeatures: AppTokens.tabularNums,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );

    return AnimatedSize(
      duration: AppMotion.normal,
      curve: AppMotion.ease,
      child: _collapsing ? const SizedBox.shrink() : child,
    );
  }
}
