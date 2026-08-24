import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'active_transfer_item.dart';

class ActiveTransfersList extends ConsumerWidget {
  const ActiveTransfersList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(remoteShareWorkflowProvider);
    ref.watch(friendShareWorkflowProvider);
    if (CapabilityDetector.hasLanTransportSupport()) {
      ref.watch(lanDirectTransportServiceProvider);
    }
    if (CapabilityDetector.hasNearbyDiscoverySupport()) {
      ref
        ..watch(localNearbyServiceProvider)
        ..watch(nearbyNativeTransportServiceProvider);
    }

    final remote = Zap.maybeFind<RemoteShareWorkflow>();
    final friend = Zap.maybeFind<FriendShareWorkflow>();
    final offline = Zap.maybeFind<OfflineNearbyService>();
    final lan = Zap.maybeFind<LanDirectTransportService>();
    final native = Zap.maybeFind<NearbyNativeTransportService>();

    if (remote == null ||
        friend == null ||
        offline == null ||
        lan == null ||
        native == null) {
      return const SizedBox.shrink();
    }

    return AppSignalBuilder(() {
      final combined = <ActiveTransfer>[
        ...remote.activeRemoteTransfers,
        ...friend.transfers,
        ...lan.activeTransfers,
        ...native.activeTransfers,
        ...offline.activeTransfers,
      ];

      if (combined.isEmpty) {
        return const SizedBox.shrink();
      }

      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: combined.length,
        itemBuilder: (context, index) {
          final transfer = combined[index];
          return Padding(
            padding: const EdgeInsets.only(
              bottom: AppTokens.space12,
              left: AppTokens.space20,
              right: AppTokens.space20,
            ),
            child: ActiveTransferItem(
              key: ValueKey(transfer.id),
              transfer: transfer,
            ),
          );
        },
      );
    });
  }
}
