import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_payload.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/incoming_transfer_workflow_service.dart';

void main() {
  group('IncomingTransferWorkflowService', () {
    late _FakeIncomingTransferRequestStore requestStore;
    late _FakeIncomingTransferRuntime runtime;
    late IncomingTransferWorkflowService service;

    setUp(() {
      requestStore = _FakeIncomingTransferRequestStore();
      runtime = _FakeIncomingTransferRuntime();
      service = IncomingTransferWorkflowService(
        requestStore: requestStore,
        runtime: runtime,
      );
    });

    test('refreshPendingRequests ensures runtime and refreshes store',
        () async {
      await service.refreshPendingRequests();

      expect(runtime.ensureReadyCalls, 1);
      expect(requestStore.refreshCalls, 1);
    });

    test('promptIncomingRequestDialog retries until remote dialog succeeds',
        () async {
      runtime.friendPromptResults = [false, false];
      runtime.remotePromptResults = [false, true];

      final prompted = await service.promptIncomingRequestDialog(
        attempts: 3,
        delay: Duration.zero,
      );

      expect(prompted, isTrue);
      expect(runtime.ensureReadyCalls, 1);
      expect(requestStore.refreshCalls, 1);
      expect(runtime.friendPromptCalls, 2);
      expect(runtime.remotePromptCalls, 2);
    });

    test('promptIncomingRequestDialog swallows refresh failures', () async {
      requestStore.failRefresh = true;

      final prompted = await service.promptIncomingRequestDialog(
        attempts: 2,
        delay: Duration.zero,
      );

      expect(prompted, isFalse);
      expect(runtime.ensureReadyCalls, 1);
      expect(requestStore.refreshCalls, 1);
      expect(runtime.friendPromptCalls, 2);
      expect(runtime.remotePromptCalls, 2);
    });

    test('resolvePendingRequest retries until a matching request appears',
        () async {
      requestStore.onRefresh = () {
        if (requestStore.refreshCalls == 1) {
          requestStore.requests = const <TransferRequest>[];
        } else {
          requestStore.requests = [
            sampleTransferRequest(id: 'request-2'),
          ];
        }
      };

      final request = await service.resolvePendingRequest(
        const TransferRequestNotificationPayload(
          requestId: 'request-2',
          senderName: 'Sender',
          filename: 'sample.txt',
        ),
        attempts: 2,
        delay: Duration.zero,
      );

      expect(request?.id, 'request-2');
      expect(runtime.ensureReadyCalls, 1);
      expect(requestStore.refreshCalls, 2);
    });

    test('resolvePendingRequest falls back to sender and filename matching',
        () async {
      requestStore.requests = [
        sampleTransferRequest(
          id: 'request-1',
          senderId: 'sender-1',
          fileName: null,
          files: const [
            TransferRequestFile(fileName: 'bundle.zip', fileSize: 12),
            TransferRequestFile(fileName: 'second.txt', fileSize: 8),
          ],
        ),
      ];

      final request = await service.resolvePendingRequest(
        const TransferRequestNotificationPayload(
          senderId: 'sender-1',
          senderName: 'Sender',
          filename: 'bundle.zip',
        ),
      );

      expect(request?.id, 'request-1');
      expect(runtime.ensureReadyCalls, 1);
      expect(requestStore.refreshCalls, 1);
    });

    test('an older notification matches a request whose name was cleaned',
        () async {
      requestStore.requests = [
        TransferRequest.fromMap('request-1', const {
          'status': 'pending',
          'senderId': 'sender-1',
          'fileName': 'notes: May?.txt',
          'fileSize': 12,
        }),
      ];

      final request = await service.resolvePendingRequest(
        const TransferRequestNotificationPayload(
          senderId: 'sender-1',
          senderName: 'Sender',
          filename: 'notes: May?.txt',
        ),
      );

      expect(request?.fileName, 'notes_ May_.txt');
    });

    test('a named request that is gone never matches a lookalike', () async {
      requestStore.requests = [
        sampleTransferRequest(id: 'request-b', fileName: 'photo.jpg'),
      ];

      final request = await service.resolvePendingRequest(
        const TransferRequestNotificationPayload(
          requestId: 'request-a',
          senderId: 'sender-1',
          senderName: 'Sender',
          filename: 'photo.jpg',
        ),
      );

      expect(request, isNull);
    });

    test('resolvePendingRequest ignores non-pending matches', () async {
      requestStore.requests = [
        sampleTransferRequest(
          id: 'request-1',
          status: TransferRequestStatus.accepted,
        ),
      ];

      final request = await service.resolvePendingRequest(
        const TransferRequestNotificationPayload(
          requestId: 'request-1',
          senderName: 'Sender',
          filename: 'sample.txt',
        ),
      );

      expect(request, isNull);
      expect(runtime.ensureReadyCalls, 1);
      expect(requestStore.refreshCalls, 1);
    });

    test('handleIncomingRequestAction delegates to runtime', () async {
      final request = sampleTransferRequest();

      final handled =
          await service.handleIncomingRequestAction(request, accept: true);

      expect(handled, isTrue);
      expect(runtime.ensureReadyCalls, 1);
      expect(runtime.handledRequests.single, request);
      expect(runtime.handledAccepts.single, isTrue);
      expect(runtime.handledAllowUiFeedback.single, isTrue);
    });
  });
}

