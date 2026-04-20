import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_controller.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/transfer_feature_flags_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/widgets/surfaces/section_header.dart';

class TransferDiagnosticsSection extends StatelessWidget {
  const TransferDiagnosticsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final remoteController = Get.find<RemoteShareController>();
    final friendController = Get.find<FriendShareController>();
    final offlineNearby = Get.find<OfflineNearbyService>();
    final lanDirect = Get.find<LanDirectTransportService>();
    final lanDiscovery = Get.find<LanDiscoveryService>();
    final nearbyNative = Get.find<NearbyNativeTransportService>();
    final progressService = Get.find<TransferProgressService>();
    final featureFlags = Get.find<TransferFeatureFlagsService>();
    final theme = Theme.of(context);

    return Obx(() {
      final transfers = <ActiveTransfer>[
        ...remoteController.activeRemoteTransfers,
        ...friendController.transfers,
        ...lanDirect.activeTransfers,
        ...nearbyNative.activeTransfers,
        ...offlineNearby.activeTransfers,
      ].where((item) => (item.detail?.trim().isNotEmpty ?? false)).toList(
            growable: false,
          );

      final resolvedEndpoints = lanDiscovery.resolvedEndpoints.values.toList(
        growable: false,
      );
      final showLanDiagnostics =
          lanDirect.hostingPort != null || resolvedEndpoints.isNotEmpty;

      if (transfers.isEmpty && !showLanDiagnostics) {
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Transfer Diagnostics',
            icon: Icons.tune,
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (transfers.isNotEmpty) ...[
                  Text(
                    'Active routes and fallback details',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (var i = 0; i < transfers.length; i++) ...[
                    _TransferDiagnosticRow(
                      transfer: transfers[i],
                      runtimeOwner: _runtimeOwnerForTransfer(
                        transfer: transfers[i],
                        remoteController: remoteController,
                        friendController: friendController,
                      ),
                      progressService: progressService,
                    ),
                    if (i < transfers.length - 1)
                      Divider(
                        height: 16,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.08,
                        ),
                      ),
                  ],
                ],
                if (transfers.isNotEmpty) ...[
                  Divider(
                    height: 20,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                  ),
                ],
                Text(
                  'Feature flags',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                _FeatureFlagsDiagnosticBlock(
                  featureFlags: featureFlags,
                ),
                if (showLanDiagnostics) ...[
                  if (transfers.isNotEmpty)
                    Divider(
                      height: 20,
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.08),
                    ),
                  Text(
                    'LAN discovery',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _LanDiscoveryDiagnosticBlock(
                    hostingPort: lanDirect.hostingPort,
                    endpoints: resolvedEndpoints,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      );
    });
  }
}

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
  required RemoteShareController remoteController,
  required FriendShareController friendController,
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

    return Obx(() {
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

class _LanDiscoveryDiagnosticBlock extends StatelessWidget {
  const _LanDiscoveryDiagnosticBlock({
    required this.hostingPort,
    required this.endpoints,
  });

  final int? hostingPort;
  final List<LanDiscoveredEndpoint> endpoints;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final subtleColor = theme.colorScheme.onSurface.withValues(alpha: 0.72);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          hostingPort == null
              ? 'Advertising: inactive'
              : 'Advertising: active on port $hostingPort',
          style: textTheme.bodySmall?.copyWith(
            color: subtleColor,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 6),
        if (endpoints.isEmpty)
          Text(
            'No resolved _zap._tcp peers yet.',
            style: textTheme.bodySmall?.copyWith(
              color: subtleColor,
              height: 1.3,
            ),
          )
        else
          for (var i = 0; i < endpoints.length; i++) ...[
            _LanDiscoveryEndpointRow(endpoint: endpoints[i]),
            if (i < endpoints.length - 1)
              Divider(
                height: 14,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
              ),
          ],
      ],
    );
  }
}

class _LanDiscoveryEndpointRow extends StatelessWidget {
  const _LanDiscoveryEndpointRow({required this.endpoint});

  final LanDiscoveredEndpoint endpoint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detailStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
      height: 1.3,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          endpoint.displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${endpoint.host}:${endpoint.port} | ${endpoint.ownerUid} | ${endpoint.deviceId}',
          style: detailStyle,
        ),
        const SizedBox(height: 2),
        Text(
          'Service ${endpoint.serviceName} | v${endpoint.version}',
          style: detailStyle,
        ),
      ],
    );
  }
}
