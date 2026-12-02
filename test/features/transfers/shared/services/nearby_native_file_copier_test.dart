import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_file_copier.dart';

class _Nearby extends Fake implements Nearby {
  bool copies = true;
  @override
  Future<bool> copyFileAndDeleteOriginal(
      String sourceUri, String destinationFilepath) async {
    if (!copies) return false;
    await File(sourceUri).copy(destinationFilepath);
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('zap/nearby_copy');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  NearbyNativeFileCopier native() => NearbyNativeFileCopier(
      nearby: _Nearby(), channel: channel, useNativeCopy: true);

  test('native copy returns the one-pass digest', () async {
    MethodCall? seen;
    messenger.setMockMethodCallHandler(channel, (call) async {
      seen = call;
      return 'abc123';
    });
    expect(await native().copyAndHash('content://x', '/dst'), 'abc123');
    expect(seen!.method, 'copyAndHash');
    expect(seen!.arguments,
        {'sourceUri': 'content://x', 'destinationPath': '/dst'});
  });

  test('native copy surfaces platform failures', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: 'copy-failed', message: 'disk full');
    });
    expect(native().copyAndHash('content://x', '/dst'),
        throwsA(isA<PlatformException>()));
  });

  test('native copy without a digest is a failure', () async {
    messenger.setMockMethodCallHandler(channel, (call) async => null);
    expect(native().copyAndHash('content://x', '/dst'),
        throwsA(isA<StateError>()));
  });

  test('discard deletes through the native content resolver', () async {
    MethodCall? seen;
    messenger.setMockMethodCallHandler(channel, (call) async {
      seen = call;
      return null;
    });
    await native().discard('content://x');
    expect(seen!.method, 'discard');
    expect(seen!.arguments, {'sourceUri': 'content://x'});
  });

  group('fallback', () {
    late Directory dir;
    setUp(() async => dir = await Directory.systemTemp.createTemp('copier'));
    tearDown(() => dir.delete(recursive: true));

    test('copies through the plugin and hashes the copy', () async {
      final source = File('${dir.path}/src')..writeAsBytesSync([1, 2, 3]);
      final copier = NearbyNativeFileCopier(
          nearby: _Nearby(), channel: channel, useNativeCopy: false);
      expect(await copier.copyAndHash(source.path, '${dir.path}/dst'),
          sha256.convert([1, 2, 3]).toString());
    });

    test('a plugin copy that returns false is a failure', () async {
      final copier = NearbyNativeFileCopier(
          nearby: _Nearby()..copies = false,
          channel: channel,
          useNativeCopy: false);
      expect(copier.copyAndHash('${dir.path}/src', '${dir.path}/dst'),
          throwsA(isA<StateError>()));
    });
  });
}
