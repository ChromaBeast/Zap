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

  static Map<String, dynamic> helloMessage() => <String, dynamic>{
        'type': hello,
        'caps': const [deferredHashCap],
      };

  /// A null [sha256] tells the receiver the sender could not hash the file.
  static Map<String, dynamic> digestMessage(int payloadId, String? sha256) =>
      <String, dynamic>{
        'type': fileDigest,
        'payloadId': payloadId,
        if (sha256 != null) 'sha256': sha256,
      };
}

/// Waits used by the checksum-after-payload extension.
class NearbyNativeTimings {
  const NearbyNativeTimings({
    this.hello = const Duration(milliseconds: 1500),
    this.digestFloor = const Duration(seconds: 30),
  });

  /// How long a sender waits after connecting for the peer's `hello`.
  final Duration hello;

  /// Minimum wait for a deferred digest; [digestTimeout] adds size-based time.
  final Duration digestFloor;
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
