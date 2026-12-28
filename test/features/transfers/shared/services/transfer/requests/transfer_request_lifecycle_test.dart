import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_callable_exception.dart';
import 'package:zap/shared/state/zap.dart';
import 'transfer_request_lifecycle_fakes.dart';

Map<String, Object?> pending({String status = 'pending', int timestamp = 1}) =>
    {
      'status': status,
      'senderId': 'sender',
      'senderName': 'Sender',
      'fileName': 'a.txt',
      'fileSize': 10,
      'timestamp': timestamp
    };

void main() {
  late RequestAuth auth;
  late RequestDatabase db;
  late RequestFunctions functions;
  late TransferRequestService service;
  var guards = 0;
  setUp(() {
    Zap.testMode = true;
    auth = RequestAuth();
    db = RequestDatabase();
    functions = RequestFunctions();
    guards = 0;
    service = TransferRequestService(
        authService: auth,
        db: db,
        firestore: RequestFirestore(),
        functions: functions,
        authGuard: ({bool requireVerifiedEmail = false}) async {
          expect(requireVerifiedEmail, isTrue);
          guards++;
        });
  });
  tearDown(() async {
    service.onClose();
    await auth.changes.close();
    await db.dispose();
  });

  test('refresh sorts pending requests and ignores resolved or malformed rows',
      () async {
    final ref = db.ref('users/sender/transfer_requests') as RequestRef;
    ref.value = {
      'later': pending(timestamp: 20),
      'first': pending(timestamp: 2),
      'resolved': pending(status: 'accepted'),
      'bad': 'invalid'
    };
    await service.refreshPendingRequests();
    expect(service.incomingRequests.map((r) => r.id), ['first', 'later']);
    expect(ref.order, 'status');
    expect(ref.match, 'pending');
    ref.value = null;
    await service.refreshPendingRequests();
    expect(service.incomingRequests, isEmpty);
  });

  test('an accept whose answer was lost is checked against the request',
      () async {
    final ref = db.ref('users/sender/transfer_requests/r1') as RequestRef;
    final lost = ZapCallableException('unavailable', 'no answer');
    ref.value = {...pending(status: 'accepted'), 'acceptedDeviceId': 'mine'};
    expect(await service.acceptTookEffect('r1', 'mine', lost), isTrue);
    expect(await service.acceptTookEffect('r1', 'mine', StateError('network')),
        isTrue);
    expect(await service.acceptTookEffect('r1', 'other', lost), isFalse);
    Future<bool> tookEffect(List<String> ids) => service.acceptTookEffect(
        'r1', 'mine', lost, acceptedSenderTransferIds: ids);
    expect(await tookEffect(['f1']), isFalse);
    ref.value = {
      ...pending(status: 'accepted'),
      'acceptedDeviceId': 'mine',
      'acceptedSenderTransferIds': ['f1', 'f2'],
    };
    expect(await tookEffect(['f2', 'f1']), isTrue);
    // An earlier accept of other files is not this one.
    expect(await tookEffect(['f1']), isFalse);
    expect(await service.acceptTookEffect('r1', 'mine', lost), isFalse);
    // A clear refusal is final, whatever the request says.
    expect(
        await service.acceptTookEffect('r1', 'mine',
            ZapCallableException('failed-precondition', 'handled')),
        isFalse);
    ref.value = pending();
    expect(await service.acceptTookEffect('r1', 'mine', lost), isFalse);
    ref.readError = StateError('network');
    expect(await service.acceptTookEffect('r1', 'mine', lost), isFalse);
  });

  test('permission failure clears requests; other read failures propagate',
      () async {
    final ref = db.ref('users/sender/transfer_requests') as RequestRef;
    ref.value = {'a': pending()};
    await service.refreshPendingRequests();
    ref.readError = StateError('PERMISSION_DENIED');
    await service.refreshPendingRequests();
    expect(service.incomingRequests, isEmpty);
    ref.readError = StateError('network');
    await expectLater(service.refreshPendingRequests(), throwsStateError);
    expect(service.isPermissionDeniedReadError('permission denied'), isTrue);
    expect(service.isPermissionDeniedReadError('permission-denied'), isTrue);
  });

  test('auth stream subscribes, receives sorted data, clears on signout',
      () async {
    service.onInit();
    auth.changes.add(auth.user);
    final ref = db.refs['users/sender/transfer_requests']!;
    ref.emit({
      'b': pending(timestamp: 10),
      'a': pending(timestamp: 1),
      'rejected': pending(status: 'rejected'),
      'bad': 42
    });
    expect(service.incomingRequests.map((r) => r.id), ['a', 'b']);
    ref.emit(null);
    expect(service.incomingRequests, isEmpty);
    ref.emit({'a': pending()});
    auth.changes.add(null);
    expect(service.incomingRequests, isEmpty);
  });

  test('listen errors clear stale requests', () async {
    service.onInit();
    auth.changes.add(auth.user);
    final ref = db.refs['users/sender/transfer_requests']!;
    ref.emit({'a': pending()});
    ref.events.addError(StateError('permission-denied'));
    expect(service.incomingRequests, isEmpty);
  });

  test(
      'watch exposes pending, resolved and missing states and cancels subscription',
      () async {
    final observed = <TransferRequest?>[];
    final subscription =
        service.watchRequest('friend', 'request').listen(observed.add);
    final ref = db.refs['users/friend/transfer_requests/request']!;
    ref.emit(pending());
    ref.emit(pending(status: 'accepted'));
    ref.emit(null);
    await Future<void>.delayed(Duration.zero);
    expect(observed.map((r) => r?.status),
        [TransferRequestStatus.pending, TransferRequestStatus.accepted, null]);
    await subscription.cancel();
    expect(ref.events.hasListener, isFalse);
  });

  test('watch forwards read errors and closes', () async {
    final errors = <Object>[];
    var closed = false;
    service.watchRequest('friend', 'broken').listen((_) {}, onError: errors.add,
        onDone: () {
      closed = true;
    });
    db.refs['users/friend/transfer_requests/broken']!.events
        .addError(StateError('network'));
    await Future<void>.delayed(Duration.zero);
    expect(errors.single, isA<StateError>());
    expect(closed, isTrue);
  });

  test(
      'batch create and accept/reject/cancel use authenticated structured payloads',
      () async {
    final id = await service.sendRequest(
        recipientUid: 'friend',
        fileName: 'batch',
        fileSize: 10,
        senderDeviceId: 'phone',
        recipientDeviceId: 'tablet',
        senderTransferId: 'a',
        files: const [
          TransferRequestFile(
              fileName: 'a.txt', fileSize: 10, senderTransferId: 'a')
        ]);
    await service.acceptRequest(id, 'tablet', acceptedSenderTransferIds: ['a']);
    await service.rejectRequest(id);
    await service.cancelRequest(id, recipientUid: 'friend');
    expect(functions.calls.map((c) => c.name), [
      'CreateTransferRequest',
      'RespondTransferRequest',
      'RespondTransferRequest',
      'RespondTransferRequest'
    ]);
    expect(functions.calls.first.payload['files'], [
      {'fileName': 'a.txt', 'fileSize': 10, 'senderTransferId': 'a'}
    ]);
    expect(functions.calls[1].payload['acceptedSenderTransferIds'], ['a']);
    expect(functions.calls[2].payload['action'], 'rejected');
    expect(functions.calls[3].payload['recipientUid'], 'friend');
    expect(guards, 4);
  });

  test('signed out cannot create and responses never call cloud functions',
      () async {
    auth.user = null;
    await expectLater(
        service.sendRequest(recipientUid: 'friend', fileName: 'a', fileSize: 1),
        throwsA(isA<Exception>()));
    await service.acceptRequest('a', 'device');
    await service.rejectRequest('a');
    await service.cancelRequest('a');
    await service.refreshPendingRequests();
    expect(functions.calls, isEmpty);
    expect(guards, 0);
  });

  test(
      'rejects missing request id and permanent callable failures without retry',
      () async {
    functions.outcomes.add({});
    await expectLater(
        service.sendRequest(recipientUid: 'friend', fileName: 'a', fileSize: 1),
        throwsA(isA<Exception>()));
    functions.outcomes.add(FirebaseFunctionsException(
        code: 'permission-denied', message: 'blocked'));
    await expectLater(service.rejectRequest('a'), throwsA(isA<Exception>()));
    expect(functions.calls, hasLength(2));
  });

  test('rate limit isolates recipient and account and resets with auth changes',
      () {
    service.onInit();
    auth.changes.add(auth.user);
    expect(service.rateLimitRemaining('friend'), isNull);
    for (var i = 0; i < service.clientRateLimitMax + 1; i++) {
      service.recordRequestSent('friend');
    }
    expect(service.rateLimitRemaining('friend'), isNotNull);
    expect(service.rateLimitRemaining('other'), isNull);
    service.markRateLimited('other');
    expect(service.rateLimitRemaining('other'), isNotNull);
    auth.user = RequestUser('other-account');
    auth.changes.add(auth.user);
    expect(service.rateLimitRemaining('friend'), isNull);
    expect(service.clientRateLimitWindow, const Duration(minutes: 1));
  });
}
