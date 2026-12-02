part of 'nearby_native_transport_service.dart';

class _OutgoingNearbyTransfer {
  const _OutgoingNearbyTransfer({
    required this.transferId,
    required this.payloadId,
    required this.file,
    required this.targetLabel,
    required this.endpointId,
  });

  final String transferId;
  final int payloadId;
  final ShareableFile file;
  final String targetLabel;
  final String endpointId;
}

class _IncomingNearbyMeta {
  const _IncomingNearbyMeta({
    required this.payloadId,
    required this.transferId,
    required this.fileName,
    required this.relativePath,
    required this.size,
    required this.sha256,
    required this.senderUid,
    required this.senderDeviceId,
    required this.endpointId,
    this.deferredHash = false,
  });

  final int payloadId;
  final String transferId;
  final String fileName;
  final String? relativePath;
  final int size;
  final String? sha256;
  final String? senderUid;
  final String? senderDeviceId;
  final String endpointId;

  /// The checksum follows in a `file_digest` instead of [sha256].
  final bool deferredHash;
}

class _ResolvedIncomingPath {
  const _ResolvedIncomingPath({
    required this.finalPath,
    this.skipped = false,
    this.replacesExisting = false,
  });

  final String finalPath;
  final bool skipped;

  /// True when [finalPath] already exists and must only be overwritten after
  /// the new copy has been verified.
  final bool replacesExisting;
}

class _AcceptedIncomingNearbyTransfer {
  const _AcceptedIncomingNearbyTransfer({
    required this.destinationDirectory,
    required this.duplicatePolicy,
  });

  final String destinationDirectory;
  final DuplicateNamePolicy duplicatePolicy;
}
