import '../models.dart';

final systemFeatures = <FeatureCompatibility>[
  feature(
    'Local Database (Drift)',
    android: supported('SQLite is available through native bindings.'),
    ios: supported('SQLite is available through native bindings.'),
    windows: supported('SQLite is available through Windows bindings.'),
  ),
  feature(
    'Database Migrations',
    android: supported('Migrations run consistently across platforms.'),
    ios: supported('Migrations run consistently across platforms.'),
    windows: supported('Migrations run consistently across platforms.'),
  ),
  feature(
    'Device Info',
    android: supported('Device information is available.'),
    ios: supported('Device information is available.'),
    windows: supported('Device information is available.'),
  ),
  feature(
    'Network Info',
    android: supported('Network information is available.'),
    ios: supported('Network information is available.'),
    windows: supported('Network information is available.'),
  ),
];
