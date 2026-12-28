import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'app_update_version.dart';
import 'desktop_update_release.dart';

abstract interface class DesktopUpdateBackend {
  bool get configured;
  Future<DesktopUpdateRelease?> check(AppVersion installed);
  Future<String> download(
      DesktopUpdateRelease release, void Function(double) onProgress);
  Future<void> install(String installerPath);
}

class DesktopUpdateClient implements DesktopUpdateBackend {
  DesktopUpdateClient({
    required this.feed,
    required this.publicKey,
    required this.launchInstaller,
    this.platform = 'windows-x64',
    HttpClient Function()? httpClientFactory,
    Future<Directory> Function()? tempDirectory,
    this.readNewestSeen,
    this.saveNewestSeen,
  })  : _httpClientFactory = httpClientFactory ?? HttpClient.new,
        _tempDirectory = tempDirectory ?? getTemporaryDirectory;

  final Uri feed;
  final String publicKey;
  final String platform;
  final Future<void> Function(String) launchInstaller;

  /// The newest version this device has seen in a verified feed. Without them
  /// a replayed older feed looks like "no update available".
  final String? Function()? readNewestSeen;
  final Future<void> Function(String)? saveNewestSeen;
  final HttpClient Function() _httpClientFactory;
  final Future<Directory> Function() _tempDirectory;
  final Map<String, DesktopUpdateRelease> _verifiedDownloads = {};

  @override
  bool get configured =>
      publicKey.isNotEmpty && feed.scheme == 'https' && feed.host.isNotEmpty;

  Future<HttpClientResponse> _get(HttpClient client, Uri uri) async {
    for (var redirects = 0; redirects < 6; redirects++) {
      if (uri.scheme != 'https' || uri.userInfo.isNotEmpty) {
        throw const HttpException('Insecure update URL');
      }
      final request =
          await client.getUrl(uri).timeout(const Duration(seconds: 15));
      request.followRedirects = false;
      request.headers.set(HttpHeaders.userAgentHeader, 'Zap-Updater');
      final response =
          await request.close().timeout(const Duration(seconds: 15));
      if ([301, 302, 303, 307, 308].contains(response.statusCode)) {
        final location = response.headers.value(HttpHeaders.locationHeader);
        if (location == null) throw const HttpException('Missing redirect');
        uri = uri.resolve(location);
        // Do not read arbitrary redirect bodies into memory.
        continue;
      }
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('Update server returned ${response.statusCode}');
      }
      return response;
    }
    throw const HttpException('Too many update redirects');
  }

  @override
  Future<DesktopUpdateRelease?> check(AppVersion installed) async {
    if (!configured) throw StateError('Update signing key is not configured');
    final client = _httpClientFactory()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      return await (() async {
        final response = await _get(client, feed);
        final bytes = <int>[];
        await for (final chunk in response) {
          if (bytes.length + chunk.length > 128 * 1024) {
            throw const FormatException('Update feed is too large');
          }
          bytes.addAll(chunk);
        }
        final release = await DesktopUpdateRelease.verify(bytes,
            publicKey: publicKey, expectedPlatform: platform);
        await _rejectReplayedFeed(release.version);
        return release.version.isNewerThan(installed) ? release : null;
      })()
          .timeout(const Duration(seconds: 30));
    } finally {
      client.close(force: true);
    }
  }

  /// A feed is signed for good, so an old one still verifies. Refuse one that
  /// offers less than an earlier check already saw.
  Future<void> _rejectReplayedFeed(AppVersion offered) async {
    final saved = readNewestSeen?.call();
    if (saved != null) {
      final newest = AppVersion.parse(saved);
      if (offered.isOlderThan(newest)) {
        throw const FormatException('Update feed is older than one seen before');
      }
      if (!offered.isNewerThan(newest)) return;
    }
    await saveNewestSeen?.call(offered.toString());
  }

  @override
  Future<String> download(
      DesktopUpdateRelease release, void Function(double) onProgress) async {
    final root = await _tempDirectory();
    final directory = await root.createTemp('zap-update-');
    final file = File(p.join(directory.path,
        platform == 'macos-universal' ? 'Zap-Update.zip' : 'Zap-Setup.exe'));
    final client = _httpClientFactory()
      ..connectionTimeout = const Duration(seconds: 15);
    var verified = false;
    try {
      {
        final response = await _get(client, release.url);
        if (response.contentLength >= 0 &&
            response.contentLength != release.size) {
          throw const FormatException('Installer size does not match');
        }
        final sink = file.openWrite();
        var received = 0;
        final elapsed = Stopwatch()..start();
        Stream<List<int>> checkedChunks() async* {
          await for (final chunk
              in response.timeout(const Duration(seconds: 30))) {
            received += chunk.length;
            if (received > release.size ||
                elapsed.elapsed > const Duration(minutes: 15)) {
              throw const FormatException('Installer download exceeded limits');
            }
            onProgress(received / release.size);
            yield chunk;
          }
        }

        try {
          await sink.addStream(checkedChunks());
          await sink.flush();
        } finally {
          // addStream closes its consumer on a stream error. Preserve the
          // verification/transport error if closing that sink also fails.
          try {
            await sink.close();
          } catch (_) {}
        }
        if (received != release.size ||
            (await sha256.bind(file.openRead()).first).toString() !=
                release.sha256) {
          throw const FormatException('Installer verification failed');
        }
      }
      verified = true;
      _verifiedDownloads[file.path] = release;
      return file.path;
    } finally {
      client.close(force: true);
      if (!verified) await directory.delete(recursive: true);
    }
  }

  @override
  Future<void> install(String installerPath) async {
    final release = _verifiedDownloads[installerPath];
    final file = File(installerPath);
    if (release == null ||
        await file.length() != release.size ||
        (await sha256.bind(file.openRead()).first).toString() !=
            release.sha256) {
      throw const FormatException(
          'Installer verification failed before launch');
    }
    await launchInstaller(installerPath);
  }
}
