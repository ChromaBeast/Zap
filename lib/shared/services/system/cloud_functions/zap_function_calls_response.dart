import 'dart:convert';
import 'zap_callable_exception.dart';

dynamic decodeZapCallableResponse(int statusCode, String body) {
  dynamic decoded;
  try {
    decoded = jsonDecode(body);
  } on FormatException {
    throw ZapCallableException(
        'internal', 'Invalid callable response ($statusCode)');
  }
  if (decoded is! Map) {
    throw ZapCallableException(
        'internal', 'Invalid callable response ($statusCode)');
  }
  if (statusCode == 200 && !decoded.containsKey('error')) {
    if (decoded.containsKey('result')) return decoded['result'];
    if (decoded.containsKey('data')) return decoded['data'];
    throw ZapCallableException('internal', 'Callable result is missing');
  }
  final error = decoded['error'];
  var code = 'internal';
  var message = 'Callable failed ($statusCode)';
  dynamic details;
  if (error is Map) {
    details = error['details'];
    final status = error['status'];
    // HTTP onCall uses UNAUTHENTICATED; plugin callers expect unauthenticated.
    if (status is String && status.isNotEmpty) {
      code = status.toLowerCase().replaceAll('_', '-');
    }
    final rawMessage = error['message'];
    if (rawMessage is Map && rawMessage['message'] != null) {
      message = rawMessage['message'].toString();
    } else if (rawMessage is String && rawMessage.isNotEmpty) {
      message = rawMessage;
    }
  } else if (error is String && error.isNotEmpty) {
    message = error;
  }
  throw ZapCallableException(code, message, details);
}
