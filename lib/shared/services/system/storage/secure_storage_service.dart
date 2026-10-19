import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:zap/shared/state/zap.dart';

/// Thin wrapper over flutter_secure_storage with hardened defaults.
///
/// - iOS: key stays on this device, never migrates via iCloud backup.
/// - Android (v11+): encrypted via Keystore by default, no extra flag.
/// Keep secrets here. Never put tokens/keys in GetStorage or prefs.
class SecureStorageService extends AppResource {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
              aOptions: AndroidOptions(),
              // The macOS login Keychain remains encrypted and ACL-protected,
              // and supports free direct builds without a provisioning profile.
              mOptions: MacOsOptions(usesDataProtectionKeychain: false),
            );

  final FlutterSecureStorage _storage;

  Future<String?> read(String key) => _storage.read(key: key);

  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  Future<void> delete(String key) => _storage.delete(key: key);

  /// Wipes all secrets. Used on sign-out and account deletion so the
  /// next user on a shared device starts clean.
  Future<void> deleteAll() => _storage.deleteAll();
}
