import '../models.dart';

final transferFeatures = <FeatureCompatibility>[
  feature(
    'WebRTC P2P Connections',
    android: supported('Peer-to-peer connections work normally.'),
    ios: supported('Peer-to-peer connections work normally.'),
    windows: supported('May require a firewall approval on first use.'),
  ),
  feature(
    'WebRTC File Transfer',
    android: supported('File transfer works across supported platforms.'),
    ios: supported('File transfer works across supported platforms.'),
    windows: supported('File transfer works across supported platforms.'),
  ),
  feature(
    'QR Code Scanning',
    android: supported('Camera-based QR scanning is supported.'),
    ios: supported('Camera-based QR scanning is supported.'),
    windows: unsupported('Manual code entry is required on Windows.'),
  ),
  feature(
    'QR Code Generation',
    android: supported('QR generation works normally.'),
    ios: supported('QR generation works normally.'),
    windows: supported('QR generation works normally.'),
  ),
  feature(
    'File Picker',
    android: supported('Scoped storage is supported for modern Android APIs.'),
    ios: supported('Document picker works inside the app sandbox.'),
    windows: supported('The native Windows file picker is used.'),
  ),
  feature(
    'Share Handler',
    android: supported('Android share intents are supported.'),
    ios: supported('iOS share extension support is available.'),
    windows: platformSpecific(
      'Limited support; the standard file picker is the fallback.',
    ),
  ),
  feature(
    'File Path Handling',
    android: supported('Content and file URI paths are handled.'),
    ios: supported('Sandbox paths are handled correctly.'),
    windows: supported('Windows and UNC paths are handled correctly.'),
  ),
];
