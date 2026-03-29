import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/transfers/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/features/transfers/shared/widgets/transfer/transfer_progress_item.dart';
import 'package:unishare_app/shared/models/active_transfer.dart';
import 'package:unishare_app/shared/widgets/surfaces/section_header.dart';

class ActiveTransfersSection extends StatelessWidget {
  const ActiveTransfersSection({
    super.key,
    this.isLoading = false,
  });

  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return _LoadingSection();
    }

    final remoteController = Get.find<RemoteShareController>();
    final friendController = Get.find<FriendShareController>();
    final offlineNearby = Get.find<OfflineNearbyService>();

    return Obx(() {
      final combined = <ActiveTransfer>[
        ...remoteController.activeRemoteTransfers,
        ...friendController.transfers,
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

class _LoadingSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dividerColor = theme.colorScheme.onSurface.withValues(alpha: 0.08);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Active Transfers',
          icon: Icons.swap_horiz,
        ),
        const SizedBox(height: 16),
        for (var index = 0; index < 3; index++) ...[
          _LoadingTransferCard(
            dividerColor: dividerColor,
            theme: theme,
          ),
          if (index < 2) const SizedBox(height: 12),
        ],
        const SizedBox(height: 16),
      ],
    );
  }
}

class _LoadingTransferCard extends StatelessWidget {
  const _LoadingTransferCard({
    required this.dividerColor,
    required this.theme,
  });

  final Color dividerColor;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 12,
            width: MediaQuery.sizeOf(context).width * 0.42,
            decoration: BoxDecoration(
              color: dividerColor,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 10,
            width: MediaQuery.sizeOf(context).width * 0.3,
            decoration: BoxDecoration(
              color: dividerColor,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            height: 10,
            width: double.infinity,
            decoration: BoxDecoration(
              color: dividerColor,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ),
    );
  }
}
