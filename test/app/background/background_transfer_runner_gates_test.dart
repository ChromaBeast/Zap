import 'package:flutter/services.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:mockito/mockito.dart';
import 'package:zap/app/background/background_transfer_runner.dart';
import 'package:zap/features/transfers/shared/services/transfer/background/background_transfer_job_store.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../../shared/get_storage_test_support.dart';

class _Service extends Mock implements ServiceInstance {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('zap/live_updates');
  final calls = <MethodCall>[];
  late GetStorage storage;
  late ReceivePreferencesService preferences;

  setUpAll(() async {
    await initTestStorage('background_runner_gates');
    await GetStorage.init();
    storage = GetStorage();
  });
  setUp(() async {
    Zap.reset();
    await storage.erase();
    calls.clear();
    preferences = Zap.put(ReceivePreferencesService(storage: storage));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
  });
  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    Zap.reset();
    await storage.save();
  });

  for (final disabled in [true, false]) {
    test(
        disabled
            ? 'disabled receive ends pending notification'
            : 'revoked trust ends pending notification', () async {
      preferences.setBackgroundReceive(!disabled);
      if (disabled) preferences.setFriendAutoAccept('sender', true);
      final store = BackgroundTransferJobStore();
      store.addPendingAccept(BackgroundAcceptJob(
        requestId: ' request-1 ',
        senderId: 'sender',
        filename: 'photo.jpg',
        timestampMs: DateTime.now().millisecondsSinceEpoch,
      ));

      await BackgroundTransferRunner(service: _Service()).drainPendingAccepts();

      expect(calls, hasLength(1));
      expect(calls.single.method, 'failLiveTransfer');
      expect(
          calls.single.arguments, containsPair('transferId', 'req:request-1'));
      expect(calls.single.arguments, containsPair('ongoing', false));
      expect(
          calls.single.arguments,
          containsPair(
              'body',
              disabled
                  ? 'Failed: Background receive disabled'
                  : 'Failed: Sender is no longer trusted'));
      expect(store.hasPending, isFalse);
      // No request or WebRTC service is registered: gates must stop before
      // network initialization or acceptance.
      await BackgroundTransferRunner(service: _Service()).drainPendingAccepts();
      expect(calls, hasLength(1));
    });
  }
}
