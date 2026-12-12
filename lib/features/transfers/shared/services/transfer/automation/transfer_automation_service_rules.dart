part of 'transfer_automation_service.dart';

Future<void> _installStarterRules(TransferAutomationService service) async {
  if (!PlatformDetector.isWindows) return;
  final rulesToAdd = <AutomationRule>[
    AutomationRule(
      id: 'starter_photos',
      name: 'Phone photos to Pictures',
      type: AutomationRuleType.autoReceive,
      fileCategory: AutomationFileCategory.photos,
      destinationFolder: _defaultWindowsFolder('Pictures'),
      wifiOnly: true,
      autoAccept: true,
    ),
    AutomationRule(
      id: 'starter_downloads',
      name: 'Phone downloads to Downloads',
      type: AutomationRuleType.autoReceive,
      fileCategory: AutomationFileCategory.downloads,
      destinationFolder: _defaultWindowsFolder('Downloads'),
      wifiOnly: true,
      autoAccept: true,
    ),
    AutomationRule(
      id: 'starter_documents',
      name: 'Phone documents to Documents',
      type: AutomationRuleType.autoReceive,
      fileCategory: AutomationFileCategory.documents,
      destinationFolder: _defaultWindowsFolder('Documents'),
      wifiOnly: true,
      autoAccept: true,
    ),
  ];
  for (final rule in rulesToAdd) {
    await service.upsertRule(rule);
  }
}

Future<void> _createWatchFolderRule(
  TransferAutomationService service, {
  required String name,
  required String watchFolderPath,
  required String targetDeviceId,
  AutomationFileCategory fileCategory = AutomationFileCategory.any,
  bool wifiOnly = true,
}) {
  return service.upsertRule(
    AutomationRule(
      id: const Uuid().v4(),
      name: name,
      type: AutomationRuleType.watchFolder,
      fileCategory: fileCategory,
      watchFolderPath: watchFolderPath,
      targetDeviceId: targetDeviceId,
      wifiOnly: wifiOnly,
    ),
  );
}

AutoReceivePlan? _resolveAutoReceivePlan(
  TransferAutomationService service, {
  required String sourceDeviceId,
  required String fileName,
  required String defaultDirectory,
  required bool sameLocalNetwork,
}) {
  if (!service.isTrustedDevice(sourceDeviceId)) return null;

  final matchingRule = service._rules.firstWhereOrNull((rule) {
    if (!rule.enabled || rule.type != AutomationRuleType.autoReceive) {
      return false;
    }
    if (rule.sourceDeviceId != null && rule.sourceDeviceId != sourceDeviceId) {
      return false;
    }
    if (rule.wifiOnly && !sameLocalNetwork) {
      return false;
    }
    return _matchesAutomationCategory(rule.fileCategory, fileName);
  });

  if (matchingRule == null) {
    return AutoReceivePlan(
      destinationDirectory: defaultDirectory,
      autoAccept: true,
    );
  }

  return AutoReceivePlan(
    destinationDirectory:
        matchingRule.destinationFolder?.trim().isNotEmpty == true
            ? matchingRule.destinationFolder!
            : defaultDirectory,
    autoAccept: matchingRule.autoAccept,
    rule: matchingRule,
  );
}

bool _matchesAutomationCategory(
  AutomationFileCategory category,
  String fileName,
) {
  if (category == AutomationFileCategory.any) return true;
  final normalized = p.basename(fileName).toLowerCase();
  final extension = p.extension(normalized);
  switch (category) {
    case AutomationFileCategory.any:
      return true;
    case AutomationFileCategory.photos:
      return const {
        '.jpg',
        '.jpeg',
        '.png',
        '.heic',
        '.gif',
        '.webp',
        '.bmp',
      }.contains(extension);
    case AutomationFileCategory.downloads:
      return normalized.contains('download') ||
          const {
            '.zip',
            '.rar',
            '.7z',
            '.apk',
            '.exe',
            '.msi',
            '.csv',
            '.txt',
          }.contains(extension);
    case AutomationFileCategory.documents:
      return const {
        '.pdf',
        '.doc',
        '.docx',
        '.ppt',
        '.pptx',
        '.xls',
        '.xlsx',
        '.pages',
        '.numbers',
        '.key',
        '.rtf',
      }.contains(extension);
  }
}

String _defaultWindowsFolder(String folderName) {
  final userProfile = Platform.environment['USERPROFILE'] ?? '';
  if (userProfile.isEmpty) {
    return p.join(
      ReceivePreferencesService.defaultDesktopFallbackDirectory,
      folderName,
    );
  }
  return p.join(userProfile, folderName);
}
