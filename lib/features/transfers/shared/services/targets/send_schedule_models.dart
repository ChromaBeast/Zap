import 'package:uuid/uuid.dart';

enum ScheduledSendStatus {
  pending,
  running,
  completed,
  failed,
  cancelled,
}

extension ScheduledSendStatusLabel on ScheduledSendStatus {
  String get label {
    switch (this) {
      case ScheduledSendStatus.pending:
        return 'Pending';
      case ScheduledSendStatus.running:
        return 'Running';
      case ScheduledSendStatus.completed:
        return 'Completed';
      case ScheduledSendStatus.failed:
        return 'Failed';
      case ScheduledSendStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class SendTargetPreset {
  const SendTargetPreset({
    required this.id,
    required this.label,
    required this.targetUserId,
    this.targetDeviceId,
    required this.createdAt,
  });

  final String id;
  final String label;
  final String targetUserId;
  final String? targetDeviceId;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'targetUserId': targetUserId,
        'targetDeviceId': targetDeviceId,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  factory SendTargetPreset.fromJson(Map<dynamic, dynamic> json) {
    return SendTargetPreset(
      id: json['id'] as String? ?? const Uuid().v4(),
      label: json['label'] as String? ?? 'Preset',
      targetUserId: json['targetUserId'] as String? ?? '',
      targetDeviceId: json['targetDeviceId'] as String?,
      createdAt: _readDate(json['createdAt']),
    );
  }
}

class ScheduledSendItem {
  const ScheduledSendItem({
    required this.id,
    required this.label,
    required this.runAt,
    required this.targetUserId,
    this.targetDeviceId,
    required this.fileCount,
    this.status = ScheduledSendStatus.pending,
    required this.createdAt,
    this.startedAt,
    this.completedAt,
    this.failureReason,
  });

  final String id;
  final String label;
  final DateTime runAt;
  final String targetUserId;
  final String? targetDeviceId;
  final int fileCount;
  final ScheduledSendStatus status;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String? failureReason;

  bool get canRetry =>
      status == ScheduledSendStatus.failed ||
      status == ScheduledSendStatus.cancelled;

  bool get canCancel =>
      status == ScheduledSendStatus.pending ||
      status == ScheduledSendStatus.running;

  ScheduledSendItem copyWith({
    String? label,
    DateTime? runAt,
    ScheduledSendStatus? status,
    DateTime? startedAt,
    DateTime? completedAt,
    String? failureReason,
    bool clearFailure = false,
    bool clearStartedAt = false,
    bool clearCompletedAt = false,
  }) {
    return ScheduledSendItem(
      id: id,
      label: label ?? this.label,
      runAt: runAt ?? this.runAt,
      targetUserId: targetUserId,
      targetDeviceId: targetDeviceId,
      fileCount: fileCount,
      status: status ?? this.status,
      createdAt: createdAt,
      startedAt: clearStartedAt ? null : (startedAt ?? this.startedAt),
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      failureReason:
          clearFailure ? null : (failureReason ?? this.failureReason),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'runAt': runAt.millisecondsSinceEpoch,
        'targetUserId': targetUserId,
        'targetDeviceId': targetDeviceId,
        'fileCount': fileCount,
        'status': status.name,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'startedAt': startedAt?.millisecondsSinceEpoch,
        'completedAt': completedAt?.millisecondsSinceEpoch,
        'failureReason': failureReason,
      };

  factory ScheduledSendItem.fromJson(Map<dynamic, dynamic> json) {
    return ScheduledSendItem(
      id: json['id'] as String? ?? const Uuid().v4(),
      label: json['label'] as String? ?? 'Scheduled send',
      runAt: _readDate(json['runAt']),
      targetUserId: json['targetUserId'] as String? ?? '',
      targetDeviceId: json['targetDeviceId'] as String?,
      fileCount: (json['fileCount'] as num?)?.toInt() ?? 0,
      status: ScheduledSendStatus.values.firstWhere(
        (status) => status.name == json['status'],
        orElse: () => ScheduledSendStatus.pending,
      ),
      createdAt: _readDate(json['createdAt'], fallback: DateTime.now()),
      startedAt: _readOptionalDate(json['startedAt']),
      completedAt: _readOptionalDate(json['completedAt']),
      failureReason: json['failureReason'] as String?,
    );
  }
}

DateTime _readDate(Object? value, {DateTime? fallback}) {
  final millis = (value as num?)?.toInt();
  if (millis == null || millis <= 0) return fallback ?? DateTime.now();
  return DateTime.fromMillisecondsSinceEpoch(millis);
}

DateTime? _readOptionalDate(Object? value) {
  final millis = (value as num?)?.toInt();
  if (millis == null || millis <= 0) return null;
  return DateTime.fromMillisecondsSinceEpoch(millis);
}
