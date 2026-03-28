import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/automation/transfer_automation_models.dart';

void main() {
  group('Transfer automation models', () {
    test('round-trips automation rules and queue items', () {
      final rule = AutomationRule(
        id: 'watch-folder',
        name: 'Watch folder',
        type: AutomationRuleType.watchFolder,
        fileCategory: AutomationFileCategory.documents,
        enabled: true,
        sourceDeviceId: 'device-1',
        targetDeviceId: 'device-2',
        destinationFolder: '/downloads/docs',
        watchFolderPath: '/watch',
        wifiOnly: false,
        autoAccept: true,
      );
      final queueItem = AutomationQueueItem(
        id: 'queue-1',
        ruleId: rule.id,
        filePath: '/watch/report.pdf',
        targetDeviceId: 'device-2',
        signature: 'sig-123',
        createdAt: DateTime(2026, 3, 28, 10, 15),
        lastAttemptAt: DateTime(2026, 3, 28, 10, 17),
      );

      final ruleRoundTrip = AutomationRule.fromJson(rule.toJson());
      final queueRoundTrip = AutomationQueueItem.fromJson(queueItem.toJson());

      expect(ruleRoundTrip.id, rule.id);
      expect(ruleRoundTrip.type, AutomationRuleType.watchFolder);
      expect(ruleRoundTrip.fileCategory, AutomationFileCategory.documents);
      expect(ruleRoundTrip.destinationFolder, '/downloads/docs');
      expect(ruleRoundTrip.watchFolderPath, '/watch');
      expect(ruleRoundTrip.wifiOnly, isFalse);
      expect(ruleRoundTrip.autoAccept, isTrue);

      expect(queueRoundTrip.id, queueItem.id);
      expect(queueRoundTrip.ruleId, rule.id);
      expect(queueRoundTrip.filePath, '/watch/report.pdf');
      expect(queueRoundTrip.targetDeviceId, 'device-2');
      expect(queueRoundTrip.signature, 'sig-123');
      expect(queueRoundTrip.createdAt, queueItem.createdAt);
      expect(queueRoundTrip.lastAttemptAt, queueItem.lastAttemptAt);
    });

    test('falls back to safe defaults for unknown values', () {
      final rule = AutomationRule.fromJson({
        'id': 'rule-unknown',
        'name': 'Unknown',
        'type': 'does-not-exist',
        'fileCategory': 'does-not-exist',
        'enabled': true,
      });
      final queueItem = AutomationQueueItem.fromJson({
        'id': 'queue-unknown',
        'ruleId': 'rule-unknown',
        'filePath': '/watch/file.txt',
        'targetDeviceId': 'device-2',
        'signature': 'sig-unknown',
        'createdAt': 1,
      });

      expect(rule.type, AutomationRuleType.autoReceive);
      expect(rule.fileCategory, AutomationFileCategory.any);
      expect(rule.wifiOnly, isTrue);
      expect(rule.autoAccept, isFalse);
      expect(queueItem.lastAttemptAt, isNull);
    });
  });
}
