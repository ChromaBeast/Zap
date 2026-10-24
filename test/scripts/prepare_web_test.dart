import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../scripts/prepare_web.dart' as setup;

void main() {
  test('accepts a wasm module only with its verified release checksum', () {
    final bytes = [0, 97, 115, 109, 1, 0, 0, 0];
    final digest = 'sha256:${sha256.convert(bytes)}';
    setup.validateWasm(bytes, digest);
    expect(() => setup.validateWasm([...bytes, 0], digest), throwsStateError);
    final html = '<html>404</html>'.codeUnits;
    expect(() => setup.validateWasm(html, 'sha256:${sha256.convert(html)}'),
        throwsStateError);
  });
}
