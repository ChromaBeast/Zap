import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/share/shared_files_channel.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;
  const channel = SharedFilesChannel.channel;
  final received = <String>[];

  void onShared(List<String> paths, {required bool outOfSpace}) =>
      received.add('${paths.join(',')} $outOfSpace');

  setUp(received.clear);
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('delivers shares that waited and shares that arrive later', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method != 'ready') return null;
      return [
        {
          'paths': ['/cache/report.zapnoext', '/cache/Makefile'],
          'outOfSpace': false,
        }
      ];
    });
    final files = SharedFilesChannel();
    addTearDown(files.close);

    await files.listen(onShared);
    // Names reach Zap as they are, with or without an extension.
    expect(received, ['/cache/report.zapnoext,/cache/Makefile false']);

    await messenger.handlePlatformMessage(
      channel.name,
      const StandardMethodCodec().encodeMethodCall(
          const MethodCall('shared', {'paths': <String>[], 'outOfSpace': true})),
      (_) {},
    );
    expect(received, hasLength(2));
    expect(received.last, ' true');
  });

  test('a release without the native side is no error', () async {
    final files = SharedFilesChannel();
    addTearDown(files.close);
    await files.listen(onShared);
    expect(received, isEmpty);
  });

  test('Android takes the files before the plugins read the intent', () {
    final activity =
        File('android/app/src/main/kotlin/com/sheersh/zap/MainActivity.kt')
            .readAsStringSync();
    for (final handler in [
      'onCreate(savedInstanceState)',
      'onNewIntent(intent)'
    ]) {
      final handOver = activity.indexOf('super.$handler');
      expect(handOver, isPositive);
      final start = activity.lastIndexOf('override fun', handOver);
      expect(activity.substring(start, handOver),
          contains('sharedFiles.accept(intent)'));
    }
  });
}
