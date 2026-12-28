part of 'offline_nearby_service.dart';

class _OfflineNearbySecurityException implements Exception {
  const _OfflineNearbySecurityException(this.errorCode);

  final String errorCode;
}

extension OfflineNearbySecurityCrypto on OfflineNearbyService {
  Future<_OfflineNearbySecureSession> _createSecureSession(
    String requestId,
    String remotePublicKeyB64, {
    List<int>? friendSecret,
    _FriendLanAuthorization? friendAuthorization,
  }) async {
    if (requestId.isEmpty || remotePublicKeyB64.isEmpty) {
      throw const _OfflineNearbySecurityException('invalid-handshake-input');
    }
    final remoteKeyBytes =
        OfflineNearbyPairing.decodePublicKey(remotePublicKeyB64);
    if (remoteKeyBytes == null) {
      throw const _OfflineNearbySecurityException('invalid-public-key');
    }
    await _ensureSecurityIdentity();
    try {
      final remotePublicKey = SimplePublicKey(
        remoteKeyBytes,
        type: KeyPairType.x25519,
      );
      final sharedSecret = await X25519().sharedSecretKey(
        keyPair: _identityKeyPair!,
        remotePublicKey: remotePublicKey,
      );
      final sharedBytes = await sharedSecret.extractBytes();
      if (!OfflineNearbyPairing.isUsableSharedSecret(sharedBytes)) {
        throw const _OfflineNearbySecurityException('invalid-public-key');
      }
      final keyMaterial = friendSecret == null
          ? sharedSecret
          : SecretKey([...sharedBytes, ...friendSecret]);
      final derived = await Hkdf(
        hmac: Hmac.sha256(),
        outputLength: 64,
      ).deriveKey(
        secretKey: keyMaterial,
        nonce: utf8.encode(requestId),
        info: utf8.encode('offline-nearby-secure-v2'),
      );
      final keyBytes = await derived.extractBytes();
      final rawKeyBytes = Uint8List.fromList(keyBytes.sublist(0, 32));
      final authKey = keyBytes.sublist(32, 64);
      return _OfflineNearbySecureSession(
        requestId: requestId,
        encryptionKey: SecretKey(rawKeyBytes),
        encryptionKeyBytes: rawKeyBytes,
        authKey: authKey,
        friendAuthenticated: friendSecret != null,
        friendAuthorization: friendAuthorization,
      );
    } on _OfflineNearbySecurityException {
      rethrow;
    } on ArgumentError {
      throw const _OfflineNearbySecurityException('invalid-public-key');
    } on Object {
      throw const _OfflineNearbySecurityException('handshake-failed');
    }
  }

  String _sessionToken(_OfflineNearbySecureSession session) {
    return base64UrlEncode(
        _digest(session.authKey, 'token:${session.requestId}'));
  }

  String _confirmProof(_OfflineNearbySecureSession session) {
    return base64UrlEncode(
      _digest(session.authKey, 'confirm:${session.requestId}'),
    );
  }

  /// Headers that authorize one request of [session]. `x-zap-auth` is the
  /// session-wide token that receivers before per-request MACs check; the MAC
  /// covers this request alone, so a recorded one is worth nothing.
  Map<String, String> _requestAuthHeaders(
    _OfflineNearbySecureSession session, {
    required String method,
    required String path,
    required String transferId,
    int? chunkIndex,
    String detail = '',
  }) {
    final counter = ++session.sentRequests;
    return {
      'x-zap-auth': _sessionToken(session),
      'x-zap-counter': counter.toString(),
      'x-zap-mac': _requestMac(session,
          method: method,
          path: path,
          transferId: transferId,
          chunkIndex: chunkIndex?.toString() ?? '',
          detail: detail,
          counter: counter),
      if (chunkIndex != null) 'x-zap-chunk-index': chunkIndex.toString(),
    };
  }

  String _requestMac(
    _OfflineNearbySecureSession session, {
    required String method,
    required String path,
    required String transferId,
    required String chunkIndex,
    required String detail,
    required int counter,
  }) {
    final fields = jsonEncode([
      method,
      path,
      session.requestId,
      transferId,
      chunkIndex,
      detail,
      counter,
    ]);
    return base64UrlEncode(_digest(session.authKey, 'request-v1:$fields'));
  }

