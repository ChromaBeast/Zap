import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/firebase_options.dart';
import 'package:zap/shared/services/firebase/firebase_platform_options.dart';

void main() {
  test('macOS uses registered Apple app with the shared bundle identifier', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
    });
    final options = firebasePlatformOptions();
    expect(options.iosBundleId, 'com.sheersh.zap');
    expect(
        options,
        DefaultFirebaseOptions.isDev
            ? DefaultFirebaseOptions.iosDev
            : DefaultFirebaseOptions.iosProd);
  });
  test('Android keeps its existing Firebase configuration', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
    });
    expect(firebasePlatformOptions(), DefaultFirebaseOptions.currentPlatform);
  });
}
