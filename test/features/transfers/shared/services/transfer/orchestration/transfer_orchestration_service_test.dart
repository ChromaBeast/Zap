import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/orchestration/transfer_orchestration_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';
import '../../../../../../shared/get_storage_test_support.dart';
import '../requests/transfer_request_lifecycle_fakes.dart';

class _Direct extends Fake implements DirectTransferService {
  bool warm = false;
  @override
  bool hasReusableWarmConnection(DirectTransferTarget target) => warm;
}

class _Device extends Fake implements DeviceService {
  @override
  String get currentDeviceId => 'sender-device';
}

void main() {
  late GetStorage storage;
  late RequestAuth auth;
  late RequestFunctions functions;
  late TransferRequestService requests;
  late _Direct direct;
  TransferOrchestrationService service() => TransferOrchestrationService(
      authService: auth,
      requestService: requests,
      directTransferService: direct,
      deviceService: _Device(),
      storage: storage);
  setUp(() async {
    Zap.reset();
    Zap.testMode = true;
    storage = await initTestStorage('orchestration');
    auth = RequestAuth();
    functions = RequestFunctions();
    direct = _Direct();
    requests = TransferRequestService(
        authService: auth,
        db: RequestDatabase(),
        firestore: RequestFirestore(),
        functions: functions,
        authGuard: ({bool requireVerifiedEmail = false}) async {});
  });
  tearDown(() async {
    await auth.changes.close();
    Zap.reset();
  });

  test('reuses identical requests, debounces nudges, resolves and recreates',
      () async {
    final orchestrator = service();
    var nudges = 0;
    Future<TransferRequestDispatchResult> send() =>
        orchestrator.ensureFriendRequest(
            recipientUid: 'friend',
            fileName: 'a.txt',
            fileSize: 20,
            senderTransferId: 'a',
            sendNudge: (_) async {
              nudges++;
            });
    final first = await send();
    final repeated = await send();
    expect(first.reusedExisting, isFalse);
    expect(repeated.reusedExisting, isTrue);
    expect(repeated.requestId, first.requestId);
    expect(functions.calls, hasLength(1));
    expect(functions.calls.single.payload['senderDeviceId'], 'sender-device');
    expect(nudges, 1);
    orchestrator.markRequestResolved(first.requestId);
    orchestrator.markRequestResolved('missing');
    expect((await send()).reusedExisting, isFalse);
    expect(functions.calls, hasLength(2));
  });

  test('batch fingerprint separates different file lists and sender accounts',
      () async {
    final orchestrator = service();
    Future<TransferRequestDispatchResult> send(String id) =>
        orchestrator.ensureFriendRequest(
            recipientUid: 'friend',
            fileName: 'batch',
            fileSize: 10,
            files: [
              TransferRequestFile(
                  fileName: 'file', fileSize: 10, senderTransferId: id)
            ],
            sendNudge: (_) async {});
    final a = await send('a');
    expect((await send('a')).requestId, a.requestId);
    expect((await send('b')).requestId, isNot(a.requestId));
    auth.user = RequestUser('other');
    expect((await send('a')).requestId, isNot(a.requestId));
    expect(functions.calls, hasLength(3));
  });

  test(
      'hydrates recent persisted requests and ignores expired or malformed entries',
      () async {
    await storage.write('transfer.pendingRequests.v1', {
      'sender::friend::a.txt|20|a': {
        'requestId': 'saved',
        'createdAtMs': DateTime.now().millisecondsSinceEpoch
      },
      'expired': {'requestId': 'old', 'createdAtMs': 0},
      'ignored': 'invalid',
    });
    final orchestrator = service()..onInit();
    final result = await orchestrator.ensureFriendRequest(
        recipientUid: 'friend',
        fileName: 'a.txt',
        fileSize: 20,
        senderTransferId: 'a',
        sendNudge: (_) async {});
    expect(result.requestId, 'saved');
    expect(result.reusedExisting, isTrue);
    expect(functions.calls, isEmpty);
    orchestrator.markRequestResolved('saved');
    expect(storage.read<Map>('transfer.pendingRequests.v1'), isEmpty);
    orchestrator.onClose();
  });

  test('warm connections and nudge cooldown suppress redundant device wakeups',
      () async {
    final orchestrator = service();
    var nudges = 0;
    Future<bool> nudge(String device) => orchestrator.sendDeviceNudgeIfNeeded(
        recipientUid: 'friend',
        recipientDeviceId: device,
        fileName: 'a.txt',
        send: () async {
          nudges++;
        });
    direct.warm = true;
    expect(await nudge('phone'), isFalse);
    direct.warm = false;
    expect(await nudge('phone'), isTrue);
    expect(await nudge('phone'), isFalse);
    expect(await nudge('tablet'), isTrue);
    expect(nudges, 2);
  });

  test('failed device nudge can retry immediately and resolve honors injection',
      () async {
    final orchestrator = service();
    expect(TransferOrchestrationService.resolve(orchestration: orchestrator),
        same(orchestrator));
    await expectLater(
        orchestrator.sendDeviceNudgeIfNeeded(
            recipientUid: 'friend',
            recipientDeviceId: 'phone',
            fileName: 'a',
            send: () async {
              throw StateError('network');
            }),
        throwsStateError);
    expect(
        await orchestrator.sendDeviceNudgeIfNeeded(
            recipientUid: 'friend',
            recipientDeviceId: 'phone',
            fileName: 'a',
            send: () async {}),
        isTrue);
  });
}
