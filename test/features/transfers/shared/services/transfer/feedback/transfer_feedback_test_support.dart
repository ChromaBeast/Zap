import 'package:zap/features/transfers/shared/services/transfer/feedback/transfer_feedback_service.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';

class RecordingTransferFeedbackService extends TransferFeedbackService {
  RecordingTransferFeedbackService()
      : super(enableHaptics: false, enableSounds: false);

  final events = <String>[];

  @override
  void onTransferStarted() => events.add('started');

  @override
  void onConnectionEstablished() => events.add('connected');

  @override
  void onTransferProgress() => events.add('progress');

  @override
  void onTransferCompleted() => events.add('completed');

  @override
  void onFileReceived() => events.add('received');

  @override
  void onBatchCompleted(int fileCount) => events.add('batch:$fileCount');

  @override
  void onTransferFailed() => events.add('failed');

  @override
  void onTransferCancelled() => events.add('cancelled');
}

ActiveTransfer feedbackRow(
  String id,
  TransferUiPhase phase, {
  bool isDownload = false,
  int? batchCount,
  double progress = 0.2,
}) {
  return ActiveTransfer(
    id: id,
    fileName: '$id.txt',
    status: phase.label,
    phase: phase,
    progress: progress,
    isDownload: isDownload,
    batchCount: batchCount,
  );
}
