import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/shared/state/app_runtime.dart';

/// Skeleton shown while the discovery service is initialising.
class _DiscoveryCardSkeleton extends StatelessWidget {
  const _DiscoveryCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return ZapCard(
      padding: const EdgeInsets.symmetric(
        horizontal: ZapTokens.space16,
        vertical: ZapTokens.space12,
      ),
      child: SizedBox(
        height: 64,
        child: Row(
          children: [
            ZapLoadingSkeleton(
              width: 48,
              height: 48,
              radius: 24,
            ),
            const SizedBox(width: ZapTokens.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ZapLoadingSkeleton(height: 14, width: 100),
                  const SizedBox(height: ZapTokens.space8),
                  ZapLoadingSkeleton(height: 12, width: 150),
                ],
              ),
            ),
            const SizedBox(width: ZapTokens.space12),
            ZapLoadingSkeleton(width: 44, height: 26, radius: 13),
          ],
        ),
      ),
    );
  }
}

/// Card showing current discoverability state with toggle switch and pulse indicators.
class DiscoveryCard extends ConsumerWidget {
  const DiscoveryCard({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(localNearbyServiceProvider);
    final discovery = Zap.maybeFind<OfflineNearbyService>(
      from: 'DiscoveryCard.build',
    );
    if (discovery == null) {
      return const _DiscoveryCardSkeleton();
    }

    return AppSignalBuilder(() {
      final active = discovery.isDiscoverable.value;
      final nearbyCount = discovery.nearbyPeers.length;
      final markerCount = nearbyCount.clamp(0, 4).toInt();
      final markers = <ZapRadarMarker>[
        for (var i = 0; i < markerCount; i++)
          ZapRadarMarker(
            position: [
              const Offset(-0.46, -0.22),
              const Offset(0.38, -0.34),
              const Offset(0.52, 0.28),
              const Offset(-0.26, 0.45),
            ][i],
            label: 'Nearby device ${i + 1}',
            color: i.isEven ? ZapTokens.signalGreen : ZapTokens.signalAmber,
          ),
      ];

      return AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: ZapMotion.ease,
        child: ZapCard(
          onTap: onTap,
          glow: active ? ZapTokens.signalBlue : null,
          padding: const EdgeInsets.symmetric(
            horizontal: ZapTokens.space16,
            vertical: ZapTokens.space16,
          ),
          child: SizedBox(
            height: 132,
            child: Row(
              children: [
                ZapRadarPulse(
                  active: active,
                  ringCount: 4,
                  size: 112,
                  deviceMarkers: markers,
                ),
                const SizedBox(width: ZapTokens.space16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        active ? '$nearbyCount nearby' : 'Radar paused',
                        style: ZapTokens.displayMd.copyWith(
                          color: ZapTokens.textFor(context),
                        ),
                      ),
                      const SizedBox(height: ZapTokens.space8),
                      Text(
                        active
                            ? 'Tap radar to open Discovery Center.'
                            : 'Enable discoverability to find receivers.',
                        style: ZapTokens.bodyMd.copyWith(
                          color: ZapTokens.mutedTextFor(context),
                        ),
                      ),
                      const SizedBox(height: ZapTokens.space12),
                      Text(
                        active ? 'LAN Direct | Nearby | Verified' : 'Hidden',
                        style: ZapTokens.label.copyWith(
                          color: active
                              ? ZapTokens.signalGreen
                              : ZapTokens.tertiaryTextFor(context),
                        ),
                      ),
                    ],
                  ),
                ),
                ZapToggle(
                  value: active,
                  onChanged: (val) async {
                    if (val) {
                      await discovery.enable();
                    } else {
                      await discovery.disable();
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
