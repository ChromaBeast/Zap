part of 'transfer_progress_item.dart';

Widget _buildTransferProgressContent({
  required BuildContext context,
  required ActiveTransfer transfer,
}) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final progress = transfer.progress;
  final status = transfer.status;
  final phase = transfer.phase;
  final hasAction = transfer.actionLabel != null && transfer.action != null;
  final hasSecondaryAction =
      transfer.secondaryActionLabel != null && transfer.secondaryAction != null;
  final isTerminal =
      phase.isTerminal || TransferStringUtils.isTerminalStatus(status);
  final showIndeterminate = progress <= 0.0 &&
      !isTerminal &&
      (phase == TransferUiPhase.preparing ||
          phase == TransferUiPhase.waiting ||
          phase == TransferUiPhase.transferring ||
          status.toLowerCase().contains('notifying') ||
          status.toLowerCase().contains('queued'));

  final barColor =
      transfer.isDownload ? AppTheme.accentTeal : AppTheme.primaryColor;
  final secondaryText = scheme.onSurface.withValues(alpha: 0.66);
  final tertiaryText = scheme.onSurface.withValues(alpha: 0.46);
  final subtleSurface = scheme.surfaceContainerHighest.withValues(alpha: 0.32);
  final icon = transfer.isDownload
      ? Icons.file_download_rounded
      : Icons.file_upload_rounded;
  final progressPercent = (progress * 100).clamp(0, 100).toInt();
  final progressLabel = progress >= 1.0
      ? 'Done'
      : showIndeterminate
          ? 'Live'
          : '$progressPercent%';
  final statusLabel = _buildTransferStatusLabel(transfer);
  final liveMetricLabel = _buildTransferLiveMetricLabel(transfer);
  final trustLabel = _buildTransferTrustLabel(transfer);
  final etaConfidenceLabel = _buildEtaConfidenceLabel(transfer);
  final recovery = _deriveFallbackRecoveryAction(transfer);
  final footer = _buildTransferProgressFooter(
    theme: theme,
    detail: transfer.detail,
    tertiaryText: tertiaryText,
    hasAction: hasAction,
    action: transfer.action,
    actionLabel: transfer.actionLabel,
    hasSecondaryAction: hasSecondaryAction,
    secondaryAction: transfer.secondaryAction,
    secondaryActionLabel: transfer.secondaryActionLabel,
    accent: barColor,
    fallbackActionLabel: recovery.primaryLabel,
    fallbackAction: recovery.primaryAction,
    fallbackSecondaryActionLabel: recovery.secondaryLabel,
    fallbackSecondaryAction: recovery.secondaryAction,
  );

  return ZapCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildTransferPill(
              theme: theme,
              label: transfer.isDownload ? 'Receiving' : 'Sending',
              color: barColor,
              backgroundColor: barColor.withValues(alpha: 0.1),
            ),
            const Spacer(),
            _buildTransferPill(
              theme: theme,
              label: trustLabel,
              color: tertiaryText,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: subtleSurface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: barColor, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transfer.fileName,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    liveMetricLabel ?? statusLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: secondaryText,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _buildTransferPill(
              theme: theme,
              label: etaConfidenceLabel == null
                  ? progressLabel
                  : '$progressLabel | ETA $etaConfidenceLabel',
              color: barColor,
              backgroundColor: barColor.withValues(alpha: 0.1),
              textStyle: theme.textTheme.labelMedium,
            ),
          ],
        ),
        const SizedBox(height: 14),
        _TransferTheater(
          transfer: transfer,
          color: barColor,
          indeterminate: showIndeterminate,
        ),
        const SizedBox(height: 12),
        _TransferMetricsGrid(
          transfer: transfer,
          progressLabel: progressLabel,
          trustLabel: trustLabel,
          routeLabel: _buildTransferRouteLabel(transfer),
          color: barColor,
        ),
        if (footer != null) footer,
      ],
    ),
  );
}

