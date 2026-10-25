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

Future<_IncomingReceiveResolution> _resolveIncomingReceiveResolution(
  WebRTCManager manager, {
  WebRTCTransferSession? session,
}) async {
  final targetSession = session ?? manager._session;
  final receivePrefs = Zap.find<ReceivePreferencesService>();
  final pendingPlan = receivePrefs.pendingPlan;
  final plannedFile =
      pendingPlan?.fileForTransfer(targetSession.incomingTransferId) ??
          (pendingPlan?.files.length == 1 ? pendingPlan?.files.first : null);
  final defaultDir = await getZapDownloadDirectory();
  final destinationDirectory =
      pendingPlan?.destinationDirectory.isNotEmpty == true
          ? pendingPlan!.destinationDirectory
          : defaultDir.path;
  final duplicatePolicy =
      pendingPlan?.duplicatePolicy ?? receivePrefs.duplicatePolicy;
  final fallbackFileName = targetSession.incomingFileName ?? 'incoming_file';
  final relativePath = _sanitizeIncomingRelativePath(
    plannedFile?.relativePath ?? targetSession.incomingRelativePath,
    fallbackFileName: fallbackFileName,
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
    '${targetSession.incomingTransferId ?? fallbackFileName}.part',
  );

  return _IncomingReceiveResolution(
    destinationDirectory: destinationDirectory,
    duplicatePolicy: duplicatePolicy,
    relativePath: relativePath,
    tempPath: p.join(tempDir.path, tempName),
    expectedSha256: plannedFile?.sha256 ?? targetSession.incomingSha256,
  );
}

String _sanitizeIncomingRelativePath(
  String? relativePath, {
  required String fallbackFileName,
}) {
  final segments = p.posix
      .split(relativePath ?? '')
      .map(TransferStringUtils.sanitizeFilename)
      .where((part) => part.isNotEmpty && part != '.' && part != '..')
      .toList();
  if (segments.isEmpty) {
    return TransferStringUtils.sanitizeFilename(fallbackFileName);
  }
  return p.joinAll(segments);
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
