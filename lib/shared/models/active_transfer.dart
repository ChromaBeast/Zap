import 'package:flutter/material.dart';
import 'package:unishare_app/shared/models/transfer_ui_phase.dart';

class ActiveTransfer {
  final String id;
  final String fileName;
  final String status;
  final double progress;
  final bool isDownload;
  final TransferUiPhase phase;
  final String? detail;
  final String? targetLabel;
  final int? batchIndex;
  final int? batchCount;
  final Duration? etaRemaining;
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
    this.targetLabel,
    this.batchIndex,
    this.batchCount,
    this.etaRemaining,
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
    String? targetLabel,
    int? batchIndex,
    int? batchCount,
    Duration? etaRemaining,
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
      phase: phase ?? inferTransferUiPhase(status ?? this.status),
      detail: detail ?? this.detail,
      targetLabel: targetLabel ?? this.targetLabel,
      batchIndex: batchIndex ?? this.batchIndex,
      batchCount: batchCount ?? this.batchCount,
      etaRemaining: etaRemaining ?? this.etaRemaining,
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
