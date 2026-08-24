part of 'discovery_mode_banner.dart';

class _NearbyRecoveryBanner extends StatelessWidget {
  final OfflineNearbyService discovery;
  final LocalNearbyAvailability availability;

  const _NearbyRecoveryBanner({
    required this.discovery,
    required this.availability,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.72),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline_rounded,
              color:
                  Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.72),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nearbyAvailabilityTitle(
                      availability,
                      isDiscoverable: false,
                    ),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    nearbyAvailabilitySubtitle(
                      availability,
                      isDiscoverable: false,
                    ),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          height: 1.35,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => showReceiveOptionsSheet(discovery),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 44),
                      ),
                      child: Text(
                        nearbyAvailabilityActionLabel(
                          availability,
                          isDiscoverable: false,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
