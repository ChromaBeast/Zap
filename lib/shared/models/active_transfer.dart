import 'package:flutter/material.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';

class ActiveTransfer {
  final String id;
  final String fileName;
  final String status;
  final double progress;
  final bool isDownload;
  final TransferUiPhase phase;
  final String? detail;

  /// User-facing transport label (e.g. 'LAN Direct', 'Nearby', 'Internet').
  /// When null the progress row falls back to its detail-text heuristic.
  final String? routeLabel;
  final String? targetLabel;
  final int? batchIndex;
  final int? batchCount;
  final Duration? etaRemaining;
  final int? currentSpeedBps;
  final int? averageSpeedBps;
  final int? transferredBytes;
  final int? totalBytes;
  final int? rttMs;
  final int? queuePosition;
  final String? actionLabel;
  final VoidCallback? action;
  final String? secondaryActionLabel;
  final VoidCallback? secondaryAction;

  ActiveTransfer({
    required this.id,
    required this.fileName,
    required this.status,
    required this.progress,
    required this.isDownload,
    TransferUiPhase? phase,
    this.detail,
    this.routeLabel,
    this.targetLabel,
    this.batchIndex,
    this.batchCount,
    this.etaRemaining,
    this.currentSpeedBps,
    this.averageSpeedBps,
    this.transferredBytes,
    this.totalBytes,
    this.rttMs,
    this.queuePosition,
    this.actionLabel,
    this.action,
    this.secondaryActionLabel,
    this.secondaryAction,
  }) : phase = phase ?? inferTransferUiPhase(status);

  ActiveTransfer copyWith({
    String? fileName,
    String? status,
    double? progress,
    bool? isDownload,
    TransferUiPhase? phase,
    String? detail,
    String? routeLabel,
    String? targetLabel,
    int? batchIndex,
    int? batchCount,
    Duration? etaRemaining,
    int? currentSpeedBps,
    int? averageSpeedBps,
    int? transferredBytes,
    int? totalBytes,
    int? rttMs,
    int? queuePosition,
    String? actionLabel,
    VoidCallback? action,
    String? secondaryActionLabel,
    VoidCallback? secondaryAction,
    bool clearActions = false,
  }) {
    return ActiveTransfer(
      id: id,
      fileName: fileName ?? this.fileName,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      isDownload: isDownload ?? this.isDownload,
      phase:
          phase ?? (status == null ? this.phase : inferTransferUiPhase(status)),
      detail: detail ?? this.detail,
      routeLabel: routeLabel ?? this.routeLabel,
      targetLabel: targetLabel ?? this.targetLabel,
      batchIndex: batchIndex ?? this.batchIndex,
      batchCount: batchCount ?? this.batchCount,
      etaRemaining: etaRemaining ?? this.etaRemaining,
      currentSpeedBps: currentSpeedBps ?? this.currentSpeedBps,
      averageSpeedBps: averageSpeedBps ?? this.averageSpeedBps,
      transferredBytes: transferredBytes ?? this.transferredBytes,
      totalBytes: totalBytes ?? this.totalBytes,
      rttMs: rttMs ?? this.rttMs,
      queuePosition: queuePosition ?? this.queuePosition,
      actionLabel: clearActions ? null : (actionLabel ?? this.actionLabel),
      action: clearActions ? null : (action ?? this.action),
      secondaryActionLabel: clearActions
          ? null
          : (secondaryActionLabel ?? this.secondaryActionLabel),
      secondaryAction:
          clearActions ? null : (secondaryAction ?? this.secondaryAction),
    );
  }
}
