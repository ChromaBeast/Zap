import 'package:zap/shared/services/system/storage/encrypted_local_storage_service.dart';

/// In-memory stand-in for [EncryptedLocalStorageService] so tests never touch
/// platform channels or real crypto.
class FakeEncryptedLocalStorage extends EncryptedLocalStorageService {
  final Map<String, Object?> store = {};

  @override
  Future<void> writeJson(String key, Object value) async {
    store[key] = value;
  }

  @override
  Future<dynamic> readJson(String key) async => store[key];

  @override
  Future<void> remove(String key) async {
    store.remove(key);
  }
}
