import '../models.dart';

final platformCapabilityFeatures = <FeatureCompatibility>[
  feature(
    'Local Notifications',
    android: supported('Local notifications are fully supported.'),
    ios: supported('Local notifications are fully supported.'),
    windows: supported('Local notifications work through local_notifier.'),
  ),
  feature(
    'Push Notifications',
    android: supported('FCM push notifications support background handling.'),
    ios: supported('Push notifications are delivered through APNs.'),
    windows: unsupported('In-app status updates replace push notifications.'),
  ),
  feature(
    'Camera Permission',
    android: supported('Runtime camera permission is handled for QR scans.'),
    ios: supported('Runtime camera permission is handled for QR scans.'),
    windows: unsupported('Camera permission is not required.'),
  ),
  feature(
    'Storage Permission',
    android: platformSpecific(
      'Android uses READ_MEDIA_* on API 33+ and legacy storage below that.',
    ),
    ios: supported('The document picker avoids explicit storage permission.'),
    windows: unsupported('The standard file picker avoids storage permission.'),
  ),
  feature(
    'Notification Permission',
    android: platformSpecific(
      'POST_NOTIFICATIONS is required on Android 13 and newer.',
    ),
    ios: supported('Notification permission is requested at runtime.'),
    windows: unsupported('Notification permission is not required.'),
  ),
];
