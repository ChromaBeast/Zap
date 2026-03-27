import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/features/home/widgets/sections/action_buttons_sheet.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

class ActionButtonsSection extends StatelessWidget {
  const ActionButtonsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final vertical = constraints.maxWidth < 320;
          final sendCard = _ActionCard(
            title: 'Send',
            subtitle: 'Pick files, then choose a trusted path.',
            icon: Icons.arrow_upward_rounded,
            color: const Color(0xFF135BEC),
            onTap: _showSendOptions,
          );
          final receiveCard = _ActionCard(
            title: 'Receive',
            subtitle: 'Open this device for incoming transfers.',
            icon: Icons.arrow_downward_rounded,
            color: const Color(0xFF00B8A9),
            onTap: _showReceiveOptions,
          );

          if (vertical) {
            return Column(
              children: [
                sendCard,
                const SizedBox(height: 14),
                receiveCard,
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: sendCard),
              const SizedBox(width: 14),
              Expanded(child: receiveCard),
            ],
          );
        },
      ),
    );
  }

  static void _showSendOptions() {
    final controller = Get.find<RemoteShareController>();
    controller.beginUnifiedSendFlow();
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
    final theme = Theme.of(context);
    final deepColor = Color.lerp(color, Colors.black, 0.16) ?? color;

    return Container(
      height: 164,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color,
            deepColor,
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.28),
            blurRadius: 26,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          splashColor: Colors.white.withValues(alpha: 0.12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: Colors.white, size: 24),
                ),
                const Spacer(),
                Text(
                  title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.84),
                    height: 1.35,
                    fontWeight: FontWeight.w600,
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
