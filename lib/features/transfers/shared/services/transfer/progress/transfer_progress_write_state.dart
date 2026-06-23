part of 'transfer_progress_helpers.dart';

class _TransferProgressWriteState {
  int lastWriteTimeMs = 0;
  int lastUiUpdateTimeMs = 0;
  double lastWrittenProgress = -1.0;
}
