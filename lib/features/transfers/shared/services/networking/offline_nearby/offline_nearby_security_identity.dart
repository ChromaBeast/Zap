part of 'offline_nearby_service.dart';

extension OfflineNearbySecurityIdentity on OfflineNearbyService {
  Future<void> _ensureSecurityIdentity() async {
    if (_identityKeyPair != null && _identityPublicKey != null) return;
    final storedPrivate = await _secureStorage.read(
      OfflineNearbyService._identityPrivateKeyKey,
    );
    final storedPublic =
        _storage.read<String>(OfflineNearbyService._identityPublicKeyKey);
    if (storedPrivate != null &&
        storedPrivate.isNotEmpty &&
        storedPublic != null &&
        storedPublic.isNotEmpty) {
      final publicKey = SimplePublicKey(
        base64Url.decode(storedPublic),
        type: KeyPairType.x25519,
      );
      _identityPublicKey = publicKey;
      _identityKeyPair = SimpleKeyPairData(
        base64Url.decode(storedPrivate),
        publicKey: publicKey,
        type: KeyPairType.x25519,
      );
      return;
    }

    final algorithm = X25519();
    final keyPair = await algorithm.newKeyPair();
    final publicKey = await keyPair.extractPublicKey();
    final privateBytes = await keyPair.extractPrivateKeyBytes();
    _identityPublicKey = publicKey;
    _identityKeyPair = SimpleKeyPairData(
      privateBytes,
      publicKey: publicKey,
      type: KeyPairType.x25519,
    );
    _storage.write(
      OfflineNearbyService._identityPrivateKeyKey,
      base64UrlEncode(privateBytes),
    );
    _storage.write(
      OfflineNearbyService._identityPublicKeyKey,
      base64UrlEncode(publicKey.bytes),
    );
    await _secureStorage.write(
      OfflineNearbyService._identityPrivateKeyKey,
      base64UrlEncode(privateBytes),
    );
  }

  Future<String> _identityPublicKeyB64() async {
    await _ensureSecurityIdentity();
    return base64UrlEncode(_identityPublicKey!.bytes);
  }
}
