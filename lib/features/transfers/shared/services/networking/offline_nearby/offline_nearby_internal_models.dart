part of 'offline_nearby_service.dart';

class _OfflineNearbyRequestFile {
  const _OfflineNearbyRequestFile({
    required this.transferId,
    required this.fileName,
    required this.fileSize,
    this.relativePath,
    this.sha256,
    this.deferredSha256 = false,
    this.contentKind = ShareContentKind.file,
  });

  final String transferId;
  final String fileName;
  final int fileSize;
  final String? relativePath;
  final String? sha256;
  final bool deferredSha256;
  final ShareContentKind contentKind;

  Map<String, dynamic> toJson() {
    return {
      'transferId': transferId,
      if (contentKind != ShareContentKind.file) 'contentKind': contentKind.name,
      'fileName': fileName,
      'fileSize': fileSize,
      if (relativePath != null) 'relativePath': relativePath,
      if (sha256 != null) 'sha256': sha256,
      if (deferredSha256) 'deferredSha256': true,
    };
  }

  factory _OfflineNearbyRequestFile.fromJson(Map<String, dynamic> json) {
    final relativePath = json['relativePath'] as String?;
    return _OfflineNearbyRequestFile(
      contentKind: parseShareContentKind(json['contentKind']),
      transferId: json['transferId'] as String? ?? '',
      // The name it will be saved under, so the prompt, the risky-file check
      // and history never judge a name the path then replaces.
      fileName: p.basename(TransportTransferSupport.buildSafeRelativePath(
        fileName: json['fileName'] as String? ?? 'Incoming file',
        relativePath: relativePath,
      )),
      fileSize: (json['fileSize'] as num?)?.toInt() ?? 0,
      relativePath: relativePath,
      sha256: json['sha256'] as String?,
      deferredSha256: json['deferredSha256'] == true,
    );
  }
}

class _OfflineNearbyAcceptedRequest {
  const _OfflineNearbyAcceptedRequest({
    required this.requestId,
    required this.senderLabel,
    required this.destinationDirectory,
    required this.duplicatePolicy,
    required this.files,
    required this.secureSession,
  });

  final String requestId;
  final String senderLabel;
  final String destinationDirectory;
  final DuplicateNamePolicy duplicatePolicy;
  final Map<String, _OfflineNearbyRequestFile> files;
  final _OfflineNearbySecureSession secureSession;

  _OfflineNearbyRequestFile? fileForTransfer(String transferId) =>
      files[transferId];
  void completeTransfer(String transferId) => files.remove(transferId);
  bool get isEmpty => files.isEmpty;
}

class _OfflineNearbyOutgoingFile {
  _OfflineNearbyOutgoingFile({
    required this.file,
    required this.transferId,
  });

  final ShareableFile file;
  final String transferId;
  String? sha256;
}

class _OfflineNearbyReceiveResolution {
  const _OfflineNearbyReceiveResolution({
    required this.destinationDirectory,
    required this.duplicatePolicy,
    required this.relativePath,
    required this.tempPath,
    this.expectedSha256,
    this.streamedSha256,
  });

  final String destinationDirectory;
  final DuplicateNamePolicy duplicatePolicy;
  final String relativePath;
  final String tempPath;
  final String? expectedSha256;

  /// SHA-256 of every byte written to [tempPath], hashed as it was written.
  /// Null for a resumed file, whose prefix was never seen by this request;
  /// finalization then re-reads the temp file instead.
  final String? streamedSha256;

  _OfflineNearbyReceiveResolution withDigests({
    String? expectedSha256,
    String? streamedSha256,
  }) =>
      _OfflineNearbyReceiveResolution(
        destinationDirectory: destinationDirectory,
        duplicatePolicy: duplicatePolicy,
        relativePath: relativePath,
        tempPath: tempPath,
        expectedSha256: expectedSha256 ?? this.expectedSha256,
        streamedSha256: streamedSha256 ?? this.streamedSha256,
      );
}

class _OfflineNearbySecureSession {
  _OfflineNearbySecureSession({
    required this.requestId,
    required this.encryptionKey,
    required this.encryptionKeyBytes,
    required this.authKey,
    this.friendAuthenticated = false,
    this.friendAuthorization,
  });

  final String requestId;

  /// The code both screens show. Set once both pairing nonces are known
  /// (see OfflineNearbyPairing); friend-authenticated sessions have none.
  String? verificationCode;

