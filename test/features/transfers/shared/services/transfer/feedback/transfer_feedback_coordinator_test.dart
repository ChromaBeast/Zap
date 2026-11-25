import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/feedback/transfer_feedback_coordinator.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/state/zap.dart';

import 'transfer_feedback_test_support.dart';

void main() {
  late RecordingTransferFeedbackService feedback;
  late AppSignalList<ActiveTransfer> rows;
  late TransferFeedbackCoordinator coordinator;

  setUp(() {
    feedback = RecordingTransferFeedbackService();
    rows = <ActiveTransfer>[].signal;
    coordinator = TransferFeedbackCoordinator(
      sources: [
        () => TransferFeedbackSource(listenable: rows, read: () => rows),
      ],
      feedback: () => feedback,
    )..bindSources();
  });

  tearDown(() => coordinator.onClose());

  void setPhase(String id, TransferUiPhase phase, {double? progress}) {
    final index = rows.indexWhere((row) => row.id == id);
    rows[index] = rows[index].copyWith(
      phase: phase,
      status: phase.label,
      progress: progress,
    );
  }

  test('reports start and completion once per transfer', () {
    rows.add(feedbackRow('a', TransferUiPhase.preparing));
    setPhase('a', TransferUiPhase.transferring, progress: 0.6);
    setPhase('a', TransferUiPhase.verifying, progress: 1);
    setPhase('a', TransferUiPhase.completed, progress: 1);
    setPhase('a', TransferUiPhase.completed, progress: 1);

    expect(feedback.events, [
      'started',
      'connected',
      'progress',
      'completed',
    ]);
  });

  test('connection feedback fires on entering transferring, not verifying', () {
    rows.add(feedbackRow('a', TransferUiPhase.waiting));
    expect(feedback.events, ['started']);

    setPhase('a', TransferUiPhase.transferring);
    expect(feedback.events, ['started', 'connected']);

    setPhase('a', TransferUiPhase.verifying);
    setPhase('a', TransferUiPhase.transferring);
    expect(feedback.events.where((e) => e == 'connected'), hasLength(1));
  });

  test('reports failure, cancellation, received files and batches', () {
    rows.addAll([
      feedbackRow('fail', TransferUiPhase.transferring),
      feedbackRow('cancel', TransferUiPhase.transferring),
      feedbackRow('download', TransferUiPhase.transferring, isDownload: true),
      feedbackRow('batch', TransferUiPhase.transferring, batchCount: 3),
    ]);
    feedback.events.clear();

    setPhase('fail', TransferUiPhase.failed);
    setPhase('cancel', TransferUiPhase.cancelled);
    setPhase('download', TransferUiPhase.completed);
    setPhase('batch', TransferUiPhase.completed);

    expect(feedback.events, ['failed', 'cancelled', 'received', 'batch:3']);
  });

  test('a row first seen finished stays silent', () {
    rows.add(feedbackRow('restored', TransferUiPhase.completed));
    expect(feedback.events, isEmpty);
  });

  test('a row removed and re-added does not replay feedback', () {
    rows.add(feedbackRow('a', TransferUiPhase.transferring));
    setPhase('a', TransferUiPhase.completed);
    final done = rows.single;
    rows
      ..removeWhere((row) => row.id == 'a')
      ..add(done);

    expect(feedback.events, ['started', 'connected', 'completed']);
  });

  test('a retry under the same id reports its own outcome', () {
    rows.add(feedbackRow('a', TransferUiPhase.transferring));
    setPhase('a', TransferUiPhase.failed);
    setPhase('a', TransferUiPhase.transferring);
    setPhase('a', TransferUiPhase.completed);

    expect(feedback.events, [
      'started',
      'connected',
      'failed',
      'connected',
      'completed',
    ]);
  });

  test('binds a source that registers late and stops after close', () {
    final lateRows = <ActiveTransfer>[].signal;
    var registered = false;
    final lateCoordinator = TransferFeedbackCoordinator(
      sources: [
        () => registered
            ? TransferFeedbackSource(listenable: lateRows, read: () => lateRows)
            : null,
      ],
      feedback: () => feedback,
    )..bindSources();
    expect(lateCoordinator.allSourcesBound, isFalse);

    registered = true;
    lateCoordinator.bindSources();
    expect(lateCoordinator.allSourcesBound, isTrue);
    lateRows.add(feedbackRow('late', TransferUiPhase.transferring));
    expect(feedback.events, ['started', 'connected']);

    lateCoordinator.onClose();
    lateRows[0] = lateRows[0].copyWith(phase: TransferUiPhase.completed);
    expect(feedback.events, ['started', 'connected']);
  });

  test('onInit binds sources once the registration pass finishes', () async {
    final initRows = <ActiveTransfer>[].signal;
    final initCoordinator = TransferFeedbackCoordinator(
      sources: [
        () => TransferFeedbackSource(
              listenable: initRows,
              read: () => initRows,
            ),
      ],
      feedback: () => feedback,
    )..onInit();
    addTearDown(initCoordinator.onClose);
    expect(initCoordinator.allSourcesBound, isFalse);

    await Future<void>.delayed(Duration.zero);
    expect(initCoordinator.allSourcesBound, isTrue);
  });
}
