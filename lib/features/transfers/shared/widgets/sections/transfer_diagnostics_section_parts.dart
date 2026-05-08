part of 'transfer_diagnostics_section.dart';

class _TransferDiagnosticRow extends StatelessWidget {
  const _TransferDiagnosticRow({
    required this.transfer,
    required this.runtimeOwner,
    required this.progressService,
  });

  final ActiveTransfer transfer;
  final String? runtimeOwner;
  final TransferProgressService progressService;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          transfer.isDownload ? Icons.south_west : Icons.north_east,
          size: 16,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: runtimeOwner == null
              ? _TransferDiagnosticText(
                  transfer: transfer,
                  detailText: transfer.detail ?? transfer.status,
                )
              : _RuntimeDiagnosticText(
                  transfer: transfer,
                  runtimeOwner: runtimeOwner!,
                  progressService: progressService,
                ),
        ),
      ],
    );
  }
}

class _RuntimeDiagnosticText extends StatefulWidget {
  const _RuntimeDiagnosticText({
    required this.transfer,
    required this.runtimeOwner,
    required this.progressService,
  });

  final ActiveTransfer transfer;
  final String runtimeOwner;
  final TransferProgressService progressService;

  @override
  State<_RuntimeDiagnosticText> createState() => _RuntimeDiagnosticTextState();
}

class _RuntimeDiagnosticTextState extends State<_RuntimeDiagnosticText> {
  TransferProgressWatchHandle? _handle;
  TransferRuntimeSnapshot? _snapshot;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  @override
  void didUpdateWidget(covariant _RuntimeDiagnosticText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.transfer.id != widget.transfer.id ||
        oldWidget.runtimeOwner != widget.runtimeOwner) {
      unawaited(_handle?.cancel() ?? Future<void>.value());
      _snapshot = null;
      _subscribe();
    }
  }

  @override
  void dispose() {
    unawaited(_handle?.cancel() ?? Future<void>.value());
    super.dispose();
  }

  void _subscribe() {
    _handle = widget.progressService.watchRuntime(
      senderUid: widget.runtimeOwner,
      transferId: widget.transfer.id,
      onSnapshot: (snapshot) {
        if (!mounted) return;
        setState(() {
          _snapshot = snapshot;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return _TransferDiagnosticText(
      transfer: widget.transfer,
      detailText: _snapshot == null
          ? widget.transfer.detail ?? widget.transfer.status
          : _detailForSnapshot(_snapshot!),
    );
  }
}

class _TransferDiagnosticText extends StatelessWidget {
  const _TransferDiagnosticText({
    required this.transfer,
    required this.detailText,
  });

  final ActiveTransfer transfer;
  final String detailText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          transfer.fileName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          detailText,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
            height: 1.3,
          ),
        ),
        if (transfer.targetLabel != null &&
            transfer.targetLabel!.trim().isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            transfer.targetLabel!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.54),
            ),
          ),
        ],
      ],
    );
  }
}

String? _runtimeOwnerForTransfer({
  required ActiveTransfer transfer,
  required RemoteShareWorkflow remoteController,
  required FriendShareWorkflow friendController,
}) {
  return remoteController.runtimeOwnerForTransfer(transfer.id) ??
      friendController.runtimeOwnerForTransfer(transfer.id);
}

String _detailForSnapshot(TransferRuntimeSnapshot snapshot) {
  final parts = <String>[];
  final routeLabel = transferConnectionSubtypeLabel(snapshot.connectionSubtype);
  if (routeLabel != null) {
    parts.add('Route: $routeLabel');
  }
  if (snapshot.fallbackUsed) {
    parts.add('Fallback used');
  }
  if (snapshot.fallbackChain.isNotEmpty) {
    parts.add('Plan ${snapshot.fallbackChain.join(' > ')}');
  }
  if (snapshot.setupLatencyMs != null) {
    parts.add('Setup ${snapshot.setupLatencyMs} ms');
  }
  if (snapshot.routePlanLatencyMs != null) {
    parts.add('Plan ${snapshot.routePlanLatencyMs} ms');
  }
  if (snapshot.handshakeLatencyMs != null) {
    parts.add('Handshake ${snapshot.handshakeLatencyMs} ms');
  }
  if (snapshot.transferStartLatencyMs != null) {
    parts.add('Start ${snapshot.transferStartLatencyMs} ms');
  }
  if (snapshot.averageThroughputKbps != null) {
    parts.add('${snapshot.averageThroughputKbps!.toStringAsFixed(0)} KB/s');
  }
  if (snapshot.peakThroughputKbps != null) {
    parts.add('Peak ${snapshot.peakThroughputKbps!.toStringAsFixed(0)} KB/s');
  }
  if (snapshot.retryCount != null && snapshot.retryCount! > 0) {
    parts.add('Retries ${snapshot.retryCount}');
  }
  if (snapshot.chunkSizeBytes != null && snapshot.chunkSizeBytes! > 0) {
    parts.add('Chunk ${snapshot.chunkSizeBytes} B');
  }
  if (snapshot.pacingDelayMs != null && snapshot.pacingDelayMs! > 0) {
    parts.add('Pace ${snapshot.pacingDelayMs} ms');
  }
  final securityParts = <String>[];
  final snapshotJson = snapshot.toJson();
  final identityVerificationState =
      snapshotJson['identityVerificationState'] as String?;
  final encryptionMode = snapshotJson['encryptionMode'] as String?;
  final tuningProfile = snapshotJson['tuningProfile'] as String?;
  if (identityVerificationState != null &&
      identityVerificationState.trim().isNotEmpty &&
      identityVerificationState != 'unknown') {
    securityParts.add('Identity $identityVerificationState');
  }
  if (encryptionMode != null &&
      encryptionMode.trim().isNotEmpty &&
      encryptionMode != 'unknown') {
    securityParts.add('Encryption $encryptionMode');
  }
  if (tuningProfile != null &&
      tuningProfile.trim().isNotEmpty &&
      tuningProfile != 'unknown') {
    securityParts.add('Profile $tuningProfile');
  }
  parts.addAll(securityParts);
  parts.add(transferRuntimeStatusLabel(snapshot));
  if (parts.isEmpty) {
    parts.add(snapshot.status);
  }
  return parts.join(' | ');
}

