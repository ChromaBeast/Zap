import 'dart:convert';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/services/system/app_update/desktop_update_release.dart';

void main() {
  final algorithm = Ed25519();
  late SimpleKeyPair key;
  late String public;
  late Map<String, Object> data;
  setUp(() async {
    key = await algorithm.newKeyPair();
    public = base64Encode((await key.extractPublicKey()).bytes);
    data = {
      'version': '1.2.0+5',
      'platform': 'windows-x64',
      'url':
          'https://github.com/ChromaBeast/Zap-releases/releases/download/v1.2.0/Zap-Setup.exe',
      'sha256': 'a' * 64,
      'size': 1024,
      'notes': 'Release notes',
    };
  });
  Future<List<int>> signed(Map<String, Object> payload) async {
    final bytes = utf8.encode(jsonEncode(payload));
    final signature = await algorithm.sign(bytes, keyPair: key);
    return utf8.encode(jsonEncode({
      'schema': 1,
      'payload': base64Encode(bytes),
      'signature': base64Encode(signature.bytes)
    }));
  }

  test('accepts metadata signed by the pinned public key', () async {
    final release = await DesktopUpdateRelease.verify(await signed(data),
        publicKey: public);
    expect(release.version.toString(), '1.2.0+5');
    expect(release.size, 1024);
  });
  test('accepts a Mac archive only on macOS', () async {
    data['platform'] = 'macos-universal';
    data['url'] = 'https://example.com/Zap-macos-universal.zip';
    final feed = await signed(data);
    final release = await DesktopUpdateRelease.verify(feed,
        publicKey: public, expectedPlatform: 'macos-universal');
    expect(release.platform, 'macos-universal');
    await expectLater(DesktopUpdateRelease.verify(feed, publicKey: public),
        throwsFormatException);
  });
  test('Mac rejects an EXE even when signed for macOS', () async {
    data['platform'] = 'macos-universal';
    await expectLater(
        DesktopUpdateRelease.verify(await signed(data),
            publicKey: public, expectedPlatform: 'macos-universal'),
        throwsFormatException);
  });
  test('Mac rejects a Windows release', () async {
    await expectLater(
        DesktopUpdateRelease.verify(await signed(data),
            publicKey: public, expectedPlatform: 'macos-universal'),
        throwsFormatException);
  });
  test('rejects a signature from a different key', () async {
    final other = await algorithm.newKeyPair();
    await expectLater(
        DesktopUpdateRelease.verify(await signed(data),
            publicKey: base64Encode((await other.extractPublicKey()).bytes)),
        throwsFormatException);
  });
  test('rejects tampering with valid JSON', () async {
    final envelope = jsonDecode(utf8.decode(await signed(data))) as Map;
    data['version'] = '9.0.0+9';
    envelope['payload'] = base64Encode(utf8.encode(jsonEncode(data)));
    await expectLater(
        DesktopUpdateRelease.verify(utf8.encode(jsonEncode(envelope)),
            publicKey: public),
        throwsFormatException);
  });
  for (final invalid in <String, Object>{
    'platform': 'macos-arm64',
    'url': 'http://example.com/setup.exe',
    'sha256': 'invalid',
    'size': 0,
    'version': '1.2.0-beta+5',
  }.entries) {
    test('rejects invalid ${invalid.key} even when signed', () async {
      data[invalid.key] = invalid.value;
      await expectLater(
          DesktopUpdateRelease.verify(await signed(data), publicKey: public),
          throwsFormatException);
    });
  }
}
