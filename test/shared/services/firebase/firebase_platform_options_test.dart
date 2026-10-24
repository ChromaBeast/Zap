import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/firebase_options.dart';
import 'package:zap/shared/services/firebase/firebase_platform_options.dart';

void main() {
  const webConfig = {
    'FIREBASE_WEB_API_KEY': 'public-api-key',
    'FIREBASE_WEB_APP_ID': '1:123:web:test',
    'FIREBASE_WEB_MESSAGING_SENDER_ID': '123',
    'FIREBASE_WEB_PROJECT_ID': 'test-project',
    'FIREBASE_WEB_AUTH_DOMAIN': 'test-project.firebaseapp.com',
    'FIREBASE_WEB_DATABASE_URL': 'https://test-project.firebaseio.com',
  };
  test('web options use supplied public config without generated web options',
      () {
    final options = firebaseWebOptions(environment: webConfig);
    expect(options.apiKey, webConfig['FIREBASE_WEB_API_KEY']);
    expect(options.appId, webConfig['FIREBASE_WEB_APP_ID']);
    expect(options.projectId, 'test-project');
    expect(options.authDomain, 'test-project.firebaseapp.com');
    expect(options.databaseURL, 'https://test-project.firebaseio.com');
    expect(options.storageBucket, isNull);
  });
  test('missing web configuration reports required define names', () {
    expect(
      () => firebaseWebOptions(environment: {
        ...webConfig,
        'FIREBASE_WEB_DATABASE_URL': '',
      }),
      throwsA(isA<StateError>().having(
        (error) => error.message,
        'message',
        contains('FIREBASE_WEB_DATABASE_URL'),
      )),
    );
  });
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
