import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_coordinator.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_route_quality_cache.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/transfer_feature_flags_service.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/widgets/surfaces/section_header.dart';

part 'transfer_diagnostics_section_parts.dart';
part 'transfer_diagnostics_section_lan_parts.dart';

class TransferDiagnosticsSection extends StatelessWidget {
  const TransferDiagnosticsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final remoteController = Zap.maybeFind<RemoteShareWorkflow>(
      from: 'TransferDiagnosticsSection.build.remoteController',
    );
    final friendController = Zap.maybeFind<FriendShareWorkflow>(
      from: 'TransferDiagnosticsSection.build.friendController',
    );
    final offlineNearby = Zap.maybeFind<OfflineNearbyService>(
      from: 'TransferDiagnosticsSection.build.offlineNearby',
    );
    final lanDirect = Zap.maybeFind<LanDirectTransportService>(
      from: 'TransferDiagnosticsSection.build.lanDirect',
    );
    final lanDiscovery = Zap.maybeFind<LanDiscoveryService>(
      from: 'TransferDiagnosticsSection.build.lanDiscovery',
    );
    final nearbyNative = Zap.maybeFind<NearbyNativeTransportService>(
      from: 'TransferDiagnosticsSection.build.nearbyNative',
    );
    final progressService = Zap.maybeFind<TransferProgressService>(
      from: 'TransferDiagnosticsSection.build.progressService',
    );
    final featureFlags = Zap.maybeFind<TransferFeatureFlagsService>(
      from: 'TransferDiagnosticsSection.build.featureFlags',
    );

    if (remoteController == null ||
        friendController == null ||
        offlineNearby == null ||
        lanDirect == null ||
        lanDiscovery == null ||
        nearbyNative == null ||
        progressService == null ||
        featureFlags == null) {
      return const SizedBox.shrink();
    }
    final smartCoordinator = Zap.isRegistered<SmartTransferCoordinator>()
        ? Zap.find<SmartTransferCoordinator>()
        : null;
    final theme = Theme.of(context);

    return AppSignalBuilder(() {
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
      final routeDiagnosticsRevision =
          smartCoordinator?.routeDiagnosticsRevision;
      final routeQualityEntries = smartCoordinator?.routeQualityEntries ??
          const <TransferRouteQualityEntry>[];
      final lastRouteDecision = smartCoordinator?.lastRouteDecision;
      final showRouteDiagnostics = routeDiagnosticsRevision != null &&
          (routeQualityEntries.isNotEmpty || lastRouteDecision != null);
      final showLanDiagnostics =
          lanDirect.hostingPort != null || resolvedEndpoints.isNotEmpty;

      if (transfers.isEmpty && !showLanDiagnostics && !showRouteDiagnostics) {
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
                if (showRouteDiagnostics) ...[
                  Divider(
                    height: 20,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                  ),
                  Text(
                    'Route quality',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _RouteQualityDiagnosticBlock(
                    routeQualityEntries: routeQualityEntries,
                    lastRouteDecision: lastRouteDecision,
                  ),
                ],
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
