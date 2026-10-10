import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/feedback/transfer_feedback_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <MethodCall>[];
  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      calls.add(call);
      return null;
    });
  });
  tearDown(() => TestDefaultBinaryMessengerBinding
      .instance.defaultBinaryMessenger
      .setMockMethodCallHandler(SystemChannels.platform, null));
  testWidgets(
      'transfer and connection events use matching haptic and sound severity',
      (tester) async {
    final service = TransferFeedbackService();
    service.onTransferStarted();
    service.onTransferCompleted();
    service.onTransferFailed();
    service.onTransferCancelled();
    service.onFileReceived();
    service.onPeerDiscovered();
    service.onConnectionEstablished();
    service.onConnectionLost();
    service.onError();
    service.onSuccess();
    service.onTransferProgress();
    await tester.pump();
    expect(
        calls
            .where((c) => c.method == 'HapticFeedback.vibrate')
            .map((c) => c.arguments),
        [
          'HapticFeedbackType.lightImpact',
          'HapticFeedbackType.mediumImpact',
          'HapticFeedbackType.heavyImpact',
          'HapticFeedbackType.lightImpact',
          'HapticFeedbackType.selectionClick',
          'HapticFeedbackType.selectionClick',
          'HapticFeedbackType.lightImpact',
          'HapticFeedbackType.heavyImpact',
          null,
          'HapticFeedbackType.mediumImpact'
        ]);
    expect(
        calls
            .where((c) => c.method == 'SystemSound.play')
            .map((c) => c.arguments),
        [
          'SystemSoundType.click',
          'SystemSoundType.click',
          'SystemSoundType.alert',
          'SystemSoundType.alert',
          'SystemSoundType.click',
          'SystemSoundType.click',
          'SystemSoundType.click',
          'SystemSoundType.alert',
          'SystemSoundType.alert',
          'SystemSoundType.click'
        ]);
  });
  testWidgets('batch completion produces two pulses with one sound',
      (tester) async {
    TransferFeedbackService().onBatchCompleted(3);
    await tester.pump(const Duration(milliseconds: 99));
    expect(
        calls.where((c) => c.method == 'HapticFeedback.vibrate'), hasLength(1));
    await tester.pump(const Duration(milliseconds: 1));
    expect(
        calls.where((c) => c.method == 'HapticFeedback.vibrate'), hasLength(2));
    expect(calls.where((c) => c.method == 'SystemSound.play'), hasLength(1));
  });
  testWidgets(
      'disabled settings suppress feedback including deferred batch pulse',
      (tester) async {
    final service =
        TransferFeedbackService(enableHaptics: false, enableSounds: false);
    service.onTransferStarted();
    service.onTransferCompleted();
    service.onTransferFailed();
    service.onTransferCancelled();
    service.onFileReceived();
    service.onPeerDiscovered();
    service.onConnectionEstablished();
    service.onConnectionLost();
    service.onError();
    service.onSuccess();
    service.onBatchCompleted(2);
    await tester.pump(const Duration(seconds: 1));
    expect(calls, isEmpty);
  });
}
