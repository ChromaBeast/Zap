import 'dart:convert';
import 'dart:io';

class OfflineNearbyJsonRequestException implements Exception {
  const OfflineNearbyJsonRequestException(this.statusCode, this.errorCode);

  final int statusCode;
  final String errorCode;
}

/// Pure validation/decoding contract shared by the HTTP server and tests.
class OfflineNearbyRequestPayload {
  const OfflineNearbyRequestPayload._();

  static void validateHeaders({
    required int contentLength,
    required String contentType,
    required int maxContentLength,
  }) {
    if (contentLength <= 0) {
      throw const OfflineNearbyJsonRequestException(
        HttpStatus.badRequest,
        'missing-content-length',
      );
    }
    if (contentLength > maxContentLength) {
      throw const OfflineNearbyJsonRequestException(
        HttpStatus.requestEntityTooLarge,
        'payload-too-large',
      );
    }
    if (contentType != ContentType.json.mimeType) {
      throw const OfflineNearbyJsonRequestException(
        HttpStatus.badRequest,
        'invalid-content-type',
      );
    }
  }

  static Map<String, dynamic> decodeBody(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is! Map) {
        throw const FormatException('Expected JSON object');
      }
      return Map<String, dynamic>.from(decoded);
    } on FormatException {
      throw const OfflineNearbyJsonRequestException(
        HttpStatus.badRequest,
        'invalid-json',
      );
    } on Object {
      throw const OfflineNearbyJsonRequestException(
        HttpStatus.badRequest,
        'invalid-payload',
      );
    }
  }
}

/// Writes [body] as a JSON request with its length set, because receivers
/// refuse bodies that arrive without a Content-Length.
void writeNearbyJson(HttpClientRequest request, Map<String, Object?> body) {
  final bytes = utf8.encode(jsonEncode(body));
  request.headers.contentType = ContentType.json;
  request.contentLength = bytes.length;
  request.add(bytes);
}
