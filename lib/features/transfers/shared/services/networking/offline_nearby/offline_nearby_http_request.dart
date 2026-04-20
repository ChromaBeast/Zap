part of 'offline_nearby_service.dart';

class _OfflineNearbyJsonRequestException implements Exception {
  const _OfflineNearbyJsonRequestException(
    this.statusCode,
    this.errorCode,
  );

  final int statusCode;
  final String errorCode;
}

extension OfflineNearbyHttpRequest on OfflineNearbyService {
  Future<Map<String, dynamic>> _readJsonRequest(
    HttpRequest request, {
    required int maxContentLength,
  }) async {
    final contentLength = request.contentLength;
    if (contentLength <= 0) {
      throw const _OfflineNearbyJsonRequestException(
        HttpStatus.badRequest,
        'missing-content-length',
      );
    }
    if (contentLength > maxContentLength) {
      throw const _OfflineNearbyJsonRequestException(
        HttpStatus.requestEntityTooLarge,
        'payload-too-large',
      );
    }
    final contentType = request.headers.contentType?.mimeType ?? '';
    if (contentType != ContentType.json.mimeType) {
      throw const _OfflineNearbyJsonRequestException(
        HttpStatus.badRequest,
        'invalid-content-type',
      );
    }
    try {
      final body = await utf8.decoder
          .bind(request)
          .join()
          .timeout(const Duration(seconds: 5));
      final decoded = jsonDecode(body);
      if (decoded is! Map) {
        throw const FormatException('Expected JSON object');
      }
      return Map<String, dynamic>.from(decoded);
    } on TimeoutException {
      throw const _OfflineNearbyJsonRequestException(
        HttpStatus.requestTimeout,
        'request-timeout',
      );
    } on FormatException {
      throw const _OfflineNearbyJsonRequestException(
        HttpStatus.badRequest,
        'invalid-json',
      );
    } on Object {
      throw const _OfflineNearbyJsonRequestException(
        HttpStatus.badRequest,
        'invalid-payload',
      );
    }
  }
}
