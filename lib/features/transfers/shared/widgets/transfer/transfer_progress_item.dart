import 'dart:async';

import 'package:flutter/services.dart';

import 'package:zap/shared/utils/locale_format.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_action_kind.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_helpers.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_pressable.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';

import 'package:zap/features/transfers/shared/widgets/transfer/dismissed_transfers.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';

part 'transfer_progress_item_content.dart';
part 'transfer_progress_item_content_labels.dart';
part 'transfer_progress_item_done_icon.dart';
part 'transfer_progress_item_footer.dart';
part 'transfer_progress_item_metrics.dart';
part 'transfer_progress_item_recovery.dart';

class TransferProgressItem extends StatefulWidget {
  final ActiveTransfer transfer;

  /// Shows bytes, speed and file count without a tap, for a pane that is
  /// already the transfer's detail view (desktop split).
  final bool alwaysShowDetails;

  const TransferProgressItem({
    super.key,
    required this.transfer,
    this.alwaysShowDetails = false,
  });

  @override
  State<TransferProgressItem> createState() => _TransferProgressItemState();
}

class _TransferProgressItemState extends State<TransferProgressItem> {
  final TransferProgressWindowSampler _metricsSampler =
      TransferProgressWindowSampler();
  TransferProgressSnapshot? _sampledMetrics;
  DateTime? _firstMetricAt;
  int? _lastTransferredBytes;
  Timer? _stallTimer;
  bool _detailsOpen = false;

  @override
  void dispose() {
    _stallTimer?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _recordMetrics(widget.transfer);
  }

  // Haptics and sounds come from TransferFeedbackCoordinator, which watches
  // the transports directly; this card only renders.
  @override
  void didUpdateWidget(covariant TransferProgressItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    final transfer = widget.transfer;
    if (transfer.id != oldWidget.transfer.id) {
      _metricsSampler.reset();
      _sampledMetrics = null;
      _firstMetricAt = null;
      _lastTransferredBytes = null;
      _detailsOpen = false;
    }
    _recordMetrics(transfer);
  }

  /// Progress events stop when a transfer stalls, so nothing would rebuild
  /// the row to say so. One timer re-samples after the stall threshold.
  void _armStallTimer(ActiveTransfer transfer) {
    _stallTimer?.cancel();
    _stallTimer = null;
    final total = transfer.totalBytes;
    final bytes = transfer.transferredBytes;
    if (transfer.phase != TransferUiPhase.transferring ||
        total == null ||
        bytes == null ||
        bytes >= total) {
      return;
    }
    final wait =
        _metricsSampler.stallThreshold + const Duration(milliseconds: 250);
    final armedAtMs = DateTime.now().millisecondsSinceEpoch;
    _stallTimer = Timer(
      wait,
      () {
        if (!mounted) return;
        setState(() {
          _sampledMetrics = _metricsSampler.record(
            transferredBytes: bytes,
            totalBytes: total,
            // The timer elapsed exactly [wait] after the last byte movement.
            nowMs: armedAtMs + wait.inMilliseconds,
          );
        });
      },
    );
  }

  void _recordMetrics(ActiveTransfer transfer) {
    final bytes = transfer.transferredBytes;
    final total = transfer.totalBytes;
    if (bytes == null || total == null || total <= 0) return;
    if (_lastTransferredBytes != null && bytes < _lastTransferredBytes!) {
      _metricsSampler.reset();
      _firstMetricAt = null;
    }
    _firstMetricAt ??= DateTime.now();
    final advanced = bytes != _lastTransferredBytes;
    _lastTransferredBytes = bytes;
    _sampledMetrics = _metricsSampler.record(
      transferredBytes: bytes,
      totalBytes: total,
    );
    if (advanced || _stallTimer == null) _armStallTimer(transfer);
  }

  ActiveTransfer _transferForDisplay(ActiveTransfer transfer) {
    final sample = _sampledMetrics;
    final first = _firstMetricAt;
    if (sample == null ||
        first == null ||
        DateTime.now().difference(first) < const Duration(seconds: 2) ||
        sample.averageSpeedBps <= 0) {
      return transfer;
    }
    return transfer.copyWith(
      phase: transfer.phase,
      averageSpeedBps: transfer.averageSpeedBps ?? sample.averageSpeedBps,
      etaRemaining: Duration(seconds: sample.estimatedSecondsRemaining),
    );
  }

  @override
  Widget build(BuildContext context) => _TransferProgressContent(
        transfer: _transferForDisplay(widget.transfer),
        etaState: _sampledMetrics?.etaState,
        showDetails: widget.alwaysShowDetails || _detailsOpen,
        onToggleDetails: widget.alwaysShowDetails
            ? null
            : () => setState(() => _detailsOpen = !_detailsOpen),
      );
}

/// Tinted rounded-square file icon tile for transfer progress rows.
class _TransferProgressItemIcon extends StatelessWidget {
  const _TransferProgressItemIcon({
    required this.fileName,
    required this.accentColor,
    this.size = 46.0,
  });

  final String fileName;
  final Color accentColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accentColor.withValues(
            alpha: AppTokens.isDark(context) ? 0.16 : 0.12),
        borderRadius: BorderRadius.circular(AppTokens.r12),
      ),
      alignment: Alignment.center,
      child: AppFileGlyph(
        fileName: fileName,
        size: size * 0.56,
        glow: false,
      ),
    );
  }
}
