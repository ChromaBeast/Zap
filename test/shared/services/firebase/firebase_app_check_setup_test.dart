import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:zap/shared/services/firebase/firebase_app_check_setup.dart';

class _FakeAppCheck extends Fake implements FirebaseAppCheck {
  AndroidAppCheckProvider? android;
  AppleAppCheckProvider? apple;
  bool throwOnActivate = false;
  int calls = 0;

  @override
  Future<void> activate({
    WebProvider? webProvider,
    WebProvider? providerWeb,
    AndroidProvider androidProvider = AndroidProvider.playIntegrity,
    AppleProvider appleProvider = AppleProvider.deviceCheck,
    AndroidAppCheckProvider providerAndroid =
        const AndroidPlayIntegrityProvider(),
    AppleAppCheckProvider providerApple = const AppleDeviceCheckProvider(),
    WindowsAppCheckProvider providerWindows = const WindowsDebugProvider(),
  }) async {
    calls++;
    if (throwOnActivate) throw StateError('boom');
    android = providerAndroid;
    apple = providerApple;
  }
}

void main() {
  test('skips unsupported platforms', () async {
    final fake = _FakeAppCheck();
    await activateFirebaseAppCheck(
        appCheck: fake, isSupported: false, isDebug: false);
    expect(fake.calls, 0);
  });

  test('uses attestation providers in release', () async {
    final fake = _FakeAppCheck();
    await activateFirebaseAppCheck(
        appCheck: fake, isSupported: true, isDebug: false);
    expect(fake.android, isA<AndroidPlayIntegrityProvider>());
    expect(fake.apple, isA<AppleAppAttestWithDeviceCheckFallbackProvider>());
  });

  test('uses debug providers in debug builds', () async {
    final fake = _FakeAppCheck();
    await activateFirebaseAppCheck(
        appCheck: fake, isSupported: true, isDebug: true);
    expect(fake.android, isA<AndroidDebugProvider>());
    expect(fake.apple, isA<AppleDebugProvider>());
  });

  test('swallows activation failures', () async {
    final fake = _FakeAppCheck()..throwOnActivate = true;
    await activateFirebaseAppCheck(
        appCheck: fake, isSupported: true, isDebug: false);
    expect(fake.calls, 1);
  });
}
