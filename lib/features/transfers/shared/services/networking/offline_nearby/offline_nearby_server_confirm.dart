part of 'offline_nearby_service.dart';

extension OfflineNearbyServerConfirm on OfflineNearbyService {
  Future<void> _handleConfirmRequest(HttpRequest request) async {
    try {
      final data = await _readJsonRequest(
        request,
        maxContentLength: OfflineNearbyService._maxConfirmPayloadBytes,
      );
      final requestId = data['requestId'] as String? ?? '';
      final proof = data['proof'] as String? ?? '';
      final session = _secureSessions[requestId];
      if (session == null) {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
        return;
      }
      if (session.receiverRejected) {
        request.response.statusCode = HttpStatus.forbidden;
        request.response.write('verification-rejected');
        await request.response.close();
        return;
      }
      if (!session.receiverReady) {
        request.response.statusCode = HttpStatus.conflict;
        request.response.write('receiver-not-ready');
        await request.response.close();
        return;
      }
      if (!OfflineNearbyPairing.constantTimeEquals(
          proof, _confirmProof(session))) {
        request.response.statusCode = HttpStatus.forbidden;
        request.response.write('verification-failed');
        await request.response.close();
        return;
      }
      session.verified = true;
      request.response.statusCode = HttpStatus.ok;
      await request.response.close();
    } on OfflineNearbyJsonRequestException catch (error) {
      request.response.statusCode = error.statusCode;
      request.response.write(error.errorCode);
      await request.response.close();
    } on Object {
      request.response.statusCode = HttpStatus.badRequest;
      request.response.write('invalid-request');
      await request.response.close();
    }
  }

  /// The sender reveals the nonce it committed to in its request. Only then
  /// does the receiver know the code, and only then is it shown.
  Future<void> _handleRevealRequest(HttpRequest request) async {
    try {
      final data = await _readJsonRequest(
        request,
        maxContentLength: OfflineNearbyService._maxConfirmPayloadBytes,
      );
      final session = _secureSessions[data['requestId'] as String? ?? ''];
      final senderNonce = OfflineNearbyPairing.decodeNonce(data['nonce']);
      final receiverNonce = session?.receiverNonce;
      if (session == null || receiverNonce == null) {
        request.response.statusCode = HttpStatus.notFound;
      } else if (session.verificationCode != null ||
          senderNonce == null ||
          !OfflineNearbyPairing.commitmentMatches(
              session.senderCommitment, senderNonce)) {
        // One reveal per request, and only of the nonce committed to.
        request.response.statusCode = HttpStatus.forbidden;
        request.response.write('verification-failed');
      } else {
        session.verificationCode = OfflineNearbyPairing.verificationCode(
          session.authKey,
          requestId: session.requestId,
          senderNonce: senderNonce,
          receiverNonce: receiverNonce,
        );
        request.response.statusCode = HttpStatus.ok;
        unawaited(_showReceiverVerification(session.senderLabel, session));
      }
      await request.response.close();
    } on OfflineNearbyJsonRequestException catch (error) {
      request.response.statusCode = error.statusCode;
      request.response.write(error.errorCode);
      await request.response.close();
    } on Object {
      request.response.statusCode = HttpStatus.badRequest;
      request.response.write('invalid-request');
      await request.response.close();
    }
  }
}