class _TransferTheater extends StatefulWidget {
  const _TransferTheater({
    required this.transfer,
    required this.color,
    required this.indeterminate,
  });

  final ActiveTransfer transfer;
  final Color color;
  final bool indeterminate;

  @override
  State<_TransferTheater> createState() => _TransferTheaterState();
}

class _TransferTheaterState extends State<_TransferTheater>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: ZapMotion.transferDuration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.indeterminate
        ? _controller.value
        : widget.transfer.progress.clamp(0.0, 1.0);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Container(
          height: 94,
          decoration: BoxDecoration(
            color: widget.color.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(ZapTokens.r16),
            border: Border.all(color: widget.color.withValues(alpha: 0.14)),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _TransferPathPainter(
                    progress: progress,
                    particlePhase: _controller.value,
                    color: widget.color,
                  ),
                ),
              ),
              Positioned(
                left: 16,
                child: _Endpoint(
                  label: widget.transfer.isDownload ? 'Sender' : 'You',
                  icon: Icons.phone_iphone_rounded,
                  color: widget.color,
                ),
              ),
              Positioned(
                right: 16,
                child: _Endpoint(
                  label: widget.transfer.targetLabel ?? 'Receiver',
                  icon: Icons.devices_rounded,
                  color: widget.color,
                ),
              ),
              Positioned(
                left: 74 + progress * 126,
                child: Transform.scale(
                  scale:
                      0.92 + math.sin(_controller.value * math.pi * 2) * 0.04,
                  child: ZapFileGlyph(
                    mimeType: widget.transfer.fileName.contains('.')
                        ? 'image/${widget.transfer.fileName.split('.').last}'
                        : null,
                    size: 42,
                    glow: true,
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 12,
                child: ZapProgressRing(
                  value: widget.transfer.progress,
                  size: 38,
                  color: widget.color,
                  child: Text(
                    '${(widget.transfer.progress * 100).clamp(0, 100).toInt()}',
                    style: ZapTokens.label.copyWith(
                      fontSize: 9,
                      color: ZapTokens.textFor(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Endpoint extends StatelessWidget {
  const _Endpoint({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
            boxShadow: ZapTokens.glow(color, 16),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 64,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: ZapTokens.label.copyWith(
              color: ZapTokens.mutedTextFor(context),
              fontSize: 9,
            ),
          ),
        ),
      ],
    );
  }
}

class _TransferPathPainter extends CustomPainter {
  const _TransferPathPainter({
    required this.progress,
    required this.particlePhase,
    required this.color,
  });

  final double progress;
  final double particlePhase;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final start = Offset(64, y);
    final end = Offset(size.width - 64, y);
    final pathPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.18);
    canvas.drawLine(start, end, pathPaint);
    pathPaint.color = color.withValues(alpha: 0.64);
    canvas.drawLine(start, Offset.lerp(start, end, progress)!, pathPaint);

    final particlePaint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 6; i++) {
      final phase = (particlePhase + i / 6) % 1;
      final x = start.dx + (end.dx - start.dx) * phase;
      particlePaint.color = color.withValues(alpha: (1 - phase) * 0.36);
      canvas.drawCircle(
          Offset(x, y - 10 + math.sin(phase * math.pi) * 6), 3, particlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TransferPathPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.particlePhase != particlePhase ||
      oldDelegate.color != color;
}

class _TransferMetricsGrid extends StatelessWidget {
  const _TransferMetricsGrid({
    required this.transfer,
    required this.progressLabel,
    required this.trustLabel,
    required this.routeLabel,
    required this.color,
  });

  final ActiveTransfer transfer;
  final String progressLabel;
  final String trustLabel;
  final String routeLabel;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final speed = transfer.currentSpeedBps ?? transfer.averageSpeedBps;
    final transferred = transfer.transferredBytes;
    final total = transfer.totalBytes;
    final remaining = total == null || transferred == null
        ? null
        : (total - transferred).clamp(0, total).toInt();
    final metrics = [
      ('Progress', progressLabel),
      (
        'Speed',
        speed == null || speed <= 0
            ? '--'
            : TransferProgressFormatting.speed(speed)
      ),
      (
        'ETA',
        transfer.etaRemaining == null
            ? '--'
            : TransferProgressFormatting.eta(transfer.etaRemaining!.inSeconds)
      ),
      ('Transferred', transferred == null ? '--' : _formatBytes(transferred)),
      ('Remaining', remaining == null ? '--' : _formatBytes(remaining)),
      ('Route', routeLabel),
      ('Verification', trustLabel),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final metric in metrics)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(ZapTokens.r12),
            ),
            child: Text(
              '${metric.$1}: ${metric.$2}',
              style: ZapTokens.label.copyWith(
                color: ZapTokens.textFor(context),
              ),
            ),
          ),
      ],
    );
  }
}

