import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/shared/utils/capability_detector.dart';

/// The stored connection choice: Auto / Nearby / Internet, plus the advanced
/// privacy relay and custom ICE servers.
///
/// Older builds stored a separate routing mode (`connection_routing_mode`:
/// automatic / local_lan / privacy_relay). It is migrated on first read:
/// `local_lan` (Force LAN) becomes Nearby, `privacy_relay` becomes the
/// privacy relay switch and `automatic` becomes Auto.
class ConnectionPreferences {
  static const sendModeKey = 'transfer_send_mode';
  static const privacyRelayKey = 'connection_privacy_relay';
  static const customIceServersKey = 'custom_ice_servers';
  static const legacyRoutingModeKey = 'connection_routing_mode';

  ConnectionPreferences([GetStorage? storage, bool? lanSupported])
      : _box = storage ?? GetStorage(),
        _lanSupported =
            lanSupported ?? CapabilityDetector.hasLanTransportSupport();

  final GetStorage _box;
  final bool _lanSupported;

  /// The remembered Auto / Nearby / Internet choice. Nearby falls back to
  /// Auto on a platform that cannot send over the local network.
  TransferSendMode get sendMode {
    _migrateLegacy();
    final stored = TransferSendMode.values
        .where((mode) => mode.name == _box.read<String>(sendModeKey))
        .firstOrNull;
    if (stored == TransferSendMode.local && !_lanSupported) {
      return TransferSendMode.auto;
    }
    return stored ?? TransferSendMode.auto;
  }

  set sendMode(TransferSendMode mode) {
    _migrateLegacy();
    _box.write(sendModeKey, mode.name);
  }

  /// Sends every WebRTC connection through relay servers, masking this
  /// device's IP address from the other side.
  bool get privacyRelay {
    _migrateLegacy();
    return _box.read<bool>(privacyRelayKey) ?? false;
  }

  set privacyRelay(bool value) {
    _migrateLegacy();
    _box.write(privacyRelayKey, value);
  }

  /// Whether WebRTC may add relay (TURN) servers. Nearby keeps this device
  /// off relays, as the old Force LAN setting did, unless the privacy relay
  /// is on.
  bool get allowsRelay => privacyRelay || sendMode != TransferSendMode.local;

  String get customIceServers => _box.read<String>(customIceServersKey) ?? '';

  set customIceServers(String value) =>
      _box.write(customIceServersKey, value.trim());

  void _migrateLegacy() {
    final legacy = _box.read<String>(legacyRoutingModeKey);
    if (legacy == null) return;
    if (legacy == 'local_lan' && _lanSupported && !_box.hasData(sendModeKey)) {
      _box.write(sendModeKey, TransferSendMode.local.name);
    }
    if (legacy == 'privacy_relay' && !_box.hasData(privacyRelayKey)) {
      _box.write(privacyRelayKey, true);
    }
    _box.remove(legacyRoutingModeKey);
  }
}
