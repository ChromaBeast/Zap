part of 'remote_share_request_lifecycle_test.dart';

/// Incoming remote files: own devices are accepted without asking, unknown
/// senders are refused, and the receiver is only asked when the default
/// folder cannot hold the file. Each case drives a real [WebRTCManager]
/// offer and checks what reaches the sender.
void _registerAcceptCases() {
  group('incoming remote file', () {
    late TransferHarness harness;
    late _AcceptStorageHealth storage;
    late RemoteShareWorkflow receiver;

    Future<void> start(WidgetTester tester, {required String senderUid}) async {
      await tester.pumpWidget(MaterialApp(
          navigatorKey: appRootNavigatorKey,
          home: const Scaffold(body: SizedBox.shrink())));
      await tester.runAsync(() async {
        harness = TransferHarness();
        await harness.init(targetUserId: senderUid);
      });
      storage = _AcceptStorageHealth();
      Zap.put<StorageHealthService>(storage);
      final auth = _FakeAuthService(uid: 'me');
      receiver = RemoteShareWorkflow(
        webRTCManager: harness.manager,
        requestService: TransferRequestService(
            authService: auth,
            db: _RecordingDatabase(),
            firestore: _FakeFirebaseFirestore(),
            functions: RequestFunctions(),
            authGuard: ({bool requireVerifiedEmail = false}) async {}),
        progressService: TransferProgressService(
          db: _RecordingDatabase(),
          sessionService: _StubSessionService(),
          authService: auth,
        ),
        deviceService: _AcceptDeviceService(),
        authService: auth,
        friendsService: _StubFriendsService(),
        telemetry: TransferTelemetryService(),
        directTransferService: _StubDirectTransferService(),
        orchestration: _StubOrchestration(),
      )..onInit();
    }

    Future<void> stop(WidgetTester tester) async {
      receiver.onClose();
      await tester.runAsync(harness.dispose);
    }

    Future<void> offer(WidgetTester tester) async {
      await tester.runAsync(() async {
        harness.metadata();
        for (var i = 0; i < 50; i++) {
          await flushPeerCallbacks();
          if (storage.checks > 0) break;
        }
        await flushPeerCallbacks();
      });
      await tester.pumpAndSettle();
      // The workflow, not only the connection layer, saw the offer.
      expect(storage.checks, greaterThan(0));
    }

    List<String?> sentTypes() =>
        harness.controlMessages.map((m) => m['type'] as String?).toList();

    testWidgets('from another of my devices is accepted without asking',
        (tester) async {
      await start(tester, senderUid: 'me');
      await offer(tester);

      expect(find.byType(TransferAcceptDialog), findsNothing);
      await tester.runAsync(() => harness.waitForMessage('accept'));
      expect(sentTypes(), isNot(contains('reject')));
      final row = receiver.activeRemoteTransfers.single;
      expect(row.id, 'file');
      expect(row.isDownload, isTrue);
      await stop(tester);
    });

    testWidgets('from a non-friend account is refused without asking',
        (tester) async {
      await start(tester, senderUid: 'stranger');
      // An encrypted offer from another account reaches the workflow, which
      // must refuse it by admission policy rather than prompt.
      final sender = PeerHarness(uid: 'stranger');
      Object? sendError;
      await tester.runAsync(() async {
        final peer = await sender.connect(targetUserId: 'me');
        peer.channel.open();
        peer.channel.respond = harness.channel.onMessage;
        harness.channel.respond = peer.channel.onMessage;
        await sender.manager
            .sendData(
              name: 'file.txt',
              size: 3,
              transferId: 'file',
              transferSessionId: 'session',
              createStream: (_) => Stream.value(const [1, 2, 3]),
            )
            .timeout(const Duration(seconds: 15))
            .then<void>((_) {}, onError: (Object error) => sendError = error);
      });
      await tester.pumpAndSettle();

      expect(storage.checks, greaterThan(0));
      expect(find.byType(TransferAcceptDialog), findsNothing);
      expect(sentTypes(), contains('reject'));
      expect(sentTypes(), isNot(contains('accept')));
      expect('$sendError', contains('Rejected'));
      expect(receiver.activeRemoteTransfers, isEmpty);
      receiver.onClose();
      await tester.runAsync(() async {
        sender.manager.dispose();
        sender.db.dispose();
        await harness.dispose();
      });
    });

    testWidgets('asks when the default folder is full, and Decline refuses',
        (tester) async {
      await start(tester, senderUid: 'me');
      storage.results.add(_full);
      await offer(tester);
      await tester.pumpAndSettle();

      expect(find.byType(TransferAcceptDialog), findsOneWidget);
      expect(sentTypes(), isNot(contains('accept')));

      await tester.tap(find.text(AppCopy.text('uicb4844e6')));
      await tester.pumpAndSettle();
      await tester.runAsync(() => harness.waitForMessage('reject'));
      expect(sentTypes(), isNot(contains('accept')));
      expect(receiver.activeRemoteTransfers, isEmpty);
      await stop(tester);
    });

    testWidgets('asks when the default folder is full, and Accept starts it',
        (tester) async {
      await start(tester, senderUid: 'me');
      storage.results.add(_full);
      await offer(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('transfer_accept_primary')));
      await tester.pump();
      await tester.runAsync(() => harness.waitForMessage('accept'));
      await tester.pump(const Duration(seconds: 5));
      expect(sentTypes(), isNot(contains('reject')));
      expect(receiver.activeRemoteTransfers.single.id, 'file');
      await stop(tester);
    });

    testWidgets('asks again when the chosen folder is also full',
        (tester) async {
      await start(tester, senderUid: 'me');
      storage.results.addAll([_full, _full, _full]);
      await offer(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('transfer_accept_primary')));
      await tester.pumpAndSettle();
      await tester.runAsync(flushPeerCallbacks);
      await tester.pumpAndSettle();
      // The re-prompt is started without being awaited; on a slow runner it
      // can land after one flush, so wait for it (bounded) before asserting.
      for (var i = 0; i < 100 && storage.checks < 3; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pumpAndSettle();
      }

      // Rechecked the chosen folder, then the default for the new prompt.
      expect(storage.checks, 3);
      expect(find.byType(TransferAcceptDialog), findsOneWidget);
      expect(sentTypes(), isNot(contains('accept')));
      expect(receiver.activeRemoteTransfers, isEmpty);

      await tester.tap(find.text(AppCopy.text('uicb4844e6')));
      await tester.pumpAndSettle();
      await tester.runAsync(() => harness.waitForMessage('reject'));
      await tester.pump(const Duration(seconds: 5));
      await stop(tester);
    });
  });
}

const _full = StorageHealthResult(
  writable: true,
  enoughSpace: false,
  availableBytes: 1,
);

/// Hands out queued results, then reports plenty of room.
class _AcceptStorageHealth extends Fake implements StorageHealthService {
  final results = <StorageHealthResult>[];
  var checks = 0;

  @override
  void onInit() {}

  @override
  void onClose() {}

  @override
  Future<StorageHealthResult> checkIncomingCapacity({
    required String directoryPath,
    required int bytesNeeded,
  }) async {
    checks++;
    if (results.isNotEmpty) return results.removeAt(0);
    return const StorageHealthResult(
      writable: true,
      enoughSpace: true,
      availableBytes: 1 << 30,
    );
  }
}

class _AcceptDeviceService extends Fake implements DeviceService {
  final _devices = <DeviceModel>[].signal;

  @override
  String? get currentDeviceId => 'this-device';

  @override
  AppSignalList<DeviceModel> get myDevices => _devices;
}