String _buildTransferRouteLabel(ActiveTransfer transfer) {
  final detail = (transfer.detail ?? transfer.status).toLowerCase();
  if (detail.contains('lan')) return 'LAN Direct';
  if (detail.contains('nearby') || detail.contains('local')) return 'Nearby';
  if (detail.contains('friend')) return 'Friend Relay';
  if (detail.contains('remote') || detail.contains('web')) return 'Remote';
  return transfer.isDownload ? 'Incoming' : 'Direct';
}

String _formatBytes(int bytes) {
  final abs = bytes.abs();
  if (abs >= 1024 * 1024 * 1024) {
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
  if (abs >= 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  if (abs >= 1024) {
    return '${(bytes / 1024).toStringAsFixed(0)} KB';
  }
  return '$bytes B';
}

String _buildTransferStatusLabel(ActiveTransfer transfer) {
  final baseStatus = '${transfer.phase.label} - ${transfer.phase.nextStepHint}';
  final supplementalStatus = <String>[
    if (transfer.status.trim().isNotEmpty &&
        transfer.status.trim().toLowerCase() !=
            transfer.phase.label.toLowerCase())
      transfer.status.trim(),
    if ((transfer.targetLabel ?? '').isNotEmpty) transfer.targetLabel!,
    if (transfer.batchCount != null && transfer.batchCount! > 1)
      'Item ${transfer.batchIndex ?? 1} of ${transfer.batchCount}',
    if (transfer.queuePosition != null && transfer.queuePosition! > 0)
      'Queue position ${transfer.queuePosition}',
    if (transfer.etaRemaining != null && !transfer.etaRemaining!.isNegative)
      _formatTransferEta(transfer.etaRemaining!),
  ].join('  |  ');

  if (supplementalStatus.isEmpty) {
    return baseStatus;
  }
  return '$baseStatus  |  $supplementalStatus';
}

String? _buildTransferLiveMetricLabel(ActiveTransfer transfer) {
  final speed = transfer.currentSpeedBps ?? transfer.averageSpeedBps;
  if (speed == null || speed <= 0) return null;
  final direction = transfer.isDownload ? '↓' : '↑';
  final showDiagnostics =
      Zap.maybeFind<ThemeSettingsState>()?.showDeveloperDiagnostics ?? false;
  final parts = <String>[
    '$direction ${TransferProgressFormatting.speed(speed)}',
    if (transfer.rttMs != null && showDiagnostics) 'RTT ${transfer.rttMs} ms',
    if (transfer.etaRemaining != null && !transfer.etaRemaining!.isNegative)
      TransferProgressFormatting.eta(transfer.etaRemaining!.inSeconds),
  ];
  return parts.join('  •  ');
}

Widget _buildTransferPill({
  required ThemeData theme,
  required String label,
  required Color color,
  required Color backgroundColor,
  TextStyle? textStyle,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      label,
      style: (textStyle ?? theme.textTheme.labelSmall)?.copyWith(
        color: color,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}
