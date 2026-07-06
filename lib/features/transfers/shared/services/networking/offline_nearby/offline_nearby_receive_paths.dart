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
    final relativePath = _sanitizeRelativePath(
      file.relativePath,
      fallbackFileName: file.fileName,
    );
    final tempDir = Directory(p.join(destinationDirectory, '.zap-temp'));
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

  String _sanitizeRelativePath(
    String? relativePath, {
    required String fallbackFileName,
  }) {
    final segments = p.posix
        .split(relativePath ?? '')
        .map(TransferStringUtils.sanitizeFilename)
        .where((part) => part.isNotEmpty && part != '.' && part != '..')
        .toList(growable: false);
    if (segments.isEmpty) {
      return TransferStringUtils.sanitizeFilename(fallbackFileName);
    }
    return p.joinAll(segments);
  }

  Future<String> _resolveFinalPath(
      _OfflineNearbyReceiveResolution resolution) async {
    final basePath = p.join(
      resolution.destinationDirectory,
      p.joinAll(p.posix.split(resolution.relativePath)),
    );
    final target = File(basePath);
    if (!await target.exists() ||
        resolution.duplicatePolicy == DuplicateNamePolicy.replace) {
      return basePath;
    }
    if (resolution.duplicatePolicy == DuplicateNamePolicy.skip) {
      return basePath;
    }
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

  Future<String> _finalizeIncomingUpload(
    _OfflineNearbyAcceptedRequest accepted,
    _OfflineNearbyRequestFile file,
    _OfflineNearbyReceiveResolution resolution,
  ) async {
    final tempFile = File(resolution.tempPath);
    final finalPath = await _resolveFinalPath(resolution);
    final finalFile = File(finalPath);
    if (resolution.duplicatePolicy == DuplicateNamePolicy.skip &&
        await finalFile.exists()) {
      if (await tempFile.exists()) await tempFile.delete();
      return finalFile.path;
    }
    await finalFile.parent.create(recursive: true);
    if (resolution.duplicatePolicy == DuplicateNamePolicy.replace &&
        await finalFile.exists()) {
      await finalFile.delete();
    }
    try {
      await tempFile.rename(finalFile.path);
    } catch (_) {
      await tempFile.copy(finalFile.path);
      if (await tempFile.exists()) await tempFile.delete();
    }
    final actualSha256 = resolution.expectedSha256 == null
        ? null
        : await TransferChecksum.sha256ForFilePath(finalFile.path);
    if (resolution.expectedSha256 != null &&
        actualSha256 != resolution.expectedSha256) {
      if (await finalFile.exists()) await finalFile.delete();
      throw StateError('Integrity verification failed for ${file.fileName}.');
    }
    return finalFile.path;
  }
}
