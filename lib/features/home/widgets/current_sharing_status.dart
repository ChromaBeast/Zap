import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/widgets/app_card.dart';
import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';

/// Reusable widget for displaying current sharing status.
/// Uses its own Obx to minimize rebuilds.
class CurrentSharingStatus extends StatelessWidget {
  const CurrentSharingStatus({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LocalShareController>();

    return Obx(() {
      if (!controller.isSharing) {
        return const SliverToBoxAdapter(child: SizedBox.shrink());
      }

      return SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: AppCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.share, color: AppTheme.primaryColor),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Currently Sharing',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            controller.sharedFileName ?? 'Unknown file',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => controller.stopSharing(),
                      icon: const Icon(Icons.stop_circle_outlined),
                      color: Colors.red,
                      tooltip: 'Stop Sharing',
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      );
    });
  }
}