class _FakeIncomingTransferRequestStore
    implements IncomingTransferRequestStore {
  int refreshCalls = 0;
  bool failRefresh = false;
  List<TransferRequest> requests = <TransferRequest>[];
  void Function()? onRefresh;

  @override
  List<TransferRequest> get incomingRequests => requests;

  @override
  Future<void> refreshPendingRequests() async {
    refreshCalls += 1;
    if (failRefresh) {
      throw StateError('refresh failed');
    }
    onRefresh?.call();
  }
}

class _FakeIncomingTransferRuntime implements IncomingTransferRuntime {
  int ensureReadyCalls = 0;
  int friendPromptCalls = 0;
  int remotePromptCalls = 0;
  List<bool> friendPromptResults = <bool>[];
  List<bool> remotePromptResults = <bool>[];
  final handledRequests = <TransferRequest>[];
  final handledAccepts = <bool>[];
  final handledAllowUiFeedback = <bool>[];

  @override
  void ensureReady() {
    ensureReadyCalls += 1;
  }

  @override
  Future<bool> handleIncomingRequestAction(
    TransferRequest request, {
    required bool accept,
    required bool allowUiFeedback,
  }) async {
    handledRequests.add(request);
    handledAccepts.add(accept);
    handledAllowUiFeedback.add(allowUiFeedback);
    return true;
  }

  @override
  bool promptFriendIncomingRequestDialog() {
    friendPromptCalls += 1;
    if (friendPromptResults.isEmpty) return false;
    return friendPromptResults.removeAt(0);
  }

  @override
  bool promptRemoteIncomingRequestDialog() {
    remotePromptCalls += 1;
    if (remotePromptResults.isEmpty) return false;
    return remotePromptResults.removeAt(0);
  }
}

TransferRequest sampleTransferRequest({
  String id = 'request-1',
  TransferRequestStatus status = TransferRequestStatus.pending,
  String? senderId = 'sender-1',
  String? senderName = 'Sender',
  String? fileName = 'sample.txt',
  List<TransferRequestFile> files = const <TransferRequestFile>[],
}) {
  return TransferRequest(
    id: id,
    status: status,
    senderId: senderId,
    senderName: senderName,
    recipientUid: 'recipient-1',
    fileName: fileName,
    fileSize: 12,
    totalSize: 12,
    timestamp: 1,
    senderTransferId: 'transfer-1',
    senderDeviceId: 'sender-device',
    recipientDeviceId: null,
    acceptedDeviceId: null,
    expiresAt: null,
    claimedByDeviceId: null,
    claimedAt: null,
    notificationGroupId: id,
    acceptedSenderTransferIds: const <String>[],
    files: files,
    raw: const <String, dynamic>{},
  );
}
