part of 'offline_nearby_service.dart';

extension OfflineNearbyHttpRequest on OfflineNearbyService {
  Future<Map<String, dynamic>> _readJsonRequest(
    HttpRequest request, {
    required int maxContentLength,
  }) async {
    OfflineNearbyRequestPayload.validateHeaders(
      contentLength: request.contentLength,
      contentType: request.headers.contentType?.mimeType ?? '',
      maxContentLength: maxContentLength,
    );
    try {
      final body = await utf8.decoder
          .bind(request)
          .join()
          .timeout(const Duration(seconds: 5));
      return OfflineNearbyRequestPayload.decodeBody(body);
    } on TimeoutException {
      throw const OfflineNearbyJsonRequestException(
        HttpStatus.requestTimeout,
        'request-timeout',
      );
    } on OfflineNearbyJsonRequestException {
      rethrow;
    } on Object {
      throw const OfflineNearbyJsonRequestException(
        HttpStatus.badRequest,
        'invalid-payload',
      );
    }
  }
}
