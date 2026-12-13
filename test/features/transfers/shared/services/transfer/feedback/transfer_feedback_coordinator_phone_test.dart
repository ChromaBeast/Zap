import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/feedback/transfer_feedback_coordinator.dart';
import 'package:zap/features/transfers/shared/services/transfer/feedback/transfer_feedback_service.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_source.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_section.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/state/zap.dart';

import 'transfer_feedback_test_support.dart';

void main() {
  late RecordingTransferFeedbackService feedback;
  late _Remote remote;

  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
    feedback = RecordingTransferFeedbackService();
    Zap.put<TransferFeedbackService>(feedback);
    remote = Zap.put<RemoteShareWorkflow>(_Remote()) as _Remote;
    Zap.put<FriendShareWorkflow>(_Friend());
    Zap.put<OfflineNearbyService>(_Offline());
    Zap.put<NearbyNativeTransportService>(_Native());
    Zap.put<LanDirectTransportService>(_Lan());
  });
  tearDown(Zap.reset);

  void complete(String id) {
    final index = remote.rows.indexWhere((row) => row.id == id);
    remote.rows[index] = remote.rows[index].copyWith(
      status: 'Completed',
      phase: TransferUiPhase.completed,
      progress: 1,
    );
  }

  Future<void> pumpPhoneSection(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(child: ActiveTransfersSection()),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets(
      'phone queue: completions fire for collapsed rows and cards that sink',
      (tester) async {
    Zap.put<TransferFeedbackCoordinator>(TransferFeedbackCoordinator(
      sources: activeTransferFeedbackSources(),
      feedback: () => feedback,
    ));
    await tester.pump(); // Bind once registration finishes.
    expect(Zap.find<TransferFeedbackCoordinator>().allSourcesBound, isTrue);

    for (final id in ['a', 'b', 'c', 'd', 'e']) {
      remote.rows.add(feedbackRow(id, TransferUiPhase.transferring));
    }
    await pumpPhoneSection(tester);
    // Five running: Home shows only the summary until See all.
    expect(find.byKey(const ValueKey('item_a')), findsNothing);
    await tester.tap(find.text('See all'));
    await tester.pump(const Duration(seconds: 1));
    // Rows past the third are collapsed: no progress card is mounted.
    expect(find.byKey(const ValueKey('item_c')), findsOneWidget);
    expect(find.byKey(const ValueKey('queue_d')), findsOneWidget);
    expect(find.byKey(const ValueKey('queue_e')), findsOneWidget);
    feedback.events.clear();

    complete('e'); // Collapsed the whole time.
    complete('b'); // Full card that sinks into the collapsed queue.
    await tester.pump(const Duration(seconds: 1));

    expect(feedback.events, ['completed', 'completed']);
    // Running rows keep their order; finished ones sink in insertion order.
    expect(find.byKey(const ValueKey('item_a')), findsOneWidget);
    expect(find.byKey(const ValueKey('item_c')), findsOneWidget);
    expect(find.byKey(const ValueKey('item_d')), findsOneWidget);
    expect(find.byKey(const ValueKey('queue_b')), findsOneWidget);
    expect(find.byKey(const ValueKey('queue_e')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 2)); // Let entrance staggers end.
    expect(feedback.events, ['completed', 'completed']);
  });

  testWidgets('feedback fires with no transfer list on screen', (tester) async {
    Zap.put<TransferFeedbackCoordinator>(TransferFeedbackCoordinator(
      sources: activeTransferFeedbackSources(),
      feedback: () => feedback,
    ));
    await tester.pumpWidget(const MaterialApp(home: Text('Friends tab')));
    for (final id in ['a', 'b', 'c', 'd']) {
      remote.rows.add(feedbackRow(id, TransferUiPhase.transferring));
    }
    complete('d');

    expect(feedback.events.where((e) => e == 'started'), hasLength(4));
    expect(feedback.events.last, 'completed');
  });

  test('orderActiveTransfers keeps running rows in insertion order', () {
    final ordered = orderActiveTransfers([
      feedbackRow('done', TransferUiPhase.completed),
      feedbackRow('send', TransferUiPhase.transferring),
      feedbackRow('prep', TransferUiPhase.preparing),
      ActiveTransfer(
        id: 'retry',
        fileName: 'retry.txt',
        status: 'Failed',
        phase: TransferUiPhase.failed,
        progress: 0,
        isDownload: false,
        actionLabel: 'Retry',
        action: () {},
      ),
      feedbackRow('verify', TransferUiPhase.verifying),
    ]);

    expect(
        ordered.map((t) => t.id), ['retry', 'send', 'prep', 'verify', 'done']);
  });
}

mixin _Lifecycle on Fake implements Listenable {
  void onInit() {}
  void onClose() {}
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
}

class _Remote extends Fake with _Lifecycle implements RemoteShareWorkflow {
  final rows = <ActiveTransfer>[].signal;
  @override
  List<ActiveTransfer> get activeRemoteTransfers => rows;
  @override
  Listenable get activeRemoteTransfersListenable => rows;
}

class _Friend extends Fake with _Lifecycle implements FriendShareWorkflow {
  final rows = <ActiveTransfer>[].signal;
  @override
  List<ActiveTransfer> get transfers => rows;
  @override
  Listenable get transfersListenable => rows;
}

class _Offline extends Fake with _Lifecycle implements OfflineNearbyService {
  @override
  final activeTransfers = <ActiveTransfer>[].signal;
}

class _Native extends Fake
    with _Lifecycle
    implements NearbyNativeTransportService {
  @override
  final activeTransfers = <ActiveTransfer>[].signal;
}

class _Lan extends Fake with _Lifecycle implements LanDirectTransportService {
  @override
  final activeTransfers = <ActiveTransfer>[].signal;
}
