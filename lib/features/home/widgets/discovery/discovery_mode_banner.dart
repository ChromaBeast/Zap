import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/discovery/discovery_service.dart';
import 'package:unishare_app/core/theme/app_theme.dart';

/// A banner shown on the home screen when the user has opened their
/// discovery window. Displays a live countdown and a Stop button.
class DiscoveryModeBanner extends StatelessWidget {
  const DiscoveryModeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final discovery = Get.find<DiscoveryService>();

    return Obx(() {
      if (!discovery.isDiscoverable.value) return const SizedBox.shrink();
      return _DiscoveryBannerContent(discovery: discovery);
    });
  }
}

class _DiscoveryBannerContent extends StatelessWidget {
  final DiscoveryService discovery;
  const _DiscoveryBannerContent({required this.discovery});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_tethering_rounded,
              color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Visible to nearby devices',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                Obx(() => Text(
                      'Closes in ${discovery.formattedCountdown}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    )),
              ],
            ),
          ),
          TextButton(
            onPressed: discovery.disable,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.white.withValues(alpha: 0.15),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Stop',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

