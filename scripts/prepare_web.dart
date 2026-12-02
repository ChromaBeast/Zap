import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';

/// Generates browser database assets for the packages resolved by pub.
Future<void> main() async {
  try {
    final sqliteVersion = await packageVersion('sqlite3', 'wasm.dart');
    final driftVersion = await packageVersion('drift', 'drift.dart');
    final release = Uri.https('api.github.com',
        '/repos/simolus3/sqlite3.dart/releases/tags/sqlite3-$sqliteVersion');
    final metadata = jsonDecode(utf8.decode(await download(release)))
        as Map<String, dynamic>;
    final asset = (metadata['assets'] as List)
        .cast<Map<String, dynamic>>()
        .singleWhere((asset) => asset['name'] == 'sqlite3.wasm');
    final digest = asset['digest'] as String?;
    if (digest == null || !digest.startsWith('sha256:')) {
      throw StateError('Official SQLite release has no SHA-256 asset digest.');
    }
    final target = File('web/sqlite3.wasm');
    var bytes = target.existsSync() ? await target.readAsBytes() : <int>[];
    if ('sha256:${sha256.convert(bytes)}' != digest) {
      bytes =
          await download(Uri.parse(asset['browser_download_url'] as String));
    }
    validateWasm(bytes, digest);
    await target.writeAsBytes(bytes, flush: true);
    final compiler = await Process.start(
        Platform.resolvedExecutable,
        [
          'compile',
          'js',
          '-O2',
          'web/drift_worker.dart',
          '-o',
          'web/drift_worker.dart.js',
        ],
        mode: ProcessStartMode.inheritStdio);
    if (await compiler.exitCode != 0) {
      throw StateError('Drift worker compilation failed.');
    }
    await File('web/drift_assets.json').writeAsString(
      const JsonEncoder.withIndent('  ').convert({
        'drift': driftVersion,
        'sqlite3': sqliteVersion,
        'sqlite3WasmSha256': digest.substring(7),
        'sqlite3WasmSource': asset['browser_download_url'],
      }),
    );
    stdout.writeln('Browser database assets ready: Drift $driftVersion, '
        'SQLite $sqliteVersion.');
  } catch (error) {
    stderr.writeln('Browser asset setup failed: $error');
    exitCode = 1;
  }
}

Future<String> packageVersion(String package, String library) async {
  final uri =
      await Isolate.resolvePackageUri(Uri.parse('package:$package/$library'));
  if (uri == null) throw StateError('Run flutter pub get to resolve $package.');
  final manifest =
      await File.fromUri(uri.resolve('../pubspec.yaml')).readAsString();
  final match =
      RegExp(r'^version:\s*([^\s]+)', multiLine: true).firstMatch(manifest);
  if (match == null) throw StateError('Missing version for resolved $package.');
  return match.group(1)!;
}

void validateWasm(List<int> bytes, String digest) {
  if (bytes.length < 8 ||
      bytes[0] != 0 ||
      bytes[1] != 97 ||
      bytes[2] != 115 ||
      bytes[3] != 109 ||
      'sha256:${sha256.convert(bytes)}' != digest) {
    throw StateError('SQLite WebAssembly header or SHA-256 checksum mismatch.');
  }
}

Future<List<int>> download(Uri uri) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 30);
  try {
    final request = await client.getUrl(uri);
    request.headers.set(HttpHeaders.userAgentHeader, 'Zap-browser-asset-setup');
    // CI runners share IPs and hit the anonymous GitHub API rate limit.
    final token = Platform.environment['GITHUB_TOKEN'];
    if (uri.host == 'api.github.com' && token != null && token.isNotEmpty) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
    final response = await request.close().timeout(const Duration(seconds: 60));
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('HTTP ${response.statusCode}', uri: uri);
    }
    return await response
        .fold<List<int>>(<int>[], (bytes, chunk) => bytes..addAll(chunk));
  } finally {
    client.close(force: true);
  }
}
