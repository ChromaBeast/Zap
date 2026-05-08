part of 'action_buttons_sheet.dart';

class _NearbyReceiveRecoveryCard extends StatelessWidget {
  final OfflineNearbyService discovery;

  const _NearbyReceiveRecoveryCard({required this.discovery});

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final availability = discovery.availability.value;
      final isVisible = discovery.isDiscoverable.value;
      final title = nearbyAvailabilityTitle(
        availability,
        isDiscoverable: isVisible,
      );
      final subtitle = nearbyAvailabilitySubtitle(
        availability,
        isDiscoverable: isVisible,
        countdown: discovery.formattedCountdown,
      );
      final actionLabel = nearbyAvailabilityActionLabel(
        availability,
        isDiscoverable: isVisible,
      );

      return Material(
        color: AppResources.theme.cardColor,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppResources.theme.colorScheme.primary.withValues(alpha: 0.18),
                          AppTheme.accentTeal.withValues(alpha: 0.08),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.wifi_tethering_rounded,
                      color: AppResources.theme.colorScheme.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppResources.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: AppResources.textTheme.bodySmall?.copyWith(
                            color: AppResources.theme.colorScheme.onSurface
                                .withValues(alpha: 0.7),
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    if (isVisible) {
                      AppResources.back();
                      await discovery.disable();
                      AppToast.info(
                        'Nearby receive stopped',
                        detail: 'This device is no longer visible on the local network.',
                      );
                      return;
                    }

                    final enabled = await discovery.enable();
                    if (enabled && discovery.isDiscoverable.value) {
                      AppToast.success(
                        'Nearby receive enabled',
                        detail:
                            'This device is visible on the same local network for 15 minutes.',
                      );
                      return;
                    }

                    final nextAvailability = discovery.availability.value;
                    AppToast.info(
                      nearbyAvailabilityTitle(
                        nextAvailability,
                        isDiscoverable: false,
                      ),
                      detail: nextAvailability.message,
                    );
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    backgroundColor: AppTheme.primaryColor,
                  ),
                  child: Text(actionLabel),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
