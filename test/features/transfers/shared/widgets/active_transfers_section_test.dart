import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_loading_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_section.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  late _Remote remote;
  late _Friend friend;
  late _Offline offline;
  late _Native native;
  late _Lan lan;
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
    remote = Zap.put<RemoteShareWorkflow>(_Remote()) as _Remote;
    friend = Zap.put<FriendShareWorkflow>(_Friend()) as _Friend;
    offline = Zap.put<OfflineNearbyService>(_Offline()) as _Offline;
    native = Zap.put<NearbyNativeTransportService>(_Native()) as _Native;
    lan = Zap.put<LanDirectTransportService>(_Lan()) as _Lan;
  });
  tearDown(Zap.reset);

  Future<void> pump(WidgetTester tester, {bool loading = false}) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: SingleChildScrollView(
      child: ActiveTransfersSection(isLoading: loading),
    ))));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets(
      'loading and missing dependencies show warmup, empty queues disappear',
      (tester) async {
    await pump(tester, loading: true);
    expect(find.byType(ActiveTransfersLoadingSection), findsOneWidget);
    await pump(tester);
    expect(find.text('Transfers'), findsNothing);
    await Zap.delete<LanDirectTransportService>();
    await tester.pumpWidget(const SizedBox());
    await pump(tester);
    expect(find.byType(ActiveTransfersLoadingSection), findsOneWidget);
  });

  testWidgets(
      'mobile queue puts actionable failures first and expands transfers',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var retries = 0;
    remote.activeRemoteTransfers
        .add(_transfer('remote', TransferUiPhase.transferring));
    friend.transfers.add(_transfer('failed', TransferUiPhase.failed,
        actionLabel: 'Retry', action: () => retries++));
    lan.activeTransfers.add(_transfer('verify', TransferUiPhase.verifying));
    native.activeTransfers.add(_transfer('prepare', TransferUiPhase.preparing));
    offline.activeTransfers.assignAll([
      _transfer('waiting', TransferUiPhase.waiting, queue: 2, progress: 0),
      _transfer('cancel', TransferUiPhase.cancelled),
      _transfer('completed', TransferUiPhase.completed),
      _transfer('plain-failed', TransferUiPhase.failed),
    ]);
    await pump(tester);
    // Four running: the summary card stands in for them, and only the row
    // waiting on the user (Retry) stays listed.
    expect(find.byKey(const ValueKey('item_failed')), findsOneWidget);
    expect(find.byKey(const ValueKey('item_remote')), findsNothing);
    expect(find.byKey(const ValueKey('queue_prepare')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('active_transfers_see_all')));
    await tester.pump(const Duration(seconds: 1));
    expect(
        find.byKey(const ValueKey('active_transfers_see_all')), findsNothing);
    // The first three show as full cards, the rest collapse into the queue.
    expect(find.byKey(const ValueKey('item_failed')), findsOneWidget);
    expect(find.byKey(const ValueKey('item_remote')), findsOneWidget);
    expect(find.byKey(const ValueKey('item_verify')), findsOneWidget);
    expect(find.byKey(const ValueKey('queue_prepare')), findsOneWidget);
    expect(find.textContaining('Queue #2'), findsOneWidget);
    await tester.tap(find.text('Retry').first);
    expect(retries, 1);
    await tester.tap(find.text('prepare.txt'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('queue_prepare')), findsOneWidget);
    expect(find.text('prepare.txt'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  Future<void> pumpPhone(WidgetTester tester, int running) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    remote.activeRemoteTransfers.addAll([
      for (var i = 1; i <= running; i++)
        _transfer('run$i', TransferUiPhase.transferring),
    ]);
    await pump(tester);
  }

  testWidgets('phone Home keeps a card per transfer for two running',
      (tester) async {
    await pumpPhone(tester, 2);
    expect(find.byKey(const ValueKey('item_run1')), findsOneWidget);
    expect(find.byKey(const ValueKey('item_run2')), findsOneWidget);
    expect(
        find.byKey(const ValueKey('active_transfers_see_all')), findsNothing);
  });

  testWidgets('phone Home shows only the summary from three running',
      (tester) async {
    await pumpPhone(tester, 3);
    expect(find.text('3 transfers in progress'), findsOneWidget);
    expect(find.byKey(const ValueKey('item_run1')), findsNothing);
    await tester.tap(find.text('See all'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('item_run1')), findsOneWidget);
    expect(find.byKey(const ValueKey('item_run3')), findsOneWidget);
    expect(find.text('See all'), findsNothing);
    expect(tester.takeException(), isNull);
    // Let the newly shown cards' entrance animations finish.
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('desktop split changes selected transfer details',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    remote.activeRemoteTransfers.addAll([
      _transfer('first', TransferUiPhase.transferring),
      _transfer('second', TransferUiPhase.waiting, queue: 1, progress: 0),
    ]);
    await pump(tester);
    expect(find.byKey(const ValueKey('selected_first')), findsOneWidget);
    await tester.tap(find.text('second.txt'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('selected_second')), findsOneWidget);
    expect(find.byKey(const ValueKey('selected_first')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

ActiveTransfer _transfer(String id, TransferUiPhase phase,
        {String? actionLabel,
        VoidCallback? action,
        int? queue,
        double progress = .4}) =>
    ActiveTransfer(
        id: id,
        fileName: '$id.txt',
        status: phase.label,
        phase: phase,
        progress: progress,
        isDownload: false,
        actionLabel: actionLabel,
        action: action,
        queuePosition: queue);

mixin _Lifecycle on Fake implements Listenable {
  void onInit() {}
  void onClose() {}
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
}

class _Remote extends Fake with _Lifecycle implements RemoteShareWorkflow {
  @override
  final activeRemoteTransfers = <ActiveTransfer>[];
}

class _Friend extends Fake with _Lifecycle implements FriendShareWorkflow {
  @override
  final transfers = <ActiveTransfer>[];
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
