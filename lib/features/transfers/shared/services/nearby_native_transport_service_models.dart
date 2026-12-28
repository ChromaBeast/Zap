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

/// A file this device is about to offer or send.
class _PlannedNearbyFile {
  const _PlannedNearbyFile({
    required this.transferId,
    required this.file,
    required this.path,
    required this.index,
  });

  final String transferId;
  final ShareableFile file;
  final String path;
  final int index;
}

/// One incoming file as its sender announced it.
class _IncomingNearbyMeta {
  _IncomingNearbyMeta({
    required this.payloadId,
    required this.transferId,
    required this.announced,
    required this.sha256,
    required this.senderLabel,
    required this.endpointId,
    required this.contentKind,
    this.deferredHash = false,
  });

  final int payloadId;

  /// This device's own id for the transfer. The sender's id is kept inside it
  /// so that a sender cannot name a row or history entry it does not own.
  final String transferId;
  final _AnnouncedNearbyFile announced;
  final String? sha256;
  final String senderLabel;
  final String endpointId;
  final Object? contentKind;

  /// Where the user agreed to save it; null until then. Nothing is shown,
  /// notified, recorded or saved for a file that was not accepted.
  _AcceptedIncomingNearbyTransfer? accepted;

  /// The last progress of a payload whose own event is still missing.
  PayloadTransferUpdate? earlyUpdate;

  /// Runs while the payload itself has not begun to arrive.
  Timer? fileTimer;

  String get fileName => announced.fileName;
  String? get relativePath => announced.relativePath;
  int get size => announced.size;

  /// The checksum follows in a `file_digest` instead of [sha256].
  final bool deferredHash;
}

/// The part of an offer or `file_meta` that the user approves.
class _AnnouncedNearbyFile {
  const _AnnouncedNearbyFile._(
      this.remoteId, this.fileName, this.relativePath, this.size);

  /// Larger claims are nonsense, and adding up a batch of them could overflow
  /// and pass the free-space check.
  static const maxBytes = 1024 * 1024 * 1024 * 1024;

  /// Null when a field is missing or out of range.
  static _AnnouncedNearbyFile? tryParse(Map<dynamic, dynamic> raw) {
    final size = raw['size'];
    if (size is! num || !size.isFinite || size < 0 || size > maxBytes) {
      return null;
    }
    final remoteId =
        OfflineNearbyPresenceLimits.boundedString(raw['transferId'], 128);
    if (remoteId == null) return null;
    final relativePath =
        OfflineNearbyPresenceLimits.boundedString(raw['relativePath'], 4096);
    // Show the name the file will be saved under.
    final savedPath = TransportTransferSupport.buildSafeRelativePath(
      fileName:
          OfflineNearbyPresenceLimits.boundedString(raw['fileName'], 1024) ??
              'Incoming file',
      relativePath: relativePath,
    );
    return _AnnouncedNearbyFile._(
        remoteId, p.basename(savedPath), relativePath, size.toInt());
  }

  final String remoteId;
  final String fileName;
  final String? relativePath;
  final int size;

  bool sameAs(_AnnouncedNearbyFile other) =>
      remoteId == other.remoteId &&
      fileName == other.fileName &&
      relativePath == other.relativePath &&
      size == other.size;
}

/// A file payload Nearby is storing or has stored.
class _IncomingNearbyFile {
  _IncomingNearbyFile({required this.endpointId, required this.uri});

  final String endpointId;
  final String uri;
  bool completed = false;

  /// How much of it is here so far.
  int bytes = 0;

  /// Runs while no `file_meta` has named the payload.
  Timer? metaTimer;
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
