part of 'friend_share_receive_test.dart';

FriendShareWorkflow _buildController({
  required WebRTCManager webRTCManager,
  required TransferRequestService requestService,
  required TransferProgressService progressService,
  required DeviceService deviceService,
  required AuthService authService,
  required FriendsService friendsService,
  required TransferTelemetryService telemetryService,
  required DirectTransferService directTransferService,
}) {
  return FriendShareWorkflow(
    webRTCManager: webRTCManager,
    requestService: requestService,
    progressService: progressService,
    deviceService: deviceService,
    authService: authService,
    friendsService: friendsService,
    telemetry: telemetryService,
    directTransferService: directTransferService,
  );
}

Future<void> _pumpShell(WidgetTester tester) async {
  await tester.pumpWidget(
    const AppTestMaterialApp(
      home: Scaffold(
        body: SizedBox.shrink(),
      ),
    ),
  );
  await tester.pump();
}

TransferRequest _singleRequest({
  String id = 'request-single',
  String fileName = 'single.txt',
}) {
  return TransferRequest(
    id: id,
    status: TransferRequestStatus.pending,
    senderId: 'sender-1',
    senderName: 'Sender',
    recipientUid: 'recipient-1',
    fileName: fileName,
    fileSize: 12,
    totalSize: 12,
    timestamp: 1,
    senderTransferId: 'remote-single',
    senderDeviceId: 'sender-device',
    recipientDeviceId: null,
    acceptedDeviceId: null,
    expiresAt: null,
    claimedByDeviceId: null,
    claimedAt: null,
    notificationGroupId: id,
    acceptedSenderTransferIds: const <String>[],
    files: const <TransferRequestFile>[],
    raw: const <String, dynamic>{},
  );
}

TransferRequest _batchRequest() {
  return TransferRequest(
    id: 'request-batch',
    status: TransferRequestStatus.pending,
    senderId: 'sender-1',
    senderName: 'Sender',
    recipientUid: 'recipient-1',
    fileName: 'batch.txt',
    fileSize: 30,
    totalSize: 30,
    timestamp: 1,
    senderTransferId: null,
    senderDeviceId: 'sender-device',
    recipientDeviceId: null,
    acceptedDeviceId: null,
    expiresAt: null,
    claimedByDeviceId: null,
    claimedAt: null,
    notificationGroupId: 'request-batch',
    acceptedSenderTransferIds: const <String>[],
    files: const [
      TransferRequestFile(
        fileName: 'first.txt',
        fileSize: 10,
        senderTransferId: 'remote-a',
      ),
      TransferRequestFile(
        fileName: 'second.txt',
        fileSize: 20,
        senderTransferId: 'remote-b',
      ),
    ],
    raw: const <String, dynamic>{},
  );
}

List<WebRTCDebugEvent> _eventsFor(WebRTCManager manager, String stage) {
  return manager.debugEvents
      .where((event) => event.stage == stage)
      .toList(growable: false);
}

class _FakeDeviceService extends Fake implements DeviceService {
  _FakeDeviceService(this._deviceId);
  final String _deviceId;
  @override
  String? get currentDeviceId => _deviceId;
}

class _FakeAuthService extends Fake implements AuthService {
  _FakeAuthService({required String uid}) : _currentUser = _FakeUser(uid);
  final User _currentUser;
  @override
  User? get currentUser => _currentUser;
}

class _FakeSignedOutAuthService extends Fake implements AuthService {
  @override
  User? get currentUser => null;
}

class _FakeFriendsService extends Fake implements FriendsService {}

class _FakeDirectTransferService extends Fake
    implements DirectTransferService {}

class _FakeTransferRecoveryService extends AppResource
    implements TransferRecoveryService {
  @override
  Future<void> flush() async {}
  final AppSignalList<TransferRecoveryJob> _jobs =
      <TransferRecoveryJob>[].signal;
  @override
  AppSignalList<TransferRecoveryJob> get jobs => _jobs;
  @override
  List<TransferRecoveryJob> jobsForKind(TransferRecoveryKind kind) {
    return _jobs.where((job) => job.kind == kind).toList(growable: false);
  }

  @override
  TransferRecoveryJob? jobForTransferId(String transferId) {
    for (final job in _jobs) {
      for (final file in job.files) {
        if (file.transferId == transferId) {
          return job;
        }
      }
    }
    return null;
  }

  @override
  void upsertJob(TransferRecoveryJob job) {
    final index = _jobs.indexWhere((item) => item.jobId == job.jobId);
    if (index == -1) {
      _jobs.add(job);
    } else {
      _jobs[index] = job;
    }
  }

  @override
  void removeJob(String jobId) {
    _jobs.removeWhere((job) => job.jobId == jobId);
  }

  @override
  void removeTransferIds(Iterable<String> transferIds) {
    final ids = transferIds.toSet();
    if (ids.isEmpty) return;
    _jobs.assignAll(
      _jobs
          .map((job) => job.removeTransferIds(ids))
          .where((job) => !job.isEmpty)
          .toList(growable: false),
    );
  }

  @override
  void updateJob(
    String jobId, {
    String? status,
    String? detail,
    List<TransferRecoveryFile>? files,
    Map<String, dynamic>? metadata,
  }) {
    final index = _jobs.indexWhere((job) => job.jobId == jobId);
    if (index == -1) return;
    _jobs[index] = _jobs[index].copyWith(
      status: status,
      detail: detail,
      files: files,
      metadata: metadata,
      updatedAt: DateTime.now(),
    );
  }
}

class _FakeUser extends Fake implements User {
  _FakeUser(this._uid);
  final String _uid;
  @override
  String get uid => _uid;
}

TransferProgressNode _progressNode({
  required double progress,
  required String status,
}) {
  return TransferProgressNode(
    fileName: 'sample.txt',
    fileSize: 12,
    recipientUid: 'recipient-1',
    progress: progress,
    status: status,
  );
}
