import 'dart:convert';

/// Strongly typed control channel message for Nearby Native Transport service.
class NearbyNativePayloadMessage {
  final String? type;
  final int? payloadId;
  final String? transferId;
  final String? fileName;
  final String? relativePath;
  final int? size;
  final String? sha256;

  /// `'deferred'` on a `file_meta` whose checksum follows in a `file_digest`.
  final String? hash;

  /// Capabilities listed by a `hello`.
  final List<String> caps;
  final String? status;
  final String? reason;
  final Map<String, dynamic> raw;

  const NearbyNativePayloadMessage({
    this.type,
    this.payloadId,
    this.transferId,
    this.fileName,
    this.relativePath,
    this.size,
    this.sha256,
    this.hash,
    this.caps = const <String>[],
    this.status,
    this.reason,
    this.raw = const <String, dynamic>{},
  });

  factory NearbyNativePayloadMessage.fromMap(Map<String, dynamic> map) {
    final caps = map['caps'];
    return NearbyNativePayloadMessage(
      type: map['type']?.toString(),
      payloadId: (map['payloadId'] as num?)?.toInt(),
      transferId: map['transferId']?.toString(),
      fileName: map['fileName']?.toString(),
      relativePath: map['relativePath']?.toString(),
      size: (map['size'] as num?)?.toInt(),
      sha256: map['sha256']?.toString(),
      hash: map['hash']?.toString(),
      caps: caps is List
          ? caps.map((cap) => cap.toString()).toList(growable: false)
          : const <String>[],
      status: map['status']?.toString(),
      reason: map['reason']?.toString(),
      raw: map,
    );
  }

  /// True for a `file_meta` whose checksum arrives later as a `file_digest`.
  bool get hasDeferredHash => hash == NearbyNativeProtocol.deferredHash;

  dynamic operator [](String key) => raw[key];

  Map<String, dynamic> toMap() {
    if (raw.isNotEmpty) return raw;
    return <String, dynamic>{
      if (type != null) 'type': type,
      if (payloadId != null) 'payloadId': payloadId,
      if (transferId != null) 'transferId': transferId,
      if (fileName != null) 'fileName': fileName,
      if (relativePath != null) 'relativePath': relativePath,
      if (size != null) 'size': size,
      if (sha256 != null) 'sha256': sha256,
      if (hash != null) 'hash': hash,
      if (caps.isNotEmpty) 'caps': caps,
      if (status != null) 'status': status,
      if (reason != null) 'reason': reason,
    };
  }
}

/// Wire constants for the checksum-after-payload extension. Peers announce
/// [deferredHashCap] in a `hello` on connect; senders only defer the checksum
/// for peers that did, so older builds keep receiving `sha256` in `file_meta`.
abstract final class NearbyNativeProtocol {
  static const hello = 'hello';
  static const fileDigest = 'file_digest';
  static const deferredHashCap = 'deferred_hash';
  static const deferredHash = 'deferred';

  /// A peer with [offerCap] takes an [offer] before any file payload, shows
  /// the link's code in its accept prompt and replies with [offerAnswer].
  static const offerCap = 'verified_offer';
  static const offer = 'offer';
  static const offerAnswer = 'offer_answer';
  static const offerCancel = 'offer_cancel';

  /// Nearby takes at most 32 KB per BYTES payload; longer offers are split.
  static const offerChunkBytes = 24 * 1024;

  static Map<String, dynamic> helloMessage() => <String, dynamic>{
        'type': hello,
        'caps': const [deferredHashCap, offerCap],
      };

  /// The messages that carry one offer; the final one has `last: true`.
  static List<Map<String, dynamic>> offerMessages(
    String offerId,
    List<Map<String, dynamic>> files, {
    required String senderUid,
  }) {
    final chunks = <List<Map<String, dynamic>>>[[]];
    var bytes = 0;
    for (final file in files) {
      final size = utf8.encode(jsonEncode(file)).length + 1;
      if (size > offerChunkBytes) {
        throw ArgumentError.value(
            size, 'files', 'One file does not fit in an offer message');
      }
      if (chunks.last.isNotEmpty && bytes + size > offerChunkBytes) {
        chunks.add([]);
        bytes = 0;
      }
      chunks.last.add(file);
      bytes += size;
    }
    return [
      for (var i = 0; i < chunks.length; i += 1)
        {
          'type': offer,
          'offerId': offerId,
          'senderUid': senderUid,
          'files': chunks[i],
          'last': i == chunks.length - 1,
        },
    ];
  }

  /// [accepted] holds the transfer ids the receiver takes; empty declines.
  static Map<String, dynamic> offerAnswerMessage(
    String offerId,
    Iterable<String> accepted,
  ) =>
      <String, dynamic>{
        'type': offerAnswer,
        'offerId': offerId,
        'accepted': accepted.toList(growable: false),
      };

  static Map<String, dynamic> offerCancelMessage(String offerId) =>
      <String, dynamic>{'type': offerCancel, 'offerId': offerId};

  /// A null [sha256] tells the receiver the sender could not hash the file.
  static Map<String, dynamic> digestMessage(int payloadId, String? sha256) =>
      <String, dynamic>{
        'type': fileDigest,
        'payloadId': payloadId,
        if (sha256 != null) 'sha256': sha256,
      };
}

/// Waits used by offers, prompts and the checksum-after-payload extension.
class NearbyNativeTimings {
  const NearbyNativeTimings({
    this.hello = const Duration(milliseconds: 1500),
    this.digestFloor = const Duration(seconds: 30),
    this.offerAnswer = const Duration(minutes: 2),
    this.fileMeta = const Duration(seconds: 30),
    this.payloadStart = const Duration(minutes: 2),
    this.promptGather = const Duration(milliseconds: 300),
  });

  /// How long a sender waits after connecting for the peer's `hello`.
  final Duration hello;

  /// Minimum wait for a deferred digest; [digestTimeout] adds size-based time.
  final Duration digestFloor;

  /// How long a sender waits for the receiver to answer an offer.
  final Duration offerAnswer;

  /// How long a file payload may go without the `file_meta` that names it, and
  /// an offer without its last part.
  final Duration fileMeta;

  /// How long an announced file may take to begin while no other file arrives.
  final Duration payloadStart;

  /// Files that arrive without an offer this close together share one prompt.
  final Duration promptGather;
  static const _slowDiskBytesPerS = 10 * 1024 * 1024;

  /// How long a receiver waits for a deferred digest once the file is saved.
  /// The sender hashes while the payload streams, so the digest is normally
  /// already there; the allowance covers a slow disk at ~10 MiB/s.
  Duration digestTimeout(int sizeBytes) =>
      digestFloor +
      Duration(
        milliseconds:
            sizeBytes <= 0 ? 0 : sizeBytes * 1000 ~/ _slowDiskBytesPerS,
      );
}
