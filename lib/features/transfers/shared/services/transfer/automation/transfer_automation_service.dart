import 'dart:async';
import 'dart:io';

import 'package:zap/shared/state/zap.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/utils/platform_detector.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';

import 'transfer_automation_models.dart';

part 'transfer_automation_service_queue.dart';
part 'transfer_automation_service_rules.dart';
part 'transfer_automation_service_storage.dart';

class TransferAutomationService extends AppResource {
  TransferAutomationService({GetStorage? storage})
      : _storage = storage ?? GetStorage();

  static const _rulesKey = 'automation.rules';
  static const _queueKey = 'automation.queue';
  static const _trustedDevicesKey = 'automation.trustedDevices';
  static const _sentSignaturesKey = 'automation.sentSignatures';
  static const _maxSentSignatures = 256;

  final GetStorage _storage;
  final AppSignalList<AutomationRule> _rules = <AutomationRule>[].signal;
  final AppSignalList<AutomationQueueItem> _queue = <AutomationQueueItem>[].signal;
  final AppSignalSet<String> _trustedDeviceIds = <String>{}.signal;
  final AppSignalSet<String> _sentSignatures = <String>{}.signal;
  final Map<String, StreamSubscription<FileSystemEvent>> _watchers = {};
  AppSubscription? _deviceWatcher;
  bool _isProcessingQueue = false;

  List<AutomationRule> get rules => _rules.toList(growable: false);
  List<AutomationQueueItem> get queue => _queue.toList(growable: false);
  Set<String> get trustedDeviceIds => _trustedDeviceIds.toSet();

  @override
  void onInit() {
    super.onInit();
    _rules.assignAll(_readRules());
    _queue.assignAll(_readQueue());
    _trustedDeviceIds.addAll(_readTrustedDevices());
    _sentSignatures.addAll(_readSentSignatures());
    if (Zap.isRegistered<DeviceService>()) {
      _deviceWatcher = listenSignal<List<DeviceModel>>(
        Zap.find<DeviceService>().myDevices,
        (_) => _processQueue(),
      );
    }
    _refreshWatchers();
    unawaited(_processQueue());
  }

  @override
  void onClose() {
    _deviceWatcher?.dispose();
    for (final watcher in _watchers.values) {
      watcher.cancel();
    }
    _watchers.clear();
    super.onClose();
  }

  bool isTrustedDevice(String deviceId) => _trustedDeviceIds.contains(deviceId);

  Future<void> setTrustedDevice(String deviceId, bool trusted) async {
    if (trusted) {
      _trustedDeviceIds.add(deviceId);
    } else {
      _trustedDeviceIds.remove(deviceId);
    }
    _persistTrustedDevices();
  }

  Future<void> upsertRule(AutomationRule rule) async {
    final index = _rules.indexWhere((existing) => existing.id == rule.id);
    if (index == -1) {
      _rules.add(rule);
    } else {
      _rules[index] = rule;
    }
    _persistRules();
    _refreshWatchers();
    unawaited(_processQueue());
  }

  Future<void> removeRule(String ruleId) async {
    _rules.removeWhere((rule) => rule.id == ruleId);
    _queue.removeWhere((item) => item.ruleId == ruleId);
    _persistRules();
    _persistQueue();
    _refreshWatchers();
  }

  Future<void> installStarterRules() => _installStarterRules(this);

  Future<void> createWatchFolderRule({
    required String name,
    required String watchFolderPath,
    required String targetDeviceId,
    AutomationFileCategory fileCategory = AutomationFileCategory.any,
    bool wifiOnly = true,
  }) {
    return _createWatchFolderRule(
      this,
      name: name,
      watchFolderPath: watchFolderPath,
      targetDeviceId: targetDeviceId,
      fileCategory: fileCategory,
      wifiOnly: wifiOnly,
    );
  }

  AutoReceivePlan? resolveAutoReceivePlan({
    required String sourceDeviceId,
    required String fileName,
    required String defaultDirectory,
    required bool sameLocalNetwork,
  }) {
    return _resolveAutoReceivePlan(
      this,
      sourceDeviceId: sourceDeviceId,
      fileName: fileName,
      defaultDirectory: defaultDirectory,
      sameLocalNetwork: sameLocalNetwork,
    );
  }

  Future<void> maybeQueueWatchFolderFile(
    AutomationRule rule,
    String filePath,
  ) {
    return _maybeQueueWatchFolderFile(this, rule, filePath);
  }

  Future<void> _processQueue() => _processAutomationQueue(this);

  void _refreshWatchers() => _refreshAutomationWatchers(this);

  void _persistRules() => _persistAutomationRules(_storage, _rules);
  void _persistQueue() => _persistAutomationQueue(_storage, _queue);
  void _persistTrustedDevices() =>
      _persistAutomationTrustedDevices(_storage, _trustedDeviceIds);
  void _persistSentSignatures() =>
      _persistAutomationSentSignatures(_storage, _sentSignatures);

  List<AutomationRule> _readRules() => _readAutomationRules(_storage);
  List<AutomationQueueItem> _readQueue() => _readAutomationQueue(_storage);
  Set<String> _readTrustedDevices() =>
      _readAutomationTrustedDevices(_storage);
  Set<String> _readSentSignatures() =>
      _readAutomationSentSignatures(_storage);
}

class AutoReceivePlan {
  const AutoReceivePlan({
    required this.destinationDirectory,
    required this.autoAccept,
    this.rule,
  });

  final String destinationDirectory;
  final bool autoAccept;
  final AutomationRule? rule;
}
