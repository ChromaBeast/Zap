import '../models.dart';

final firebaseFeatures = <FeatureCompatibility>[
  feature(
    'Firebase Auth',
    android: supported('Firebase Authentication is fully supported.'),
    ios: supported('Firebase Authentication is fully supported.'),
    windows: supported('Firebase Authentication is fully supported.'),
  ),
  feature(
    'Firebase Realtime Database',
    android: supported('Full support with offline persistence enabled.'),
    ios: supported('Full support with offline persistence enabled.'),
    windows: platformSpecific(
      'Supported, but offline persistence is unavailable on Windows.',
    ),
  ),
  feature(
    'Firebase Firestore',
    android: supported('Firestore is fully supported.'),
    ios: supported('Firestore is fully supported.'),
    windows: supported('Firestore is fully supported.'),
  ),
  feature(
    'Firebase Functions',
    android: supported('Cloud Functions calls are supported.'),
    ios: supported('Cloud Functions calls are supported.'),
    windows: supported('Cloud Functions calls are supported.'),
  ),
  feature(
    'Firebase Messaging',
    android: supported('FCM works with background notifications.'),
    ios: supported('FCM works through APNs integration.'),
    windows: unsupported(
      'FCM is unavailable; in-app status updates are the fallback.',
    ),
  ),
  feature(
    'Firebase App Check',
    android: supported('Play Integrity is used in production.'),
    ios: supported('App Attest is used in production.'),
    windows: unsupported('App Check is unavailable on Windows.'),
  ),
];
