import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/features/transfers/shared/services/transfer/feedback/transfer_feedback_service.dart';
import 'package:zap/features/transfers/shared/widgets/transfer/transfer_progress_item.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/state/app_runtime.dart';

import '../../../../shared/get_storage_test_support.dart';

void main() {
  tearDown(() async {
    await Zap.reset();
  });

  testWidgets('TransferProgressItem emits start and completion feedback',
      (tester) async {
    final feedback = _RecordingTransferFeedbackService();
    Zap.put<TransferFeedbackService>(feedback);
    await _registerThemeSettings(tester, 'feedback_success');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TransferProgressItem(
            transfer: _transfer(
              id: 'success-feedback',
              progress: 0.4,
              phase: TransferUiPhase.transferring,
            ),
          ),
        ),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TransferProgressItem(
            transfer: _transfer(
              id: 'success-feedback',
              progress: 1,
              phase: TransferUiPhase.completed,
              status: 'Completed',
            ),
          ),
        ),
      ),
    );

    expect(feedback.events, containsAllInOrder(['started', 'completed']));
  });

  testWidgets('TransferProgressItem emits failure feedback', (tester) async {
    final feedback = _RecordingTransferFeedbackService();
    Zap.put<TransferFeedbackService>(feedback);
    await _registerThemeSettings(tester, 'feedback_failed');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TransferProgressItem(
            transfer: _transfer(
              id: 'failed-feedback',
              progress: 0.2,
              phase: TransferUiPhase.transferring,
            ),
          ),
        ),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TransferProgressItem(
            transfer: _transfer(
              id: 'failed-feedback',
              progress: 0.2,
              phase: TransferUiPhase.failed,
              status: 'Failed',
            ),
          ),
        ),
      ),
    );

    expect(feedback.events, containsAllInOrder(['started', 'failed']));
  });
}

Future<void> _registerThemeSettings(
  WidgetTester tester,
  String container,
) async {
  final storage = await tester.runAsync(() => initTestStorage(container));
  Zap.put<ThemeSettingsState>(ThemeSettingsState(storage: storage!));
}

ActiveTransfer _transfer({
  required String id,
  required double progress,
  required TransferUiPhase phase,
  String status = 'Transferring',
}) {
  return ActiveTransfer(
    id: id,
    fileName: 'receipt.pdf',
    status: status,
    progress: progress,
    isDownload: false,
    phase: phase,
    currentSpeedBps: 1024 * 1024,
    transferredBytes: (progress * 1024 * 1024).round(),
    totalBytes: 1024 * 1024,
  );
}

class _RecordingTransferFeedbackService extends TransferFeedbackService {
  _RecordingTransferFeedbackService()
      : super(enableHaptics: false, enableSounds: false);

  final events = <String>[];

  @override
  void onTransferStarted() => events.add('started');

  @override
  void onTransferCompleted() => events.add('completed');

  @override
  void onTransferFailed() => events.add('failed');
}