  /// The sender's pairing nonce: generated on the sender, revealed to the
  /// receiver only after it has sent [receiverNonce].
  Uint8List? senderNonce;

  /// What the receiver holds until the reveal: a hash of [senderNonce].
  String? senderCommitment;
  Uint8List? receiverNonce;

  /// Who the receiver's verification dialog names.
  String senderLabel = '';

  /// The receiver said the codes do not match.
  bool receiverRejected = false;
  final SecretKey encryptionKey;
  final Uint8List encryptionKeyBytes;
  final List<int> authKey;
  final bool friendAuthenticated;

  /// What the friend's cloud session allows; null without one.
  final _FriendLanAuthorization? friendAuthorization;

  /// The user already approved exactly these files in the request dialog.
  bool offerApproved = false;

  /// The sender announced per-request MACs, so its bare token is not enough.
  bool requiresRequestMac = false;

  /// Requests sent so far; each one's MAC covers its own number.
  int sentRequests = 0;

  /// Numbers of the peer's requests already accepted, each good once.
  final Set<int> usedRequestCounters = <int>{};

  /// The receiver can read an encrypted digest trailer.
  bool peerOpensSealedDigest = false;
  bool receiverReady = false;
  bool verified = false;
  final Map<String, _OfflineNearbyTransferCancellation> cancelledTransfers = {};

  /// Why each transfer's most recent stream upload failed, so a sender whose
  /// socket was reset before it read the answer can still learn the verdict.
  final Map<String, String> lastStreamErrors = {};

  /// Called after a transfer is newly marked cancelled.
  void Function()? onTransferCancelled;

  bool markTransferCancelled(
    String transferId, {
    required String actor,
    required String reason,
  }) {
    if (cancelledTransfers.containsKey(transferId)) return false;
    cancelledTransfers[transferId] = _OfflineNearbyTransferCancellation(
      actor: actor,
      reason: reason,
      cancelledAt: DateTime.now(),
    );
    onTransferCancelled?.call();
    return true;
  }

  bool isTransferCancelled(String transferId) {
    return cancelledTransfers.containsKey(transferId);
  }

  bool get hasCancelledTransfers => cancelledTransfers.isNotEmpty;
}

class _OfflineNearbyTransferCancellation {
  const _OfflineNearbyTransferCancellation({
    required this.actor,
    required this.reason,
    required this.cancelledAt,
  });

  final String actor;
  final String reason;
  final DateTime cancelledAt;
}

class _OfflineNearbyTransferCancelledException implements Exception {
  const _OfflineNearbyTransferCancelledException({
    required this.transferId,
    required this.actor,
    required this.reason,
  });

  final String transferId;
  final String actor;
  final String reason;

  @override
  String toString() {
    return 'OfflineNearbyTransferCancelledException($transferId, $actor, $reason)';
  }
}

class _OfflineNearbyRequestResponse {
  const _OfflineNearbyRequestResponse({
    required this.acceptedIds,
    this.deferredSha256 = false,
    this.deferredSha256Proof,
    this.codeNonce,
    this.error,
  });

  final Set<String> acceptedIds;
  final bool deferredSha256;
  final String? deferredSha256Proof;

  /// The receiver's pairing nonce, which the code depends on.
  final String? codeNonce;

  /// Receiver refusal code; null when the receiver's user declined.
  final String? error;
}

/// Thrown while admitting a request to refuse it without asking the user.
class _OfflineNearbyRequestRefused implements Exception {
  const _OfflineNearbyRequestRefused(this.errorCode);
  final String errorCode;
}

class _OfflineNearbyEncryptedPayload {
  const _OfflineNearbyEncryptedPayload({
    required this.nonce,
    required this.cipherText,
    required this.mac,
  });

  final List<int> nonce;
  final List<int> cipherText;
  final List<int> mac;

  Map<String, dynamic> toJson() {
    return {
      'nonce': base64UrlEncode(nonce),
      'cipherText': base64UrlEncode(cipherText),
      'mac': base64UrlEncode(mac),
    };
  }

  factory _OfflineNearbyEncryptedPayload.fromJson(Map<String, dynamic> json) {
    return _OfflineNearbyEncryptedPayload(
      nonce: base64Url.decode(json['nonce'] as String? ?? ''),
      cipherText: base64Url.decode(json['cipherText'] as String? ?? ''),
      mac: base64Url.decode(json['mac'] as String? ?? ''),
    );
  }
}