  /// Checks the session token and, for a sender that announced them inside
  /// its encrypted request, the per-request MAC and its unused counter.
  /// [detail] is whatever else of the request the MAC must cover.
  bool _isAuthorizedRequest(
    HttpRequest request,
    _OfflineNearbySecureSession session, {
    required String transferId,
    String detail = '',
  }) {
    final headers = request.headers;
    final token = headers.value('x-zap-auth') ?? '';
    if (token.isEmpty ||
        !OfflineNearbyPairing.constantTimeEquals(
            token, _sessionToken(session))) {
      return false;
    }
    if (!session.requiresRequestMac) return true;
    final counter = int.tryParse(headers.value('x-zap-counter') ?? '') ?? 0;
    if (counter <= 0) return false;
    final expected = _requestMac(session,
        method: request.method,
        path: request.uri.path,
        transferId: transferId,
        chunkIndex: headers.value('x-zap-chunk-index') ?? '',
        detail: detail,
        counter: counter);
    return OfflineNearbyPairing.constantTimeEquals(
            headers.value('x-zap-mac') ?? '', expected) &&
        session.usedRequestCounters.add(counter);
  }

  /// The digest trailer as one more AES-GCM frame, so the file's hash is not
  /// readable on the network. Padded to the length of the plain trailer.
  Future<Uint8List> _sealDigestTrailer(
    _OfflineNearbySecureSession session,
    String transferId,
    String digest,
  ) async {
    final box = await _encryptBytes(
      session,
      utf8.encode(digest.padRight(NearbyStreamFraming.sealedDigestLength)),
      nonce: _randomNonce(),
      aad: 'digest-v1:$transferId',
    );
    return NearbyStreamFraming.encodeFrame(box.nonce, box.cipherText, box.mac);
  }

  Future<String> _openDigestTrailer(
    _OfflineNearbySecureSession session,
    String transferId,
    Uint8List frame,
  ) async {
    try {
      final parts = NearbyStreamFraming.decodeFrame(frame);
      final plain = await _decryptBytes(
        session,
        _OfflineNearbyEncryptedPayload(
          nonce: parts.nonce,
          cipherText: parts.cipherText,
          mac: parts.mac,
        ),
        aad: 'digest-v1:$transferId',
      );
      final digest = utf8.decode(plain).trimRight();
      if (RegExp(r'^[0-9a-f]{64}$').hasMatch(digest)) return digest;
    } on Object catch (error) {
      Zap.log('OfflineNearby: digest trailer refused (${error.runtimeType})');
    }
    throw const _OfflineNearbySecurityException('missing-integrity-proof');
  }

  Future<_OfflineNearbyEncryptedPayload> _encryptJson(
    _OfflineNearbySecureSession session,
    Map<String, dynamic> data, {
    required String context,
  }) async {
    // Use a fresh random nonce for every message. Never derive the nonce
    // from the content (e.g. HMAC of context): retries would reuse the
    // same (key, nonce) pair and break AES-GCM security.
    final nonce = _randomNonce();
    return _encryptBytes(session, utf8.encode(jsonEncode(data)),
        nonce: nonce, aad: context);
  }

  Future<Map<String, dynamic>> _decryptJson(
    _OfflineNearbySecureSession session,
    _OfflineNearbyEncryptedPayload payload, {
    required String context,
  }) async {
    try {
      final bytes = await _decryptBytes(
        session,
        payload,
        aad: context,
      );
      return Map<String, dynamic>.from(jsonDecode(utf8.decode(bytes)) as Map);
    } on SecretBoxAuthenticationError {
      throw const _OfflineNearbySecurityException('decrypt-failed');
    } on FormatException {
      throw const _OfflineNearbySecurityException('invalid-encrypted-json');
    } on TypeError {
      throw const _OfflineNearbySecurityException('invalid-encrypted-json');
    } on Object {
      throw const _OfflineNearbySecurityException('decrypt-failed');
    }
  }

  Future<_OfflineNearbyEncryptedPayload> _encryptChunk(
    _OfflineNearbySecureSession session,
    String transferId,
    int chunkIndex,
    int fileSize,
    List<int> bytes,
  ) async {
    final aad = '$transferId|$chunkIndex|${bytes.length}|$fileSize';
    // Random nonce per chunk (see _encryptJson): chunk retries must not
    // reuse the keystream. The nonce travels with the payload.
    final nonce = _randomNonce();
    return _encryptBytes(session, bytes, nonce: nonce, aad: aad);
  }

