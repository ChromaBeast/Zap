import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:zap/shared/state/app_runtime.dart';

import 'secure_storage_service.dart';

class SensitiveDataCipherService extends AppResource {
  SensitiveDataCipherService({SecureStorageService? secureStorage})
      : _secureStorage = secureStorage ??
            (Zap.isRegistered<SecureStorageService>()
                ? Zap.find<SecureStorageService>()
                : null);

  static const _masterKeyStorageKey = 'Zap.storage.sensitive_data_key.v1';
  static const _legacyMasterKeyStorageKey =
      'AppResources.storage.sensitive_data_key.v1';
  static const _payloadVersion = 1;
  static const _ciphertextPrefix = 'enc:v1:';

  final SecureStorageService? _secureStorage;
  final Cipher _cipher = AesGcm.with256bits();
  final Random _random = Random.secure();

  List<int>? _cachedMasterKey;
  bool _loggedSecureStorageUnavailable = false;

  bool isEncryptedString(String value) => value.startsWith(_ciphertextPrefix);

  Future<SensitiveDataCipherResult> encryptString(String value) async {
    if (value.isEmpty || isEncryptedString(value)) {
      return SensitiveDataCipherResult.success(value);
    }
    if (_secureStorage == null) {
      if (!_loggedSecureStorageUnavailable) {
        _loggedSecureStorageUnavailable = true;
        Zap.log(
          'SensitiveDataCipherService: secure storage unavailable; skipping sensitive persistence.',
        );
      }
      return const SensitiveDataCipherResult.failure(
        errorCode: 'secure-storage-unavailable',
      );
    }
    try {
      final payload = await _encryptPayload(value);
      return SensitiveDataCipherResult.success(
        '$_ciphertextPrefix${base64UrlEncode(utf8.encode(jsonEncode(payload)))}',
      );
    } on Object {
      return const SensitiveDataCipherResult.failure(
        errorCode: 'encryption-failed',
      );
    }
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
    } catch (error) {
      Zap.log('SensitiveDataCipherService: decrypt failed ($error)');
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

    final stored = await _secureStorage?.read(_masterKeyStorageKey) ??
        await _secureStorage?.read(_legacyMasterKeyStorageKey);
    if (stored != null && stored.isNotEmpty) {
      final decoded = base64Url.decode(stored);
      await _secureStorage?.write(_masterKeyStorageKey, stored);
      _cachedMasterKey = decoded;
      return decoded;
    }

    final generated = List<int>.generate(32, (_) => _random.nextInt(256));
    final secureStorage = _secureStorage;
    if (secureStorage != null) {
      await secureStorage.write(
        _masterKeyStorageKey,
        base64UrlEncode(generated),
      );
    }
    _cachedMasterKey = generated;
    return generated;
  }
}

class SensitiveDataCipherResult {
  const SensitiveDataCipherResult._({
    required this.ok,
    this.value,
    this.errorCode,
  });

  const SensitiveDataCipherResult.success(String value)
      : this._(ok: true, value: value);

  const SensitiveDataCipherResult.failure({required String errorCode})
      : this._(ok: false, errorCode: errorCode);

  final bool ok;
  final String? value;
  final String? errorCode;
}
