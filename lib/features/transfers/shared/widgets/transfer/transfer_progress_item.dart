import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/transfers/shared/services/transfer/feedback/transfer_feedback_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_helpers.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_file_glyph.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_progress_ring.dart';
import 'package:zap/core/widgets/zap_progress_bar.dart';

part 'transfer_progress_item_content.dart';
part 'transfer_progress_item_content_metrics.dart';
part 'transfer_progress_item_content_labels.dart';
part 'transfer_progress_item_footer.dart';
part 'transfer_progress_item_recovery.dart';

class TransferProgressItem extends StatefulWidget {
  final ActiveTransfer transfer;
  const TransferProgressItem({super.key, required this.transfer});

  @override
  State<TransferProgressItem> createState() => _TransferProgressItemState();
}

class _TransferProgressItemState extends State<TransferProgressItem> {
  static final Set<String> _startedFeedbackIds = <String>{};
  static final Set<String> _terminalFeedbackIds = <String>{};

  late TransferUiPhase _lastPhase;
  late double _lastProgress;

  @override
  void initState() {
    super.initState();
    _lastPhase = widget.transfer.phase;
    _lastProgress = widget.transfer.progress;
    _notifyStartedIfNeeded(widget.transfer);
  }

  @override
  void didUpdateWidget(covariant TransferProgressItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    final transfer = widget.transfer;
    if (transfer.id != oldWidget.transfer.id) {
      _lastPhase = transfer.phase;
      _lastProgress = transfer.progress;
      _notifyStartedIfNeeded(transfer);
      return;
    }

    _notifyStartedIfNeeded(transfer);
    if (!_isTerminal(oldWidget.transfer) && _isTerminal(transfer)) {
      _notifyTerminal(transfer);
    }
    if (_lastPhase != TransferUiPhase.verifying &&
        transfer.phase == TransferUiPhase.verifying) {
      _feedback?.onConnectionEstablished();
    }
    if (_lastProgress < 0.5 && transfer.progress >= 0.5) {
      _feedback?.onTransferProgress();
    }
    _lastPhase = transfer.phase;
    _lastProgress = transfer.progress;
  }

  TransferFeedbackService? get _feedback =>
      Zap.maybeFind<TransferFeedbackService>();

  void _notifyStartedIfNeeded(ActiveTransfer transfer) {
    if (_isTerminal(transfer) || _startedFeedbackIds.contains(transfer.id)) {
      return;
    }
    _startedFeedbackIds.add(transfer.id);
    _feedback?.onTransferStarted();
  }

  void _notifyTerminal(ActiveTransfer transfer) {
    if (_terminalFeedbackIds.contains(transfer.id)) return;
    _terminalFeedbackIds.add(transfer.id);
    switch (transfer.phase) {
      case TransferUiPhase.completed:
        if ((transfer.batchCount ?? 1) > 1) {
          _feedback?.onBatchCompleted(transfer.batchCount ?? 1);
        } else if (transfer.isDownload) {
          _feedback?.onFileReceived();
        } else {
          _feedback?.onTransferCompleted();
        }
        break;
      case TransferUiPhase.failed:
        _feedback?.onTransferFailed();
        break;
      case TransferUiPhase.cancelled:
        _feedback?.onTransferCancelled();
        break;
      case TransferUiPhase.preparing:
      case TransferUiPhase.waiting:
      case TransferUiPhase.transferring:
      case TransferUiPhase.verifying:
        break;
    }
  }

  bool _isTerminal(ActiveTransfer transfer) =>
      transfer.phase.isTerminal ||
      TransferStringUtils.isTerminalStatus(transfer.status);

  @override
  Widget build(BuildContext context) => _buildTransferProgressContent(
        context: context,
        transfer: widget.transfer,
      );
}
