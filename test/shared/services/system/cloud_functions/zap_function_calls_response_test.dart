import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_callable_exception.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_function_calls_response.dart';

void main() {
  test('decodes callable result and data protocol variants', () {
    expect(
        decodeZapCallableResponse(200, '{"result":{"ok":true}}'), {'ok': true});
    expect(decodeZapCallableResponse(200, '{"data":null}'), isNull);
  });
  test('normalizes desktop auth errors for refresh/retry', () {
    expect(
        () => decodeZapCallableResponse(401,
            '{"error":{"status":"UNAUTHENTICATED","message":"Sign in","details":{"retry":true}}}'),
        throwsA(isA<ZapCallableException>()
            .having((e) => e.code, 'code', 'unauthenticated')
            .having((e) => e.details, 'details', {'retry': true})));
    expect(
        () => decodeZapCallableResponse(
            403, '{"error":{"status":"PERMISSION_DENIED"}}'),
        throwsA(isA<ZapCallableException>()
            .having((e) => e.code, 'code', 'permission-denied')));
  });
  test('rejects invalid JSON and missing protocol results', () {
    for (final body in ['<html>Error</html>', '[]', '{}']) {
      expect(() => decodeZapCallableResponse(200, body),
          throwsA(isA<ZapCallableException>()));
    }
  });
}
