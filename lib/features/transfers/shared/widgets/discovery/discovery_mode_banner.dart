import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/widgets/sections/action_buttons_sheet.dart';
import 'package:zap/app/theme/app_theme.dart';

part 'discovery_mode_banner_recovery.dart';

class DiscoveryModeBanner extends StatelessWidget {
  const DiscoveryModeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final discovery = AppResources.find<OfflineNearbyService>();

    return AppSignalBuilder(() {
      final availability = discovery.availability.value;
      if (discovery.isDiscoverable.value) {
        return _DiscoveryBannerContent(discovery: discovery);
      }
      if (availability.isReady) {
        return const SizedBox.shrink();
      }
      return _NearbyRecoveryBanner(
        discovery: discovery,
        availability: availability,
      );
    });
  }
}

class _DiscoveryBannerContent extends StatelessWidget {
  final OfflineNearbyService discovery;

  const _DiscoveryBannerContent({required this.discovery});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.primaryColor,
              AppTheme.secondaryColor,
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withValues(alpha: 0.26),
              blurRadius: 24,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.wifi_tethering_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Visible nearby',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  AppSignalBuilder(
                    () => Text(
                      nearbyAvailabilitySubtitle(
                        discovery.availability.value,
                        isDiscoverable: discovery.isDiscoverable.value,
                        countdown: discovery.formattedCountdown,
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.78),
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            TextButton(
              onPressed: discovery.disable,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.white.withValues(alpha: 0.15),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                minimumSize: const Size(72, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Stop',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
