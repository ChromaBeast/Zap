import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'app_update_version.dart';

class DesktopUpdateRelease {
  const DesktopUpdateRelease({
    required this.version,
    required this.url,
    required this.sha256,
    required this.size,
    required this.notes,
    this.platform = 'windows-x64',
  });

  final AppVersion version;
  final Uri url;
  final String sha256;
  final int size;
  final String notes;
  final String platform;

  static const maxInstallerSize = 1024 * 1024 * 1024;

  /// Verify the exact payload bytes before trusting URLs, versions or hashes.
  static Future<DesktopUpdateRelease> verify(
    List<int> envelopeBytes, {
    required String publicKey,
    String expectedPlatform = 'windows-x64',
  }) async {
    final envelope = jsonDecode(utf8.decode(envelopeBytes));
    if (envelope is! Map || envelope['schema'] != 1) {
      throw const FormatException('Unsupported update feed');
    }
    final payload = base64Decode(envelope['payload'] as String);
    final keyBytes = base64Decode(publicKey);
    final signatureBytes = base64Decode(envelope['signature'] as String);
    if (keyBytes.length != 32 ||
        signatureBytes.length != 64 ||
        !await Ed25519().verify(payload,
            signature: Signature(signatureBytes,
                publicKey:
                    SimplePublicKey(keyBytes, type: KeyPairType.ed25519)))) {
      throw const FormatException('Update signature is invalid');
    }
    final data = jsonDecode(utf8.decode(payload)) as Map<String, dynamic>;
    final version = AppVersion.parse(data['version'] as String);
    final url = Uri.parse(data['url'] as String);
    final hash = data['sha256'] as String;
    final size = data['size'] as int;
    final notes = data['notes'] as String? ?? '';
    final extension = expectedPlatform == 'macos-universal' ? '.zip' : '.exe';
    if (!['windows-x64', 'macos-universal'].contains(expectedPlatform) ||
        data['platform'] != expectedPlatform ||
        version.hasPreRelease ||
        url.scheme != 'https' ||
        url.host.isEmpty ||
        url.userInfo.isNotEmpty ||
        url.fragment.isNotEmpty ||
        !url.path.endsWith(extension) ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(hash) ||
        size <= 0 ||
        size > maxInstallerSize ||
        notes.length > 16000) {
      throw const FormatException('Invalid desktop update release');
    }
    return DesktopUpdateRelease(
        version: version,
        url: url,
        sha256: hash,
        size: size,
        notes: notes,
        platform: expectedPlatform);
  }
}
