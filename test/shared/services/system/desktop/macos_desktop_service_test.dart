import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/services/system/desktop/macos_desktop_service.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('zap/macos/test');
  final calls = <String>[];
  late MacOSDesktopService service;
  setUp(() {
    calls.clear();
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel,
        (call) async {
      calls.add(call.method);
      if (call.method == 'installUpdate') {
        expect(call.arguments, {'path': '/tmp/Zap-Update.zip'});
      }
      return true;
    });
    service = MacOSDesktopService(
        channel: channel,
        prepareToQuit: () async {
          calls.add('flush');
        });
    service.initialize();
  });
  tearDown(() {
    service.onClose();
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });
  test('flushes durable state before native update handoff', () async {
    await service.installUpdate('/tmp/Zap-Update.zip');
    expect(calls, ['flush', 'installUpdate']);
  });
  test('failed flush prevents quitting or installing', () async {
    service.onClose();
    service = MacOSDesktopService(
        channel: channel,
        prepareToQuit: () async {
          throw StateError('disk unavailable');
        });
    service.initialize();
    await expectLater(
        service.installUpdate('/tmp/Zap-Update.zip'), throwsStateError);
    expect(calls, isEmpty);
  });
  test('notification click shows the native window', () async {
    await service.show();
    expect(calls, ['show']);
  });
  test('native quit request waits for the durable flush', () async {
    await binding.defaultBinaryMessenger.handlePlatformMessage(
      channel.name,
      const StandardMethodCodec()
          .encodeMethodCall(const MethodCall('prepareToQuit')),
      (response) {
        expect(const StandardMethodCodec().decodeEnvelope(response!), true);
      },
    );
    expect(calls, ['flush']);
  });
}
