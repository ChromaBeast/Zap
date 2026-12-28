part of 'offline_nearby_service.dart';

extension OfflineNearbyReceivePaths on OfflineNearbyService {
  Future<_OfflineNearbyReceiveResolution> _resolveReceiveResolution(
    _OfflineNearbyAcceptedRequest accepted,
    _OfflineNearbyRequestFile file,
  ) async {
    final defaultDir = await getZapDownloadDirectory();
    final destinationDirectory = accepted.destinationDirectory.isNotEmpty
        ? accepted.destinationDirectory
        : defaultDir.path;
    final relativePath = TransportTransferSupport.buildSafeRelativePath(
      relativePath: file.relativePath,
      fileName: file.fileName,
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
    final tempName =
        TransferStringUtils.sanitizeFilename('${file.transferId}.part');
    return _OfflineNearbyReceiveResolution(
      destinationDirectory: destinationDirectory,
      duplicatePolicy: accepted.duplicatePolicy,
      relativePath: relativePath,
      tempPath: p.join(tempDir.path, tempName),
      expectedSha256: file.sha256,
    );
  }

  /// Where the file goes. Under the rename policy the path is claimed: an empty
  /// file of ours is there, for the received one to replace.
  Future<String> _resolveFinalPath(
      _OfflineNearbyReceiveResolution resolution) async {
    final basePath = p.join(
      resolution.destinationDirectory,
      p.joinAll(p.posix.split(resolution.relativePath)),
    );
    if (resolution.duplicatePolicy != DuplicateNamePolicy.rename) {
      return basePath;
    }
    return TransportTransferSupport.claimAvailablePath(basePath);
  }

  /// Checks the received file and moves it into place. `saved` is false when a
  /// file with that name was already there and stays, so `path` is not ours.
  Future<({String path, bool saved})> _finalizeIncomingUpload(
    _OfflineNearbyAcceptedRequest accepted,
    _OfflineNearbyRequestFile file,
    _OfflineNearbyReceiveResolution resolution,
  ) async {
    final tempFile = File(resolution.tempPath);
    if (resolution.expectedSha256 != null) {
      final actualSha256 = resolution.streamedSha256 ??
          await TransferChecksum.sha256ForFilePath(tempFile.path);
      if (actualSha256 != resolution.expectedSha256) {
        if (await tempFile.exists()) await tempFile.delete();
        throw StateError('Integrity verification failed for ${file.fileName}.');
      }
    }
    // Resolved after the slow hash, so a file saved meanwhile is not replaced.
    final finalFile = File(await _resolveFinalPath(resolution));
    if (resolution.duplicatePolicy == DuplicateNamePolicy.skip &&
        !await TransportTransferSupport.claimFile(finalFile)) {
      if (await tempFile.exists()) await tempFile.delete();
      return (path: finalFile.path, saved: false);
    }
    await quarantineReceivedFile(tempFile.path);
    await finalFile.parent.create(recursive: true);
    if (resolution.duplicatePolicy == DuplicateNamePolicy.replace &&
        await finalFile.exists()) {
      await finalFile.delete();
    }
    try {
      await tempFile.rename(finalFile.path);
    } catch (_) {
      try {
        await tempFile.copy(finalFile.path);
      } catch (_) {
        // Leave no empty or partial file under the claimed name.
        await _deleteIfPresent(finalFile);
        rethrow;
      }
      if (await tempFile.exists()) await tempFile.delete();
    }
    return (path: finalFile.path, saved: true);
  }
}
