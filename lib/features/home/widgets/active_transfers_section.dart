import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:unishare_app/core/widgets/section_header.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/home/widgets/transfer_progress_item.dart';

/// Reusable widget for displaying active transfers section.
/// Uses its own Obx to minimize rebuilds.
class ActiveTransfersSection extends StatelessWidget {
  const ActiveTransfersSection({super.key});

  @override
  Widget build(BuildContext context) {
    final remoteController = Get.find<RemoteShareController>();

    return Obx(() {
      final activeRemoteTransfers = remoteController.activeRemoteTransfers;

      if (activeRemoteTransfers.isEmpty) {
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

}
