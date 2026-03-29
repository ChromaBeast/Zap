import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/features/transfers/shared/services/notification/notification_payload.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/workflow/incoming_transfer_workflow_service.dart';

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

    test('refreshPendingRequests ensures runtime and refreshes store', () async {
      await service.refreshPendingRequests();

      expect(runtime.ensureReadyCalls, 1);
      expect(requestStore.refreshCalls, 1);
    });

    test('promptIncomingRequestDialog checks friend then remote flows', () async {
      runtime.remotePromptResult = true;

      final prompted = await service.promptIncomingRequestDialog(attempts: 1);

      expect(prompted, isTrue);
      expect(runtime.ensureReadyCalls, 1);
      expect(requestStore.refreshCalls, 1);
      expect(runtime.friendPromptCalls, 1);
      expect(runtime.remotePromptCalls, 1);
    });

    test('resolvePendingRequest matches refreshed pending request by id', () async {
      requestStore.requests = [sampleTransferRequest(id: 'request-1')];

      final request = await service.resolvePendingRequest(
        const TransferRequestNotificationPayload(
          requestId: 'request-1',
          senderName: 'Sender',
          filename: 'sample.txt',
        ),
      );

      expect(request?.id, 'request-1');
      expect(runtime.ensureReadyCalls, 1);
      expect(requestStore.refreshCalls, 1);
    });

    test('handleIncomingRequestAction delegates to runtime', () async {
      final request = sampleTransferRequest();

      await service.handleIncomingRequestAction(request, accept: true);

      expect(runtime.ensureReadyCalls, 1);
      expect(runtime.handledRequests.single, request);
      expect(runtime.handledAccepts.single, isTrue);
    });
  });
}

class _FakeIncomingTransferRequestStore implements IncomingTransferRequestStore {
  int refreshCalls = 0;
  List<TransferRequest> requests = <TransferRequest>[];

  @override
  List<TransferRequest> get incomingRequests => requests;

  @override
  Future<void> refreshPendingRequests() async {
    refreshCalls += 1;
  }
}

class _FakeIncomingTransferRuntime implements IncomingTransferRuntime {
  int ensureReadyCalls = 0;
  int friendPromptCalls = 0;
  int remotePromptCalls = 0;
  bool friendPromptResult = false;
  bool remotePromptResult = false;
  final handledRequests = <TransferRequest>[];
  final handledAccepts = <bool>[];

  @override
  void ensureReady() {
    ensureReadyCalls += 1;
  }

  @override
  Future<void> handleIncomingRequestAction(
    TransferRequest request, {
    required bool accept,
  }) async {
    handledRequests.add(request);
    handledAccepts.add(accept);
  }

  @override
  bool promptFriendIncomingRequestDialog() {
    friendPromptCalls += 1;
    return friendPromptResult;
  }

  @override
  bool promptRemoteIncomingRequestDialog() {
    remotePromptCalls += 1;
    return remotePromptResult;
  }
}

TransferRequest sampleTransferRequest({String id = 'request-1'}) {
  return TransferRequest(
    id: id,
    status: TransferRequestStatus.pending,
    senderId: 'sender-1',
    senderName: 'Sender',
    recipientUid: 'recipient-1',
    fileName: 'sample.txt',
    fileSize: 12,
    totalSize: 12,
    timestamp: 1,
    senderTransferId: 'transfer-1',
    acceptedDeviceId: null,
    acceptedSenderTransferIds: const <String>[],
    files: const <TransferRequestFile>[],
    raw: const <String, dynamic>{},
  );
}
