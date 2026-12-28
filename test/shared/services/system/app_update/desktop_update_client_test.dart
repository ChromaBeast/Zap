import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:cryptography/cryptography.dart' show Ed25519;
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/services/system/app_update/app_update_version.dart';
import 'package:zap/shared/services/system/app_update/desktop_update_client.dart';
import 'package:zap/shared/services/system/app_update/desktop_update_release.dart';

class _Client extends Fake implements HttpClient {
  _Client(this.responses);
  final List<_Response> responses;
  @override
  set connectionTimeout(Duration? value) {}
  @override
  Future<HttpClientRequest> getUrl(Uri uri) async =>
      _Request(responses.removeAt(0));
  @override
  void close({bool force = false}) {}
}

class _Request extends Fake implements HttpClientRequest {
  _Request(this.response);
  final _Response response;
  @override
  set followRedirects(bool value) {}
  @override
  HttpHeaders get headers => _Headers();
  @override
  Future<HttpClientResponse> close() async => response;
}

class _Headers extends Fake implements HttpHeaders {
  _Headers([this.location]);
  final String? location;
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}
  @override
  String? value(String name) =>
      name == HttpHeaders.locationHeader ? location : null;
}

class _Response extends Stream<List<int>> implements HttpClientResponse {
  _Response(this.bytes, {this.statusCode = 200, this.location})
      : contentLength = -1;
  final List<int> bytes;
  final String? location;
  @override
  final int statusCode;
  @override
  final int contentLength;
  @override
  HttpHeaders get headers => _Headers(location);
  @override
  StreamSubscription<List<int>> listen(void Function(List<int>)? onData,
          {Function? onError, void Function()? onDone, bool? cancelOnError}) =>
      Stream.value(bytes).listen(onData,
          onError: onError, onDone: onDone, cancelOnError: cancelOnError);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late Directory directory;
  const bytes = [1, 2, 3];
  DesktopUpdateRelease release({String? hash, int size = 3}) =>
      DesktopUpdateRelease(
        version: AppVersion.parse('1.2.0+2'),
        url: Uri.parse('https://example.com/setup.exe'),
        sha256: hash ?? sha256.convert(bytes).toString(),
        size: size,
        notes: '',
      );
  DesktopUpdateClient client(List<_Response> responses,
          {Future<void> Function(String)? launch}) =>
      DesktopUpdateClient(
        feed: Uri.parse('https://example.com/windows-update.json'),
        publicKey: 'configured',
        launchInstaller: launch ?? (_) async {},
        httpClientFactory: () => _Client(responses),
        tempDirectory: () async => directory,
      );
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('zap-test-');
  });
  tearDown(() async {
    await directory.delete(recursive: true);
  });

  Future<({String publicKey, List<int> feed})> signedFeed() async {
    final algorithm = Ed25519();
    final key = await algorithm.newKeyPair();
    final payload = utf8.encode(jsonEncode({
      'version': '1.2.0+2',
      'platform': 'windows-x64',
      'url': 'https://example.com/setup.exe',
      'sha256': sha256.convert(bytes).toString(),
      'size': 3,
      'notes': '',
    }));
    final signature = await algorithm.sign(payload, keyPair: key);
    return (
      publicKey: base64Encode((await key.extractPublicKey()).bytes),
      feed: utf8.encode(jsonEncode({
        'schema': 1,
        'payload': base64Encode(payload),
        'signature': base64Encode(signature.bytes)
      })),
    );
  }

  test('detects a newer signed build and rejects equal or older versions',
      () async {
    final signed = await signedFeed();
    for (final version in ['1.2.0+1', '1.2.0+2', '2.0.0+3']) {
      final backend = DesktopUpdateClient(
        feed: Uri.parse('https://example.com/feed.json'),
        publicKey: signed.publicKey,
        launchInstaller: (_) async {},
        httpClientFactory: () => _Client([_Response(signed.feed)]),
      );
      final latest = await backend.check(AppVersion.parse(version));
      expect(latest != null, version == '1.2.0+1');
    }
  });

  test('remembers the newest feed and refuses an older one', () async {
    final signed = await signedFeed();
    final installed = AppVersion.parse('1.0.0+1');
    String? newest;
    final backend = DesktopUpdateClient(
      feed: Uri.parse('https://example.com/feed.json'),
      publicKey: signed.publicKey,
      launchInstaller: (_) async {},
      httpClientFactory: () => _Client([_Response(signed.feed)]),
      readNewestSeen: () => newest,
      saveNewestSeen: (version) async => newest = version,
    );

    expect(await backend.check(installed), isNotNull);
    expect(newest, '1.2.0+2');
    // The same feed again is fine.
    expect(await backend.check(installed), isNotNull);

    newest = '1.3.0+4';
    await expectLater(backend.check(installed), throwsFormatException);
    expect(newest, '1.3.0+4');
  });

  test('verified bytes are downloaded and may be installed', () async {
    var launched = false;
    final backend = client([_Response(bytes)], launch: (_) async {
      launched = true;
    });
    final path = await backend.download(release(), (_) {});
    expect(await File(path).readAsBytes(), bytes);
    await backend.install(path);
    expect(launched, isTrue);
  });
  test('Mac downloads a verified ZIP and hands it to the native installer',
      () async {
    String? installed;
    final backend = DesktopUpdateClient(
      platform: 'macos-universal',
      feed: Uri.parse('https://example.com/macos-update.json'),
      publicKey: 'configured',
      launchInstaller: (path) async {
        installed = path;
      },
      httpClientFactory: () => _Client([_Response(bytes)]),
      tempDirectory: () async => directory,
    );
    final path = await backend.download(
        DesktopUpdateRelease(
          version: AppVersion.parse('1.2.0+2'),
          platform: 'macos-universal',
          url: Uri.parse('https://example.com/Zap.zip'),
          sha256: sha256.convert(bytes).toString(),
          size: bytes.length,
          notes: '',
        ),
        (_) {});
    expect(path.endsWith('.zip'), isTrue);
    await backend.install(path);
    expect(installed, path);
  });
  test('corrupt installer is removed and cannot be launched', () async {
    final backend = client([
      _Response([1, 2, 4])
    ]);
    await expectLater(
        backend.download(release(), (_) {}), throwsFormatException);
    expect(await directory.list().toList(), isEmpty);
  });
  test('truncated installer is rejected and removed', () async {
    await expectLater(
        client([
          _Response([1, 2])
        ]).download(release(), (_) {}),
        throwsFormatException);
    expect(await directory.list().toList(), isEmpty);
  });
  test('oversized installer is rejected and removed', () async {
    await expectLater(
        client([
          _Response([1, 2, 3, 4])
        ]).download(release(), (_) {}),
        throwsFormatException);
    expect(await directory.list().toList(), isEmpty);
  });
  test('tampering after download is rejected before installer launch',
      () async {
    var launched = false;
    final backend = client([_Response(bytes)], launch: (_) async {
      launched = true;
    });
    final path = await backend.download(release(), (_) {});
    await File(path).writeAsBytes([9, 9, 9]);
    await expectLater(backend.install(path), throwsFormatException);
    expect(launched, isFalse);
  });
  test('rejects redirects from HTTPS to HTTP', () async {
    final backend = client([
      _Response([], statusCode: 302, location: 'http://example.com/setup.exe')
    ]);
    await expectLater(
        backend.download(release(), (_) {}), throwsA(isA<HttpException>()));
  });
  test('follows GitHub HTTPS asset redirects', () async {
    final backend = client([
      _Response([],
          statusCode: 302,
          location: 'https://release-assets.githubusercontent.com/setup.exe'),
      _Response(bytes)
    ]);
    expect(await File(await backend.download(release(), (_) {})).readAsBytes(),
        bytes);
  });
  test('network error keeps installer from being launched', () async {
    await expectLater(
        client([_Response([], statusCode: 404)]).download(release(), (_) {}),
        throwsA(isA<HttpException>()));
  });
}
