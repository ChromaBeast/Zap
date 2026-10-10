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
        color: Zap.theme.cardColor,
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
                      color: Zap.theme.colorScheme.primary.withValues(
                        alpha: 0.14,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.wifi_tethering_rounded,
                      color: Zap.theme.colorScheme.primary,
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
                          style: Zap.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: Zap.textTheme.bodySmall?.copyWith(
                            color: Zap.theme.colorScheme.onSurface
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
              AppButton(
                label: actionLabel,
                fullWidth: true,
                onTap: () async {
                  if (isVisible) {
                    Zap.back();
                    await discovery.disable();
                    AppToast.info(
                      AppCopy.text('ui90344cd2'),
                      detail: AppCopy.text('uib3e104e6'),
                    );
                    return;
                  }

                  final enabled = await discovery.enable();
                  if (enabled && discovery.isDiscoverable.value) {
                    AppToast.success(
                      AppCopy.text('uid9b1545a'),
                      detail: AppCopy.text('uidb25d2e4'),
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
              ),
            ],
          ),
        ),
      );
    });
  }
}