  Future<List<int>> _decryptChunk(
    _OfflineNearbySecureSession session,
    String transferId,
    int chunkIndex,
    int fileSize,
    int plainSize,
    _OfflineNearbyEncryptedPayload payload,
  ) async {
    final aad = '$transferId|$chunkIndex|$plainSize|$fileSize';
    try {
      return await _decryptBytes(session, payload, aad: aad);
    } on SecretBoxAuthenticationError {
      throw const _OfflineNearbySecurityException('chunk-auth-failed');
    } on Object {
      throw const _OfflineNearbySecurityException('chunk-decrypt-failed');
    }
  }

  Future<_OfflineNearbyEncryptedPayload> _encryptBytes(
    _OfflineNearbySecureSession session,
    List<int> bytes, {
    required List<int> nonce,
    required String aad,
  }) async {
    final aadBytes = utf8.encode(aad);
    if (kIsWeb) {
      final box = await AesGcm.with256bits().encrypt(
        bytes,
        secretKey: session.encryptionKey,
        nonce: nonce,
        aad: aadBytes,
      );
      return _OfflineNearbyEncryptedPayload(
        nonce: box.nonce,
        cipherText: box.cipherText,
        mac: box.mac.bytes,
      );
    }

    final keyBytes = session.encryptionKeyBytes;
    final bytesToSend = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
    final nonceToSend = nonce is Uint8List ? nonce : Uint8List.fromList(nonce);

    final encrypted = await _nearbyCipher().encrypt(
      key: Uint8List.fromList(keyBytes),
      bytes: bytesToSend,
      nonce: nonceToSend,
      aad: Uint8List.fromList(aadBytes),
    );
    return _OfflineNearbyEncryptedPayload(
      nonce: encrypted[0],
      cipherText: encrypted[1],
      mac: encrypted[2],
    );
  }

  Future<List<int>> _decryptBytes(
    _OfflineNearbySecureSession session,
    _OfflineNearbyEncryptedPayload payload, {
    required String aad,
  }) async {
    final aadBytes = utf8.encode(aad);
    if (kIsWeb) {
      return AesGcm.with256bits().decrypt(
        SecretBox(
          payload.cipherText,
          nonce: payload.nonce,
          mac: Mac(payload.mac),
        ),
        secretKey: session.encryptionKey,
        aad: aadBytes,
      );
    }

    final keyBytes = session.encryptionKeyBytes;
    // Neither cipher mutates its inputs (native copies into scratch, the pool
    // copies through SendPort), so received buffers are passed through as-is.
    // Locals are needed because a field access is not type-promoted.
    final rawCipherText = payload.cipherText;
    final rawNonce = payload.nonce;
    final rawMac = payload.mac;
    final cipherText = rawCipherText is Uint8List
        ? rawCipherText
        : Uint8List.fromList(rawCipherText);
    final nonce =
        rawNonce is Uint8List ? rawNonce : Uint8List.fromList(rawNonce);
    final macBytes = rawMac is Uint8List ? rawMac : Uint8List.fromList(rawMac);

    final decrypted = await _nearbyCipher().decrypt(
      key: Uint8List.fromList(keyBytes),
      bytes: cipherText,
      nonce: nonce,
      aad: Uint8List.fromList(aadBytes),
      mac: macBytes,
    );
    return decrypted.single;
  }

  /// The cached chunk cipher, rechecked against the `disable_native_crypto`
  /// kill switch on every use: when it turns on, the Rust cipher is dropped
  /// (its calls are synchronous, so nothing is in flight) and the Dart pool
  /// takes over. Re-enabling applies when the service is next created, so a
  /// pool with requests in flight is never torn down.
  OfflineNearbyCipher _nearbyCipher() {
    final current = _cipherPool;
    if (current != null && current.isNative && !nativeCryptoAllowed()) {
      current.dispose();
      _cipherPool = null;
    }
    return _cipherPool ??= createOfflineNearbyCipher();
  }

  List<int> _digest(List<int> key, String value) {
    return legacy_crypto.Hmac(legacy_crypto.sha256, key)
        .convert(utf8.encode(value))
        .bytes;
  }

  /// Fresh 12-byte nonce for AES-GCM. Kept tiny on purpose so every
  /// call site reads the same: random bytes, no inputs, no reuse.
  List<int> _randomNonce() {
    final random = math.Random.secure();
    return List<int>.generate(12, (_) => random.nextInt(256));
  }
}
