import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';

void main() {
  group('LocalNearbyAvailability', () {
    test('maps ready state to visible labels', () {
      final availability = LocalNearbyAvailability.ready(
        message: 'Visible nearby for 14:59',
      );

      expect(availability.isReady, isTrue);
      expect(
        nearbyAvailabilityTitle(
          availability,
          isDiscoverable: true,
        ),
        'Visible nearby',
      );
      expect(
        nearbyAvailabilitySubtitle(
          availability,
          isDiscoverable: true,
          countdown: '14:59',
        ),
        'Visible nearby for 14:59',
      );
      expect(
        nearbyAvailabilityActionLabel(
          availability,
          isDiscoverable: true,
        ),
        'Stop Nearby',
      );
    });

    test('maps missing permission to a recovery action', () {
      final availability = LocalNearbyAvailability.missingPermission(
        message: 'Location permission is required for local discovery.',
      );

      expect(availability.isReady, isFalse);
      expect(
        nearbyAvailabilityTitle(
          availability,
          isDiscoverable: false,
        ),
        'Nearby needs permission',
      );
      expect(
        nearbyAvailabilitySubtitle(
          availability,
          isDiscoverable: false,
        ),
        'Location permission is required for local discovery.',
      );
      expect(
        nearbyAvailabilityActionLabel(
          availability,
          isDiscoverable: false,
        ),
        'Grant Permission',
      );
    });

    test('maps missing network to retry guidance', () {
      final availability = LocalNearbyAvailability.missingNetwork(
        message: 'Connect to the same Wi-Fi or hotspot to use Local Share.',
      );

      expect(
        nearbyAvailabilityTitle(
          availability,
          isDiscoverable: false,
        ),
        'Connect to the same network',
      );
      expect(
        nearbyAvailabilityActionLabel(
          availability,
          isDiscoverable: false,
        ),
        'Retry',
      );
    });

    test('maps startup errors to a try-again action', () {
      final availability = LocalNearbyAvailability.startupError(
        message: 'Nearby could not start.',
      );

      expect(
        nearbyAvailabilityTitle(
          availability,
          isDiscoverable: false,
        ),
        'Nearby could not start',
      );
      expect(
        nearbyAvailabilitySubtitle(
          availability,
          isDiscoverable: false,
        ),
        'Nearby could not start.',
      );
      expect(
        nearbyAvailabilityActionLabel(
          availability,
          isDiscoverable: false,
        ),
        'Try Again',
      );
    });
  });
}
