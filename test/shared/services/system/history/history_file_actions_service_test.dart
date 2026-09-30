import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/services/system/history/history_file_actions_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('zap/file_actions');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Directory directory;
  late File file;
  late List<MethodCall> calls;

  setUp(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    directory = await Directory.systemTemp.createTemp('zap-file-actions-');
    file = await File('${directory.path}/received.txt').writeAsString('hello');
    calls = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return true;
    });
  });

  tearDown(() async {
    messenger.setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
    await directory.delete(recursive: true);
  });

  test('Android open requests a viewer instead of the share sheet', () async {
    expect(await HistoryFileActionsService().openPath(file.path), isTrue);
    expect(calls, hasLength(1));
    expect(calls.single.method, 'openFile');
    expect(calls.single.arguments, {'path': file.path});
  });

  test('missing file never launches the viewer', () async {
    expect(
      await HistoryFileActionsService().openPath('${directory.path}/missing'),
      isFalse,
    );
    expect(calls, isEmpty);
  });

  test('no viewer does not fall back to sharing', () async {
    messenger.setMockMethodCallHandler(channel, (_) async => false);
    expect(await HistoryFileActionsService().openPath(file.path), isFalse);
  });

  test('platform failure does not fall back to sharing', () async {
    messenger.setMockMethodCallHandler(channel, (_) async {
      throw PlatformException(code: 'open-file');
    });
    expect(await HistoryFileActionsService().openPath(file.path), isFalse);
  });

  test('missing platform implementation does not fall back to sharing',
      () async {
    messenger.setMockMethodCallHandler(channel, null);
    expect(await HistoryFileActionsService().openPath(file.path), isFalse);
  });
}
