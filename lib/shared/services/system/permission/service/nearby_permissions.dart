import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

/// Why Android nearby sharing cannot run right now.
enum NearbyBlocker {
  none,
  permissionDenied,
  permissionPermanentlyDenied,
  bluetoothOff,
  locationOff,
}

/// Permissions and radios that Android Nearby Connections needs. [check] never
/// prompts; [request] shows the system dialogs for anything still missing.
class NearbyPermissions {
  const NearbyPermissions();

  Future<NearbyBlocker> check() => _resolve(prompt: false);

  Future<NearbyBlocker> request() => _resolve(prompt: true);

  Future<NearbyBlocker> _resolve({required bool prompt}) async {
    if (!Platform.isAndroid) return NearbyBlocker.none;
    final sdk = (await DeviceInfoPlugin().androidInfo).version.sdkInt;
    final permissions = <Permission>[
      if (sdk < 33) Permission.locationWhenInUse,
      if (sdk >= 31) ...[
        Permission.bluetoothAdvertise,
        Permission.bluetoothConnect,
        Permission.bluetoothScan,
      ] else
        Permission.bluetooth,
      if (sdk >= 32) Permission.nearbyWifiDevices,
    ];

    var denied = false;
    var permanent = false;
    for (final permission in permissions) {
      final status =
          prompt ? await permission.request() : await permission.status;
      if (status.isGranted) continue;
      denied = true;
      permanent = permanent || status.isPermanentlyDenied;
    }
    if (denied) {
      return permanent
          ? NearbyBlocker.permissionPermanentlyDenied
          : NearbyBlocker.permissionDenied;
    }
    if (sdk < 33 && !await Permission.location.serviceStatus.isEnabled) {
      return NearbyBlocker.locationOff;
    }
    if (!await Permission.bluetooth.serviceStatus.isEnabled) {
      return NearbyBlocker.bluetoothOff;
    }
    return NearbyBlocker.none;
  }

  /// A short, user-facing explanation of [blocker].
  static String describe(NearbyBlocker blocker) => switch (blocker) {
        NearbyBlocker.none => 'Nearby sharing is ready.',
        NearbyBlocker.permissionDenied =>
          'Allow “Nearby devices” so Zap can find phones around you.',
        NearbyBlocker.permissionPermanentlyDenied =>
          'Nearby devices access is blocked. Open Settings → Permissions to allow it.',
        NearbyBlocker.bluetoothOff =>
          'Turn on Bluetooth so Zap can find phones around you.',
        NearbyBlocker.locationOff =>
          'Turn on Location so Android can scan for nearby phones.',
      };
}
