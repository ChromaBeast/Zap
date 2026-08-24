import 'package:cloud_functions/cloud_functions.dart';

/// Thrown for every failed Cloud Function call regardless of transport
/// (plugin or desktop REST fallback). Field names mirror
/// [FirebaseFunctionsException] so error-handling sites keep semantics.
class ZapCallableException implements Exception {
  final String code;
  final String message;
  final dynamic details;

  ZapCallableException(this.code, this.message, [this.details]);

  factory ZapCallableException.from(Object error) {
    if (error is ZapCallableException) return error;
    if (error is FirebaseFunctionsException) {
      return ZapCallableException(
        error.code,
        error.message ?? error.code,
        error.details,
      );
    }
    return ZapCallableException('unknown', error.toString());
  }

  @override
  String toString() => 'ZapCallableException($code): $message';
}
