import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/shared/services/system/storage/encrypted_local_storage_service.dart';
import 'package:zap/shared/services/system/storage/secure_storage_service.dart';

import '../../../get_storage_test_support.dart';

class _Keys extends Fake implements SecureStorageService {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

void main() {
  late GetStorage storage;
  late _Keys keys;
  late EncryptedLocalStorageService service;
  setUp(() async {
    storage = await initTestStorage('encrypted_storage');
    keys = _Keys();
    service =
        EncryptedLocalStorageService(storage: storage, secureStorage: keys);
  });

  test('JSON is encrypted on disk and readable after service reconstruction',
      () async {
    await service.writeJson('profile', {
      'name': 'private',
      'ids': [1, 2]
    });
    final raw = storage.read<Map>('profile')!;
    expect(raw.keys, containsAll(['v', 'n', 'c', 'm']));
    expect(jsonEncode(raw), isNot(contains('private')));
    service =
        EncryptedLocalStorageService(storage: storage, secureStorage: keys);
    expect(await service.readJson('profile'), {
      'name': 'private',
      'ids': [1, 2]
    });
    await service.remove('profile');
    expect(await service.readJson('profile'), isNull);
  });

  test('encryption uses fresh nonces and preserves existing encoded values',
      () async {
    final first = await service.encryptString('secret');
    final second = await service.encryptString('secret');
    expect(first, isNot(second));
    expect(service.isEncryptedString(first), isTrue);
    expect(await service.decryptString(first), 'secret');
    expect(await service.encryptString(first), first);
    expect(await service.encryptString(''), '');
    expect(
        await service.decryptString('legacy plain text'), 'legacy plain text');
  });

  test('legacy master key migrates without losing decryption compatibility',
      () async {
    keys.values['AppResources.storage.master_key.v1'] =
        base64UrlEncode(List.generate(32, (i) => i));
    final encrypted = await service.encryptString('saved data');
    expect(keys.values['Zap.storage.master_key.v1'],
        keys.values['AppResources.storage.master_key.v1']);
    keys.values.remove('AppResources.storage.master_key.v1');
    service =
        EncryptedLocalStorageService(storage: storage, secureStorage: keys);
    expect(await service.decryptString(encrypted), 'saved data');
  });

  test('corrupt strings fail closed to original value and invalid JSON is null',
      () async {
    for (final encoded in [
      'bad-base64!',
      base64UrlEncode(utf8.encode('[]')),
      base64UrlEncode(utf8.encode('{"v":9}'))
    ]) {
      final value = 'enc:v1:$encoded';
      expect(await service.decryptString(value), value);
    }
    await storage.write('invalid', {'v': 2});
    expect(await service.readJson('invalid'), isNull);
    final encrypted = await service.encryptString('secret');
    final payload = jsonDecode(utf8.decode(
        base64Url.decode(encrypted.substring('enc:v1:'.length)))) as Map;
    payload['m'] = base64UrlEncode(List.filled(16, 0));
    final corrupt =
        'enc:v1:${base64UrlEncode(utf8.encode(jsonEncode(payload)))}';
    expect(await service.decryptString(corrupt), corrupt);
  });
}
