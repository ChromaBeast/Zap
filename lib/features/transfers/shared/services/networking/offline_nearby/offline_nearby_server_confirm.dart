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
      if (!session.receiverReady) {
        request.response.statusCode = HttpStatus.conflict;
        request.response.write('receiver-not-ready');
        await request.response.close();
        return;
      }
      if (proof != _confirmProof(session)) {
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
}
