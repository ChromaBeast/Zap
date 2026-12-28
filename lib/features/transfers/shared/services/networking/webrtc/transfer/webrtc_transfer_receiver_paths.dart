part of '../webrtc_manager.dart';

class _IncomingReceiveResolution {
  const _IncomingReceiveResolution({
    required this.destinationDirectory,
    required this.duplicatePolicy,
    required this.relativePath,
    required this.tempPath,
    this.expectedSha256,
  });

  final String destinationDirectory;
  final DuplicateNamePolicy duplicatePolicy;
  final String relativePath;
  final String tempPath;
  final String? expectedSha256;
}

class _IncomingFinalizeDecision {
  const _IncomingFinalizeDecision({
    required this.finalPath,
    this.skipped = false,
  });

  final String finalPath;
  final bool skipped;
}

ReceivePreferencesService? _registeredReceivePreferences() =>
    Zap.isRegistered<ReceivePreferencesService>()
        ? Zap.find<ReceivePreferencesService>()
        : null;

Future<_IncomingReceiveResolution> _resolveIncomingReceiveResolution(
  WebRTCManager manager, {
  WebRTCTransferSession? session,
}) async {
  final targetSession = session ?? manager._session;
  final receivePrefs = _registeredReceivePreferences()!;
  final pendingPlan = receivePrefs.pendingPlan;
  // A plan entry applies only to its own file, so a stale plan never renames
  // a later file or holds it to another file's checksum.
  final plannedFile =
      pendingPlan?.fileForTransfer(targetSession.incomingTransferId) ??
          pendingPlan?.files
              .where((file) =>
                  file.transferId == null &&
                  file.size == targetSession.expectedSize &&
                  file.fileName == targetSession.incomingFileName)
              .firstOrNull;
  final defaultDir = await getZapDownloadDirectory();
  final destinationDirectory =
      pendingPlan?.destinationDirectory.isNotEmpty == true
          ? pendingPlan!.destinationDirectory
          : defaultDir.path;
  final duplicatePolicy =
      pendingPlan?.duplicatePolicy ?? receivePrefs.duplicatePolicy;
  final incomingFileName = targetSession.incomingFileName ?? 'incoming_file';
  // Only the folders come from the relative path; the file keeps the name that
  // was approved.
  final relativePath = TransferStringUtils.sanitizeRelativePath(
    plannedFile?.relativePath ?? targetSession.incomingRelativePath,
    fileName: incomingFileName,
  );
  var tempDir = Directory(p.join(destinationDirectory, '.zap-temp'));
  try {
    if (!await tempDir.exists()) {
      await tempDir.create(recursive: true);
    }
  } catch (_) {
    tempDir = Directory(p.join(destinationDirectory, 'zap_temp'));
    try {
      if (!await tempDir.exists()) {
        await tempDir.create(recursive: true);
      }
    } catch (_) {
      tempDir = Directory(p.join(Directory.systemTemp.path, 'zap_temp'));
      await tempDir.create(recursive: true).catchError((_) => tempDir);
    }
  }
  final tempName = TransferStringUtils.sanitizeFilename(
    '${targetSession.incomingTransferId ?? incomingFileName}.part',
  );

  return _IncomingReceiveResolution(
    destinationDirectory: destinationDirectory,
    duplicatePolicy: duplicatePolicy,
    relativePath: relativePath,
    tempPath: p.join(tempDir.path, tempName),
    expectedSha256: plannedFile?.sha256 ?? targetSession.incomingSha256,
  );
}

Future<_IncomingFinalizeDecision> _resolveIncomingFinalizeDecision(
  _IncomingReceiveResolution resolution,
) async {
  final finalPath = p.join(
    resolution.destinationDirectory,
    p.joinAll(p.posix.split(resolution.relativePath)),
  );
  final target = File(finalPath);
  final exists = await target.exists();
  if (!exists) {
    return _IncomingFinalizeDecision(finalPath: finalPath);
  }

  switch (resolution.duplicatePolicy) {
    case DuplicateNamePolicy.replace:
      return _IncomingFinalizeDecision(finalPath: finalPath);
    case DuplicateNamePolicy.skip:
      return _IncomingFinalizeDecision(finalPath: finalPath, skipped: true);
    case DuplicateNamePolicy.rename:
      return _IncomingFinalizeDecision(
        finalPath: await _uniqueIncomingPath(finalPath),
      );
  }
}

Future<String> _uniqueIncomingPath(String basePath) async {
  final directory = p.dirname(basePath);
  final extension = p.extension(basePath);
  final baseName = p.basenameWithoutExtension(basePath);
  var suffix = 1;
  var candidate = basePath;

  while (await File(candidate).exists()) {
    candidate = p.join(directory, '$baseName ($suffix)$extension');
    suffix += 1;
  }

  return candidate;
}
