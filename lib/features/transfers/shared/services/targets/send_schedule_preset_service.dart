import 'package:zap/shared/state/app_runtime.dart';
import 'package:get_storage/get_storage.dart';
import 'package:uuid/uuid.dart';
import 'package:zap/features/transfers/shared/services/targets/send_schedule_models.dart';

export 'package:zap/features/transfers/shared/services/targets/send_schedule_models.dart';

class SendSchedulePresetService extends AppResource {
  SendSchedulePresetService({GetStorage? storage})
      : _storage = storage ?? GetStorage();

  static const _presetsKey = 'send.presets';
  static const _scheduleKey = 'send.scheduled';
  final GetStorage _storage;
  final _uuid = const Uuid();

  final presets = <SendTargetPreset>[].signal;
  final scheduled = <ScheduledSendItem>[].signal;

  @override
  void onInit() {
    super.onInit();
    presets.assignAll(_readList(_presetsKey, SendTargetPreset.fromJson));
    scheduled.assignAll(_readList(_scheduleKey, ScheduledSendItem.fromJson));
  }

  void addPreset({
    required String label,
    required String targetUserId,
    String? targetDeviceId,
  }) {
    presets.insert(
      0,
      SendTargetPreset(
        id: _uuid.v4(),
        label: label,
        targetUserId: targetUserId,
        targetDeviceId: targetDeviceId,
        createdAt: DateTime.now(),
      ),
    );
    _persistPresets();
  }

  void removePreset(String id) {
    presets.removeWhere((preset) => preset.id == id);
    _persistPresets();
  }

  void renamePreset(String id, String label) {
    final normalized = label.trim();
    if (normalized.isEmpty) return;
    final index = presets.indexWhere((preset) => preset.id == id);
    if (index == -1) return;
    final existing = presets[index];
    presets[index] = SendTargetPreset(
      id: existing.id,
      label: normalized,
      targetUserId: existing.targetUserId,
      targetDeviceId: existing.targetDeviceId,
      createdAt: existing.createdAt,
    );
    _persistPresets();
  }

  ScheduledSendItem addScheduled({
    required String label,
    required DateTime runAt,
    required String targetUserId,
    String? targetDeviceId,
    required int fileCount,
  }) {
    final item = ScheduledSendItem(
      id: _uuid.v4(),
      label: label.trim().isEmpty ? 'Scheduled send' : label.trim(),
      runAt: runAt,
      targetUserId: targetUserId,
      targetDeviceId: targetDeviceId,
      fileCount: fileCount,
      createdAt: DateTime.now(),
    );
    scheduled.insert(0, item);
    _persistScheduled();
    return item;
  }

  void markRunning(String id) {
    _updateScheduled(
      id,
      (item) => item.copyWith(
        status: ScheduledSendStatus.running,
        startedAt: DateTime.now(),
        clearFailure: true,
      ),
    );
  }

  void markCompleted(String id) {
    _updateScheduled(
      id,
      (item) => item.copyWith(
        status: ScheduledSendStatus.completed,
        completedAt: DateTime.now(),
        clearFailure: true,
      ),
    );
  }

  void markFailed(String id, String reason) {
    _updateScheduled(
      id,
      (item) => item.copyWith(
        status: ScheduledSendStatus.failed,
        completedAt: DateTime.now(),
        failureReason: reason,
      ),
    );
  }

  void retryScheduled(String id, {DateTime? runAt}) {
    _updateScheduled(
      id,
      (item) => item.copyWith(
        status: ScheduledSendStatus.pending,
        runAt: runAt ?? DateTime.now(),
        clearFailure: true,
        clearStartedAt: true,
        clearCompletedAt: true,
      ),
    );
  }

  void cancelScheduled(String id) {
    _updateScheduled(
      id,
      (item) => item.copyWith(
        status: ScheduledSendStatus.cancelled,
        completedAt: DateTime.now(),
      ),
    );
  }

  void deleteScheduled(String id) {
    scheduled.removeWhere((item) => item.id == id);
    _persistScheduled();
  }

  void clearTerminalScheduled() {
    scheduled.removeWhere(
      (item) =>
          item.status == ScheduledSendStatus.completed ||
          item.status == ScheduledSendStatus.cancelled,
    );
    _persistScheduled();
  }

  List<T> _readList<T>(
    String key,
    T Function(Map<dynamic, dynamic>) decoder,
  ) {
    final raw = _storage.read<List<dynamic>>(key) ?? const [];
    return raw.whereType<Map>().map(decoder).toList(growable: false);
  }

  void _updateScheduled(
    String id,
    ScheduledSendItem Function(ScheduledSendItem item) update,
  ) {
    final index = scheduled.indexWhere((item) => item.id == id);
    if (index == -1) return;
    scheduled[index] = update(scheduled[index]);
    _persistScheduled();
  }

  void _persistPresets() {
    _storage.write(
      _presetsKey,
      presets.map((preset) => preset.toJson()).toList(growable: false),
    );
  }

  void _persistScheduled() {
    _storage.write(
      _scheduleKey,
      scheduled.map((item) => item.toJson()).toList(growable: false),
    );
  }
}
