import 'dart:io';

import 'package:zap/shared/utils/macos_quarantine.dart';
import 'package:zap/shared/utils/transfer_checksum.dart';

/// Moves a received temp file to [finalPath] only after it verifies.
///
/// The checksum runs on the temp file before the destination is touched, and
/// an existing destination is kept as a backup until the move succeeds, so a
/// corrupt or failed transfer never costs the user the file it would replace.
/// Pass [actualSha256] when the digest was already computed while receiving,
/// to skip re-reading the whole file.
Future<String> replaceWithVerifiedFile({
  required String tempPath,
  required String finalPath,
  String? expectedSha256,
  String? actualSha256,
}) async {
  final tempFile = File(tempPath);
  final finalFile = File(finalPath);
  if (expectedSha256 != null && expectedSha256.isNotEmpty) {
    final actual =
        actualSha256 ?? await TransferChecksum.sha256ForFilePath(tempPath);
    if (actual?.toLowerCase() != expectedSha256.toLowerCase()) {
      throw StateError('Checksum verification failed.');
    }
  }
  await quarantineReceivedFile(tempPath);
  await finalFile.parent.create(recursive: true);
  final backup = File('$finalPath.zap-backup');
  final hadExisting = await finalFile.exists();
  if (hadExisting) await finalFile.rename(backup.path);
  try {
    try {
      await tempFile.rename(finalPath);
    } on FileSystemException {
      await tempFile.copy(finalPath);
      if (await tempFile.exists()) await tempFile.delete();
    }
  } catch (_) {
    if (hadExisting && await backup.exists()) {
      if (await finalFile.exists()) await finalFile.delete();
      await backup.rename(finalPath);
    }
    rethrow;
  }
  if (hadExisting && await backup.exists()) await backup.delete();
  return finalPath;
}
