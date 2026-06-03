import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/shared/state/app_runtime.dart';

/// Card showing current discoverability state with toggle switch and pulse indicators.
class DiscoveryCard extends StatelessWidget {
  const DiscoveryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final discovery = Zap.maybeFind<OfflineNearbyService>(
      from: 'DiscoveryCard.build',
    );
    if (discovery == null) {
      return const SizedBox.shrink();
    }

    return AppSignalBuilder(() {
      final active = discovery.isDiscoverable.value;

      return AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: ZapMotion.ease,
        child: ZapCard(
          glow: active ? ZapTokens.signalBlue : null,
          padding: const EdgeInsets.symmetric(
            horizontal: ZapTokens.space16,
            vertical: ZapTokens.space12,
          ),
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                ZapRadarPulse(
                  active: active,
                  ringCount: 3,
                  size: 48,
                ),
                const SizedBox(width: ZapTokens.space16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        active ? 'Discoverable' : 'Hidden',
                        style: ZapTokens.titleMd.copyWith(
                          color: ZapTokens.textFor(context),
                        ),
                      ),
                      const SizedBox(height: ZapTokens.space4),
                      Text(
                        active
                            ? 'Visible to nearby devices'
                            : 'Only visible to friends',
                        style: ZapTokens.bodyMd.copyWith(
                          color: ZapTokens.mutedTextFor(context),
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
