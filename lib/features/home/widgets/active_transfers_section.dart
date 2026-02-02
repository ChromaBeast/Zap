import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/home/widgets/transfer_progress_item.dart';

/// Reusable widget for displaying active transfers section.
/// Uses its own Obx to minimize rebuilds.
class ActiveTransfersSection extends StatelessWidget {
  const ActiveTransfersSection({super.key});

  @override
  Widget build(BuildContext context) {
    final localController = Get.find<LocalShareController>();
    final remoteController = Get.find<RemoteShareController>();

    return Obx(() {
      final activeTransfers = localController.activeTransfers;
      final activeRemoteTransfers = remoteController.activeRemoteTransfers;

      if (activeTransfers.isEmpty && activeRemoteTransfers.isEmpty) {
        return const SliverToBoxAdapter(child: SizedBox.shrink());
      }

      return SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: _buildSectionHeader(
                context, 'Active Transfers', Icons.swap_horiz),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // Local Transfers
          if (activeTransfers.isNotEmpty)
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index.isOdd) {
                    return const SizedBox(height: 12);
                  }
                  return TransferProgressItem(
                    transfer: activeTransfers[index ~/ 2],
                  );
                },
                childCount: math.max(0, activeTransfers.length * 2 - 1),
              ),
            ),

          if (activeTransfers.isNotEmpty && activeRemoteTransfers.isNotEmpty)
            const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // Remote Transfers
          if (activeRemoteTransfers.isNotEmpty)
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index.isOdd) {
                    return const SizedBox(height: 12);
                  }
                  return TransferProgressItem(
                    transfer: activeRemoteTransfers[index ~/ 2],
                  );
                },
                childCount: math.max(0, activeRemoteTransfers.length * 2 - 1),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      );
    });
  }

  Widget _buildSectionHeader(
      BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).primaryColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }
}
