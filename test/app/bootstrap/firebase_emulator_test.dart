import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/bootstrap/firebase_emulator.dart';

void main() {
  group('parseFirebaseEmulatorHost', () {
    test('is off for an empty or blank define', () {
      expect(parseFirebaseEmulatorHost(''), isNull);
      expect(parseFirebaseEmulatorHost('   '), isNull);
    });

    test('is on for a host and trims it', () {
      expect(parseFirebaseEmulatorHost('10.0.2.2'), '10.0.2.2');
      expect(parseFirebaseEmulatorHost(' 127.0.0.1 '), '127.0.0.1');
    });
  });

  test('is off when the define is absent', () {
    expect(kFirebaseEmulatorHost, isEmpty);
    expect(firebaseEmulatorEnabled, isFalse);
  });

  test('connectFirebaseEmulators is a no-op without a host', () async {
    await connectFirebaseEmulators(host: '');
  });
}
