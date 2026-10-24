import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_browser_receive_buffer.dart';

void main() {
  test('verifies exact size and checksum across stored typed chunks', () async {
    final buffer = WebRTCBrowserReceiveBuffer();
    buffer.add(Uint8List.fromList([1, 2]));
    buffer.add(Uint8List.fromList([3, 4, 5]));
    final digest = sha256.convert([1, 2, 3, 4, 5]).toString();
    expect(await buffer.verify(size: 5, expectedSha256: digest.toUpperCase()),
        isTrue);
    expect(await buffer.verify(size: 5, expectedSha256: 'bad'), isFalse);
    expect(await buffer.verify(size: 4), isFalse);
    buffer.clear();
    expect(buffer.chunks, isEmpty);
    expect(buffer.length, 0);
    expect(await buffer.verify(size: 0), isTrue);
  });

  test('memory budget rejects excess bytes before retaining them', () {
    final buffer = WebRTCBrowserReceiveBuffer(byteLimit: 3);
    buffer.add(Uint8List(3));
    expect(() => buffer.add(Uint8List(1)), throwsStateError);
    expect(buffer.length, 3);
    expect(buffer.chunks, hasLength(1));
    expect(WebRTCBrowserReceiveBuffer.maxBytes, 128 * 1024 * 1024);
  });
}
