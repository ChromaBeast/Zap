part of 'transfer_automation_service.dart';

void _persistAutomationRules(
  GetStorage storage,
  List<AutomationRule> rules,
) {
  storage.write(
    TransferAutomationService._rulesKey,
    rules.map((rule) => rule.toJson()).toList(growable: false),
  );
}

void _persistAutomationQueue(
  GetStorage storage,
  List<AutomationQueueItem> queue,
) {
  storage.write(
    TransferAutomationService._queueKey,
    queue.map((item) => item.toJson()).toList(growable: false),
  );
}

void _persistAutomationTrustedDevices(
  GetStorage storage,
  Set<String> trustedDeviceIds,
) {
  storage.write(
    TransferAutomationService._trustedDevicesKey,
    trustedDeviceIds.toList(growable: false),
  );
}

void _persistAutomationSentSignatures(
  GetStorage storage,
  Set<String> sentSignatures,
) {
  storage.write(
    TransferAutomationService._sentSignaturesKey,
    sentSignatures.toList(growable: false),
  );
}

List<AutomationRule> _readAutomationRules(GetStorage storage) {
  final raw =
      storage.read<List<dynamic>>(TransferAutomationService._rulesKey) ??
          const [];
  return raw
      .whereType<Map>()
      .map(AutomationRule.fromJson)
      .where((rule) => rule.id.isNotEmpty)
      .toList(growable: false);
}

List<AutomationQueueItem> _readAutomationQueue(GetStorage storage) {
  final raw =
      storage.read<List<dynamic>>(TransferAutomationService._queueKey) ??
          const [];
  return raw
      .whereType<Map>()
      .map(AutomationQueueItem.fromJson)
      .where((item) => item.id.isNotEmpty)
      .toList(growable: false);
}

Set<String> _readAutomationTrustedDevices(GetStorage storage) {
  final raw = storage
          .read<List<dynamic>>(TransferAutomationService._trustedDevicesKey) ??
      const [];
  return raw.whereType<String>().toSet();
}

Set<String> _readAutomationSentSignatures(GetStorage storage) {
  final raw = storage
          .read<List<dynamic>>(TransferAutomationService._sentSignaturesKey) ??
      const [];
  return raw.whereType<String>().toSet();
}
