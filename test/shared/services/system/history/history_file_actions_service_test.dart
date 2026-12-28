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

  test('auto-open is limited to passive types by the name on disk', () {
    for (final name in ['a.jpg', 'B.PNG', 'c.mp3', 'd.mp4', 'e.pdf', 'f.txt']) {
      expect(HistoryFileActionsService.canAutoOpen('/x/$name'), isTrue,
          reason: name);
    }
    for (final name in [
      'a.exe',
      'photo.jpg.bat',
      'a.apk',
      'a.html',
      'a.svg',
      'a.docm',
      'a.zip',
      'a.url',
      'noextension',
      'jpg',
    ]) {
      expect(HistoryFileActionsService.canAutoOpen('/x/$name'), isFalse,
          reason: name);
    }
  });

  test('a received file opens by itself only when asked and passive', () async {
    final service = HistoryFileActionsService();
    await service.handleReceived(file.path, autoOpen: false);
    final script =
        await File('${directory.path}/received.sh').writeAsString('echo');
    await service.handleReceived(script.path, autoOpen: true);
    expect(calls, isEmpty);
    await service.handleReceived(file.path, autoOpen: true);
    expect(calls.single.arguments, {'path': file.path});
  });

  test('Android still hands an APK to the system installer on a tap', () async {
    final apk = await File('${directory.path}/app.apk').writeAsString('x');
    expect(await HistoryFileActionsService().openPath(apk.path), isTrue);
    expect(calls.single.method, 'openFile');
    expect(calls.single.arguments, {'path': apk.path});
  });
}
