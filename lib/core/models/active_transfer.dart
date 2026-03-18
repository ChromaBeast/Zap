import 'package:flutter/material.dart';

class ActiveTransfer {
  final String id;
  final String fileName;
  final String status;
  final double progress;
  final bool isDownload;
  final String? detail;
  final String? actionLabel;
  final VoidCallback? action;

  const ActiveTransfer({
    required this.id,
    required this.fileName,
    required this.status,
    required this.progress,
    required this.isDownload,
    this.detail,
    this.actionLabel,
    this.action,
  });

  ActiveTransfer copyWith({
    String? fileName,
    String? status,
    double? progress,
    bool? isDownload,
    String? detail,
    String? actionLabel,
    VoidCallback? action,
    bool clearAction = false,
  }) {
    return ActiveTransfer(
      id: id,
      fileName: fileName ?? this.fileName,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      isDownload: isDownload ?? this.isDownload,
      detail: detail ?? this.detail,
      actionLabel: clearAction ? null : (actionLabel ?? this.actionLabel),
      action: clearAction ? null : (action ?? this.action),
    );
  }
}
