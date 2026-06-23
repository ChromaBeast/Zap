import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:get_storage/get_storage.dart';

import 'secure_storage_service.dart';

class EncryptedLocalStorageService extends AppResource {
  EncryptedLocalStorageService({
    GetStorage? storage,
    SecureStorageService? secureStorage,
  })  : _storage = storage ?? GetStorage(),
        _secureStorage = secureStorage ??
            (Zap.maybeFind<SecureStorageService>() ??
                Zap.put(SecureStorageService(), permanent: true));

  static const _masterKeyStorageKey = 'Zap.storage.master_key.v1';
  static const _legacyMasterKeyStorageKey = 'AppResources.storage.master_key.v1';
  static const _payloadVersion = 1;
  static const _ciphertextPrefix = 'enc:v1:';

  final GetStorage _storage;
  final SecureStorageService _secureStorage;
  final Cipher _cipher = AesGcm.with256bits();
  final Random _random = Random.secure();

  List<int>? _cachedMasterKey;

  Future<void> writeJson(String key, Object value) async {
    await _storage.write(key, await _encryptPayload(jsonEncode(value)));
  }

  Future<dynamic> readJson(String key) async {
    final raw = _storage.read(key);
    if (raw is! Map) return null;
    final plainText = await _decryptPayload(raw);
    return plainText == null ? null : jsonDecode(plainText);
  }

  Future<void> remove(String key) async {
    await _storage.remove(key);
  }

  bool isEncryptedString(String value) => value.startsWith(_ciphertextPrefix);

  Future<String> encryptString(String value) async {
    if (value.isEmpty || isEncryptedString(value)) return value;
    final payload = await _encryptPayload(value);
    return '$_ciphertextPrefix${base64UrlEncode(utf8.encode(jsonEncode(payload)))}';
  }

  Future<String> decryptString(String value) async {
    if (!isEncryptedString(value)) return value;
    try {
      final encodedPayload = value.substring(_ciphertextPrefix.length);
      final decodedPayload = jsonDecode(
        utf8.decode(base64Url.decode(encodedPayload)),
      );
      if (decodedPayload is! Map) return value;
      final plainText =
          await _decryptPayload(Map<String, dynamic>.from(decodedPayload));
      return plainText ?? value;
    } catch (_) {
      return value;
    }
  }

  Future<Map<String, String>> _encryptPayload(String plainText) async {
    final masterKey = await _masterKey();
    final nonce = List<int>.generate(12, (_) => _random.nextInt(256));
    final secretBox = await _cipher.encrypt(
      utf8.encode(plainText),
      secretKey: SecretKey(masterKey),
      nonce: nonce,
    );
    return {
      'v': '$_payloadVersion',
      'n': base64UrlEncode(secretBox.nonce),
      'c': base64UrlEncode(secretBox.cipherText),
      'm': base64UrlEncode(secretBox.mac.bytes),
    };
  }

  Future<String?> _decryptPayload(Map<dynamic, dynamic> raw) async {
    final rawVersion = raw['v'];
    final version =
        rawVersion is num ? rawVersion.toInt() : int.tryParse('$rawVersion');
    final nonce = raw['n'] as String?;
    final cipherText = raw['c'] as String?;
    final mac = raw['m'] as String?;
    if (version != _payloadVersion ||
        nonce == null ||
        cipherText == null ||
        mac == null) {
      return null;
    }
    final masterKey = await _masterKey();
    final plainBytes = await _cipher.decrypt(
      SecretBox(
        base64Url.decode(cipherText),
        nonce: base64Url.decode(nonce),
        mac: Mac(base64Url.decode(mac)),
      ),
      secretKey: SecretKey(masterKey),
    );
    return utf8.decode(plainBytes);
  }

  Future<List<int>> _masterKey() async {
    final cachedMasterKey = _cachedMasterKey;
    if (cachedMasterKey != null) return cachedMasterKey;

    final stored = await _secureStorage.read(_masterKeyStorageKey) ??
        await _secureStorage.read(_legacyMasterKeyStorageKey);
    if (stored != null && stored.isNotEmpty) {
      final decoded = base64Url.decode(stored);
      await _secureStorage.write(_masterKeyStorageKey, stored);
      _cachedMasterKey = decoded;
      return decoded;
    }

    final generated = List<int>.generate(32, (_) => _random.nextInt(256));
    await _secureStorage.write(
      _masterKeyStorageKey,
      base64UrlEncode(generated),
    );
    _cachedMasterKey = generated;
    return generated;
  }
}
