import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/home/widgets/sections/action_buttons_sheet.dart';

class ActionButtonsSection extends StatelessWidget {
  const ActionButtonsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: _ActionCard(
              title: 'Send',
              subtitle: 'Share files fast',
              icon: Icons.arrow_upward_rounded,
              color: const Color(0xFF135BEC),
              onTap: _showSendOptions,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: _ActionCard(
              title: 'Receive',
              subtitle: 'Accept incoming',
              icon: Icons.arrow_downward_rounded,
              color: const Color(0xFF00B8A9),
              onTap: _showReceiveOptions,
            ),
          ),
        ],
      ),
    );
  }

  static void _showSendOptions() {
    final controller = Get.find<RemoteShareController>();
    showSendOptionsSheet(controller);
  }

  static void _showReceiveOptions() {
    final offlineNearby = Get.find<OfflineNearbyService>();
    showReceiveOptionsSheet(offlineNearby);
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          splashColor: Colors.white.withValues(alpha: 0.12),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 26),
                ),
                const Spacer(),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
