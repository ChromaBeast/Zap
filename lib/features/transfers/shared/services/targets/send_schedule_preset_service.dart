import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:uuid/uuid.dart';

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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'targetUserId': targetUserId,
      'targetDeviceId': targetDeviceId,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory SendTargetPreset.fromJson(Map<dynamic, dynamic> json) {
    return SendTargetPreset(
      id: json['id'] as String? ?? const Uuid().v4(),
      label: json['label'] as String? ?? 'Preset',
      targetUserId: json['targetUserId'] as String? ?? '',
      targetDeviceId: json['targetDeviceId'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (json['createdAt'] as num?)?.toInt() ?? 0,
      ),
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
  });

  final String id;
  final String label;
  final DateTime runAt;
  final String targetUserId;
  final String? targetDeviceId;
  final int fileCount;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'runAt': runAt.millisecondsSinceEpoch,
      'targetUserId': targetUserId,
      'targetDeviceId': targetDeviceId,
      'fileCount': fileCount,
    };
  }

  factory ScheduledSendItem.fromJson(Map<dynamic, dynamic> json) {
    return ScheduledSendItem(
      id: json['id'] as String? ?? const Uuid().v4(),
      label: json['label'] as String? ?? 'Scheduled send',
      runAt: DateTime.fromMillisecondsSinceEpoch(
        (json['runAt'] as num?)?.toInt() ?? 0,
      ),
      targetUserId: json['targetUserId'] as String? ?? '',
      targetDeviceId: json['targetDeviceId'] as String?,
      fileCount: (json['fileCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class SendSchedulePresetService extends GetxService {
  SendSchedulePresetService({GetStorage? storage})
      : _storage = storage ?? GetStorage();

  static const _presetsKey = 'send.presets';
  static const _scheduleKey = 'send.scheduled';
  final GetStorage _storage;
  final _uuid = const Uuid();

  final presets = <SendTargetPreset>[].obs;
  final scheduled = <ScheduledSendItem>[].obs;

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

  void addScheduled({
    required String label,
    required DateTime runAt,
    required String targetUserId,
    String? targetDeviceId,
    required int fileCount,
  }) {
    scheduled.insert(
      0,
      ScheduledSendItem(
        id: _uuid.v4(),
        label: label,
        runAt: runAt,
        targetUserId: targetUserId,
        targetDeviceId: targetDeviceId,
        fileCount: fileCount,
      ),
    );
    _persistScheduled();
  }

  void cancelScheduled(String id) {
    scheduled.removeWhere((item) => item.id == id);
    _persistScheduled();
  }

  List<T> _readList<T>(
    String key,
    T Function(Map<dynamic, dynamic>) decoder,
  ) {
    final raw = _storage.read<List<dynamic>>(key) ?? const [];
    return raw.whereType<Map>().map(decoder).toList(growable: false);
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
