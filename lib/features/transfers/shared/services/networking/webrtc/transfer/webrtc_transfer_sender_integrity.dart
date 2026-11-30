part of '../webrtc_manager.dart';

/// Where the outgoing file's SHA-256 travels.
enum _OutgoingHashMode {
  /// No digest at all; same-account LAN sends skip it, as before.
  none,

  /// Known before the first byte and sent in the metadata: the format every
  /// receiver understands.
  metadata,

  /// Computed while the file is sent and carried by `end`. Only used when the
  /// peer advertised `webRtcFeatureTrailerHash`.
  trailer,
}

/// The sender's half of end-to-end verification for one file.
///
/// In trailer mode nothing here delays the first byte. From offset zero the
/// stream covers the whole file, so each chunk read from the source is handed
/// to a [WebRTCIsolateIncrementalDigest] as it goes out. A resumed send only
/// reads the tail, so the whole file is hashed on the side instead —
/// concurrently with sending, and usually already cached or primed by the
/// caller.
class _OutgoingIntegrity {
  _OutgoingIntegrity.none()
      : mode = _OutgoingHashMode.none,
        metadataSha256 = null,
        _compute = null;

  _OutgoingIntegrity.metadata(String sha256)
      : mode = _OutgoingHashMode.metadata,
        metadataSha256 = sha256,
        _compute = null;

  _OutgoingIntegrity.trailer(Future<String?> Function() compute)
      : mode = _OutgoingHashMode.trailer,
        metadataSha256 = null,
        _compute = compute;

  final _OutgoingHashMode mode;
  final String? metadataSha256;
  final Future<String?> Function()? _compute;
  WebRTCIncrementalDigest? _streamed;
  Future<String?>? _wholeFile;
  bool _disposed = false;

  bool get hashInEnd => mode == _OutgoingHashMode.trailer;

  /// Starts the trailer digest once the accepted offset is known.
  void begin(int offset) {
    if (!hashInEnd) return;
    if (offset == 0) {
      _streamed =
          createWebRTCIncrementalDigest(allowNative: nativeCryptoAllowed());
    } else {
      _wholeFile = _guardedSha256(_compute!);
    }
  }

  /// Feeds one source chunk, in file order. The chunk is copied when the
  /// worker port sends it, so callers must not mutate it afterwards — source
  /// streams hand out fresh lists, and the sender only copies out of them.
  void add(List<int> chunk) {
    _streamed?.add(chunk is Uint8List ? chunk : Uint8List.fromList(chunk));
  }

  /// The digest to report: the metadata value, or the trailer value. Null in
  /// trailer mode only if hashing failed outright, in which case `end` carries
  /// no digest and the receiver fails the file rather than accept it
  /// unverified.
  Future<String?> finish() async {
    if (!hashInEnd) return metadataSha256;
    final wholeFile = _wholeFile;
    if (wholeFile != null) return wholeFile;
    final streamed = await _streamed?.finish();
    _streamed = null;
    if (streamed != null || _disposed) return streamed;
    // The worker fell behind its bounded queue, or never started. Re-reading
    // the file delays `end`, but `end` must carry a digest.
    Zap.log('WebRTC: streamed send digest unavailable, hashing the file.');
    return _guardedSha256(_compute!);
  }

  void dispose() {
    _disposed = true;
    _streamed?.dispose();
    _streamed = null;
  }
}

Future<String?> _guardedSha256(Future<String?> Function() compute) async {
  try {
    final digest = await compute();
    return digest == null || digest.isEmpty ? null : digest;
  } catch (e) {
    Zap.log('WebRTC: outgoing checksum failed: $e');
    return null;
  }
}

extension WebRTCTransferSenderIntegrity on WebRTCManager {
  /// Picks the hash mode for one send. A digest the caller already has always
  /// goes in the metadata. Otherwise a peer that reads trailers gets one, and
  /// an older peer — or a web sender, which has no isolate to hash on beside
  /// the send — waits for [computeSha256] up front, exactly as before.
  Future<_OutgoingIntegrity> _resolveOutgoingIntegrity(
    WebRTCTransferSession session, {
    required String? sha256,
    required Future<String?> Function()? computeSha256,
    required String? transferId,
    required String? transferSessionId,
  }) async {
    if (sha256 != null && sha256.isNotEmpty) {
      return _OutgoingIntegrity.metadata(sha256);
    }
    if (computeSha256 == null) return _OutgoingIntegrity.none();
    if (!kIsWeb &&
        session.remoteTransferFeatures.contains(webRtcFeatureTrailerHash)) {
      return _OutgoingIntegrity.trailer(computeSha256);
    }
    final digest = await _guardedSha256(computeSha256);
    if (transferSessionId != null) {
      _throwIfTransferCancelled(
        transferSessionId,
        transferId: transferId ?? transferSessionId,
      );
    }
    return digest == null
        ? _OutgoingIntegrity.none()
        : _OutgoingIntegrity.metadata(digest);
  }

  /// Wraps the source stream: counts original bytes, refuses a source longer
  /// than declared before its bytes are sent, and feeds the trailer digest.
  Stream<List<int>> _tapOutgoingSource(
    Stream<List<int>> source, {
    required int size,
    required _OutgoingIntegrity integrity,
    required _OutgoingProgress progress,
  }) {
    return source.map((chunk) {
      progress.sourceRead += chunk.length;
      if (progress.offset + progress.sourceRead > size) {
        throw StateError('Source exceeds its declared size.');
      }
      integrity.add(chunk);
      return chunk;
    });
  }
}