class _FeatureFlagsDiagnosticBlock extends StatelessWidget {
  const _FeatureFlagsDiagnosticBlock({
    required this.featureFlags,
  });

  final TransferFeatureFlagsService featureFlags;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detailStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
      height: 1.3,
    );

    return AppSignalBuilder(() {
      final snapshot = featureFlags.snapshot;
      final enabled = snapshot.enabledKeys;
      final disabled = snapshot
          .toJson()
          .entries
          .where((entry) => entry.value != true)
          .map((entry) => entry.key)
          .toList(growable: false);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            enabled.isEmpty
                ? 'No optimization or hardening flags are enabled yet.'
                : 'Enabled: ${enabled.join(', ')}',
            style: detailStyle,
          ),
          const SizedBox(height: 2),
          Text(
            disabled.isEmpty
                ? 'Disabled: none'
                : 'Disabled: ${disabled.join(', ')}',
            style: detailStyle,
          ),
        ],
      );
    });
  }
}

class _RouteQualityDiagnosticBlock extends StatelessWidget {
  const _RouteQualityDiagnosticBlock({
    required this.routeQualityEntries,
    required this.lastRouteDecision,
  });

  final List<TransferRouteQualityEntry> routeQualityEntries;
  final AutoTransferDecisionDiagnostics? lastRouteDecision;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detailStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
      height: 1.3,
    );
    final headlineStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurface.withValues(alpha: 0.9),
      fontWeight: FontWeight.w700,
    );

    final visibleEntries = routeQualityEntries.take(4).toList(growable: false);
    final decision = lastRouteDecision;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (decision != null) ...[
          Text(
            'Last decision ${_timeAgo(decision.recordedAt)} | '
            'Target ${decision.targetToken}',
            style: headlineStyle,
          ),
          const SizedBox(height: 2),
          Text(
            _decisionSummary(decision),
            style: detailStyle,
          ),
          const SizedBox(height: 8),
        ],
        if (visibleEntries.isEmpty)
          Text(
            'No persisted route history yet. Start a few transfers to train scoring.',
            style: detailStyle,
          )
        else
          for (final entry in visibleEntries) ...[
            Text(
              _entrySummary(entry),
              style: detailStyle,
            ),
            const SizedBox(height: 2),
          ],
      ],
    );
  }
}

String _entrySummary(TransferRouteQualityEntry entry) {
  final total = entry.successCount + entry.failureCount;
  final successRate =
      total == 0 ? 0 : (entry.successCount * 100 / total).round();
  final score = (entry.successCount * 12) - (entry.failureCount * 18);
  return '${entry.transportId}: '
      '${entry.successCount}/$total success '
      '($successRate%), score +$score, '
      '${_timeAgo(entry.recordedAt)}';
}

String _decisionSummary(AutoTransferDecisionDiagnostics decision) {
  final sortedCandidates = List<AutoTransferCandidateDiagnostics>.from(
    decision.candidates,
  )..sort((a, b) => b.finalScore.compareTo(a.finalScore));
  if (sortedCandidates.isEmpty) {
    return 'No candidates were evaluated.';
  }
  final chosen = decision.selectedTransportId;
  final top = sortedCandidates.first;
  final choiceLabel = chosen == null ? 'No route started' : 'Selected $chosen';
  return '$choiceLabel | Top ${top.transportId} '
      '(base ${top.baseScore.toStringAsFixed(0)}, '
      'quality ${top.qualityAdjustment.toStringAsFixed(0)}, '
      'final ${top.finalScore.toStringAsFixed(0)})';
}

String _timeAgo(DateTime when) {
  final now = DateTime.now();
  final delta = now.difference(when);
  if (delta.inMinutes < 1) return 'just now';
  if (delta.inHours < 1) return '${delta.inMinutes}m ago';
  if (delta.inDays < 1) return '${delta.inHours}h ago';
  return '${delta.inDays}d ago';
}
