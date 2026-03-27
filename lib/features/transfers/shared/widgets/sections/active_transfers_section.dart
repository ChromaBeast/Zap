import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/transfers/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/features/transfers/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/features/transfers/shared/widgets/transfer/transfer_progress_item.dart';
import 'package:unishare_app/shared/models/active_transfer.dart';
import 'package:unishare_app/shared/widgets/surfaces/section_header.dart';

class ActiveTransfersSection extends StatelessWidget {
  const ActiveTransfersSection({super.key});

  @override
  Widget build(BuildContext context) {
    final remoteController = Get.find<RemoteShareController>();
    final friendController = Get.find<FriendShareController>();
    final localController = Get.find<LocalShareController>();
    final offlineNearby = Get.find<OfflineNearbyService>();

    return Obx(() {
      final combined = <ActiveTransfer>[
        ...remoteController.activeRemoteTransfers,
        ...friendController.transfers,
        ...localController.transfers,
        ...offlineNearby.activeTransfers,
      ];

      if (combined.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Active Transfers',
            icon: Icons.swap_horiz,
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: combined.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return TransferProgressItem(transfer: combined[index]);
            },
          ),
          const SizedBox(height: 16),
        ],
      );
    });
  }
}
