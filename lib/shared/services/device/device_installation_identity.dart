import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// Android installation identity, independent of Android's changing build ID.
/// This identifier names a transfer endpoint; it is not an authentication key.
class DeviceInstallationIdentity {
  static const preferenceKey = 'zap_android_installation_id';
  static final android = DeviceInstallationIdentity();

  final SharedPreferencesAsync _preferences;
  final String Function() _generateId;
  Future<String>? _creation;

  DeviceInstallationIdentity({
    SharedPreferencesAsync? preferences,
    String Function()? generateId,
  })  : _preferences = preferences ?? SharedPreferencesAsync(),
        _generateId = generateId ?? (() => 'android_${const Uuid().v4()}');

  /// Only foreground registration may create the installation's identity.
  Future<String> getOrCreate() {
    return _creation ??= _create().whenComplete(() => _creation = null);
  }

  Future<String> _create() async {
    final existing = await _read();
    if (existing != null) return existing;
    final id = _generateId();
    _validate(id);
    // Do not register an ephemeral identity when persistence fails.
    await _preferences.setString(preferenceKey, id);
    if (await _read() != id) {
      throw StateError('Could not persist the Android installation identity.');
    }
    return id;
  }

  /// Background isolates use uncached reads and never race to create an ID.
  Future<String> requireExisting() async {
    final id = await _read();
    if (id == null) {
      throw StateError(
          'Open Zap to register this installation before receiving.');
    }
    return id;
  }

  Future<String?> _read() async {
    final id = await _preferences.getString(preferenceKey);
    if (id != null) _validate(id);
    return id;
  }

  void _validate(String id) {
    if (id.isEmpty || !RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(id)) {
      throw StateError('Invalid Android installation identity.');
    }
  }
}
