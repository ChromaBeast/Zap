enum AutomationFileCategory {
  any,
  photos,
  downloads,
  documents,
}

enum AutomationRuleType {
  autoReceive,
  watchFolder,
}

class AutomationRule {
  const AutomationRule({
    required this.id,
    required this.name,
    required this.type,
    required this.fileCategory,
    this.enabled = true,
    this.sourceDeviceId,
    this.targetDeviceId,
    this.destinationFolder,
    this.watchFolderPath,
    this.wifiOnly = true,
    this.autoAccept = false,
  });

  final String id;
  final String name;
  final AutomationRuleType type;
  final AutomationFileCategory fileCategory;
  final bool enabled;
  final String? sourceDeviceId;
  final String? targetDeviceId;
  final String? destinationFolder;
  final String? watchFolderPath;
  final bool wifiOnly;
  final bool autoAccept;

  AutomationRule copyWith({
    String? name,
    bool? enabled,
    String? sourceDeviceId,
    String? targetDeviceId,
    String? destinationFolder,
    String? watchFolderPath,
    bool? wifiOnly,
    bool? autoAccept,
    AutomationFileCategory? fileCategory,
  }) {
    return AutomationRule(
      id: id,
      name: name ?? this.name,
      type: type,
      fileCategory: fileCategory ?? this.fileCategory,
      enabled: enabled ?? this.enabled,
      sourceDeviceId: sourceDeviceId ?? this.sourceDeviceId,
      targetDeviceId: targetDeviceId ?? this.targetDeviceId,
      destinationFolder: destinationFolder ?? this.destinationFolder,
      watchFolderPath: watchFolderPath ?? this.watchFolderPath,
      wifiOnly: wifiOnly ?? this.wifiOnly,
      autoAccept: autoAccept ?? this.autoAccept,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'fileCategory': fileCategory.name,
      'enabled': enabled,
      if (sourceDeviceId != null) 'sourceDeviceId': sourceDeviceId,
      if (targetDeviceId != null) 'targetDeviceId': targetDeviceId,
      if (destinationFolder != null) 'destinationFolder': destinationFolder,
      if (watchFolderPath != null) 'watchFolderPath': watchFolderPath,
      'wifiOnly': wifiOnly,
      'autoAccept': autoAccept,
    };
  }

  factory AutomationRule.fromJson(Map<dynamic, dynamic> json) {
    final typeValue =
        json['type'] as String? ?? AutomationRuleType.autoReceive.name;
    final categoryValue =
        json['fileCategory'] as String? ?? AutomationFileCategory.any.name;
    return AutomationRule(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Automation',
      type: AutomationRuleType.values.firstWhere(
        (value) => value.name == typeValue,
        orElse: () => AutomationRuleType.autoReceive,
      ),
      fileCategory: AutomationFileCategory.values.firstWhere(
        (value) => value.name == categoryValue,
        orElse: () => AutomationFileCategory.any,
      ),
      enabled: json['enabled'] != false,
      sourceDeviceId: json['sourceDeviceId'] as String?,
      targetDeviceId: json['targetDeviceId'] as String?,
      destinationFolder: json['destinationFolder'] as String?,
      watchFolderPath: json['watchFolderPath'] as String?,
      wifiOnly: json['wifiOnly'] != false,
      autoAccept: json['autoAccept'] == true,
    );
  }
}

class AutomationQueueItem {
  const AutomationQueueItem({
    required this.id,
    required this.ruleId,
    required this.filePath,
    required this.targetDeviceId,
    required this.signature,
    required this.createdAt,
    this.lastAttemptAt,
  });

  final String id;
  final String ruleId;
  final String filePath;
  final String targetDeviceId;
  final String signature;
  final DateTime createdAt;
  final DateTime? lastAttemptAt;

  AutomationQueueItem copyWith({
    DateTime? lastAttemptAt,
  }) {
    return AutomationQueueItem(
      id: id,
      ruleId: ruleId,
      filePath: filePath,
      targetDeviceId: targetDeviceId,
      signature: signature,
      createdAt: createdAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ruleId': ruleId,
      'filePath': filePath,
      'targetDeviceId': targetDeviceId,
      'signature': signature,
      'createdAt': createdAt.millisecondsSinceEpoch,
      if (lastAttemptAt != null)
        'lastAttemptAt': lastAttemptAt!.millisecondsSinceEpoch,
    };
  }

  factory AutomationQueueItem.fromJson(Map<dynamic, dynamic> json) {
    return AutomationQueueItem(
      id: json['id'] as String? ?? '',
      ruleId: json['ruleId'] as String? ?? '',
      filePath: json['filePath'] as String? ?? '',
      targetDeviceId: json['targetDeviceId'] as String? ?? '',
      signature: json['signature'] as String? ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (json['createdAt'] as num?)?.toInt() ?? 0,
      ),
      lastAttemptAt: json['lastAttemptAt'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              (json['lastAttemptAt'] as num).toInt(),
            ),
    );
  }
}
