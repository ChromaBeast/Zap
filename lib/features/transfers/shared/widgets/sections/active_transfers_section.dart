import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/shared/models/active_transfer.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/shared/widgets/surfaces/section_header.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/transfers/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/features/transfers/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/transfers/shared/widgets/transfer/transfer_progress_item.dart';

/// Reusable widget for displaying active transfers section.
/// Uses its own Obx to minimize rebuilds.
class ActiveTransfersSection extends StatelessWidget {
  const ActiveTransfersSection({super.key});

  @override
  Widget build(BuildContext context) {
    final remoteController = Get.find<RemoteShareController>();
    final friendController = Get.find<FriendShareController>();
    final localController = Get.find<LocalShareController>();
    final offlineNearby = Get.find<OfflineNearbyService>();

    return Obx(() {
      final activeRemoteTransfers = remoteController.activeRemoteTransfers;
      final activeFriendTransfers = friendController.transfers;
      final activeLocalTransfers = localController.transfers;
      final activeOfflineTransfers = offlineNearby.activeTransfers;
      final combined = <ActiveTransfer>[
        ...activeRemoteTransfers,
        ...activeFriendTransfers,
        ...activeLocalTransfers,
        ...activeOfflineTransfers,
      ];

      if (combined.isEmpty) {
        return const SliverToBoxAdapter(child: SizedBox.shrink());
      }

      return SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: SectionHeader(
                title: 'Active Transfers', icon: Icons.swap_horiz),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // Remote Transfers
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index.isOdd) {
                  return const SizedBox(height: 12);
                }
                return TransferProgressItem(
                  transfer: combined[index ~/ 2],
                );
              },
              childCount: math.max(0, combined.length * 2 - 1),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      );
    });
  }
}
