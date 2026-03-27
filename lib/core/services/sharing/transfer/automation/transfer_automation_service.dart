import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:unishare_app/core/models/device_model.dart';
import 'package:unishare_app/core/models/shareable_file.dart';
import 'package:unishare_app/core/services/auth/auth_service.dart';
import 'package:unishare_app/core/services/device/device_service.dart';
import 'package:unishare_app/core/services/sharing/transfer/receive/receive_preferences_service.dart';
import 'package:unishare_app/core/utils/platform_detector.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

import 'transfer_automation_models.dart';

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

class TransferAutomationService extends GetxService {
  TransferAutomationService({GetStorage? storage})
      : _storage = storage ?? GetStorage();

  static const _rulesKey = 'automation.rules';
  static const _queueKey = 'automation.queue';
  static const _trustedDevicesKey = 'automation.trustedDevices';
  static const _sentSignaturesKey = 'automation.sentSignatures';
  static const _maxSentSignatures = 256;

  final GetStorage _storage;
  final RxList<AutomationRule> _rules = <AutomationRule>[].obs;
  final RxList<AutomationQueueItem> _queue = <AutomationQueueItem>[].obs;
  final RxSet<String> _trustedDeviceIds = <String>{}.obs;
  final RxSet<String> _sentSignatures = <String>{}.obs;
  final Map<String, StreamSubscription<FileSystemEvent>> _watchers = {};
  Worker? _deviceWatcher;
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
    if (Get.isRegistered<DeviceService>()) {
      _deviceWatcher = ever<List<DeviceModel>>(
        Get.find<DeviceService>().myDevices,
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

  Future<void> installStarterRules() async {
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
      await upsertRule(rule);
    }
  }

  Future<void> createWatchFolderRule({
    required String name,
    required String watchFolderPath,
    required String targetDeviceId,
    AutomationFileCategory fileCategory = AutomationFileCategory.any,
    bool wifiOnly = true,
  }) {
    return upsertRule(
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

  AutoReceivePlan? resolveAutoReceivePlan({
    required String sourceDeviceId,
    required String fileName,
    required String defaultDirectory,
    required bool sameLocalNetwork,
  }) {
    if (!isTrustedDevice(sourceDeviceId)) return null;

    final matchingRule = _rules.firstWhereOrNull((rule) {
      if (!rule.enabled || rule.type != AutomationRuleType.autoReceive) {
        return false;
      }
      if (rule.sourceDeviceId != null &&
          rule.sourceDeviceId != sourceDeviceId) {
        return false;
      }
      if (rule.wifiOnly && !sameLocalNetwork) {
        return false;
      }
      return _matchesCategory(rule.fileCategory, fileName);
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

  Future<void> maybeQueueWatchFolderFile(
    AutomationRule rule,
    String filePath,
  ) async {
    if (!rule.enabled || rule.type != AutomationRuleType.watchFolder) return;
    if (filePath.isEmpty || !await File(filePath).exists()) return;
    if (!_matchesCategory(rule.fileCategory, filePath)) return;

    final signature = await _signatureForPath(filePath);
    if (signature.isEmpty ||
        _sentSignatures.contains(signature) ||
        _queue.any((item) => item.signature == signature)) {
      return;
    }

    _queue.add(
      AutomationQueueItem(
        id: const Uuid().v4(),
        ruleId: rule.id,
        filePath: filePath,
        targetDeviceId: rule.targetDeviceId ?? '',
        signature: signature,
        createdAt: DateTime.now(),
      ),
    );
    _persistQueue();
    unawaited(_processQueue());
  }

  Future<void> _processQueue() async {
    if (_isProcessingQueue || _queue.isEmpty) return;
    if (!Get.isRegistered<DeviceService>()) return;

    final currentUid = Get.find<AuthService>().currentUser?.uid;
    if (currentUid == null) return;

    _isProcessingQueue = true;
    try {
      final deviceService = Get.find<DeviceService>();
      final controller = Get.isRegistered<RemoteShareController>()
          ? Get.find<RemoteShareController>()
          : Get.put(RemoteShareController(), permanent: true);

      for (var i = 0; i < _queue.length; i += 1) {
        final item = _queue[i];
        final rule =
            _rules.firstWhereOrNull((value) => value.id == item.ruleId);
        if (rule == null || !rule.enabled || item.targetDeviceId.isEmpty) {
          continue;
        }
        final target = deviceService.myDevices.firstWhereOrNull(
          (device) => device.id == item.targetDeviceId,
        );
        if (target == null || !target.isRecentlyActive) {
          continue;
        }
        if (rule.wifiOnly && !deviceService.isLikelySameLocalNetwork(target)) {
          continue;
        }
        if (!await File(item.filePath).exists()) {
          _queue.removeAt(i);
          i -= 1;
          _persistQueue();
          continue;
        }
        _queue[i] = item.copyWith(lastAttemptAt: DateTime.now());
        _persistQueue();

        try {
          final file = File(item.filePath);
          final shareable = ShareableFile.fromPlatformFile(
            PlatformFile(
              name: p.basename(item.filePath),
              path: item.filePath,
              size: await file.length(),
            ),
          );
          await controller.sendFilesToDeviceBatch([shareable], target);
          _markSignatureSent(item.signature);
          _queue.removeAt(i);
          i -= 1;
          _persistQueue();
        } catch (error) {
          Get.log('TransferAutomationService: queue send failed: $error');
        }
      }
    } finally {
      _isProcessingQueue = false;
    }
  }

  void _refreshWatchers() {
    final desiredRules = _rules
        .where((rule) =>
            rule.enabled &&
            rule.type == AutomationRuleType.watchFolder &&
            PlatformDetector.isWindows &&
            rule.watchFolderPath?.isNotEmpty == true)
        .toList(growable: false);

    final desiredIds = desiredRules.map((rule) => rule.id).toSet();
    for (final watcherId in _watchers.keys.toList(growable: false)) {
      if (desiredIds.contains(watcherId)) continue;
      _watchers.remove(watcherId)?.cancel();
    }

    for (final rule in desiredRules) {
      if (_watchers.containsKey(rule.id)) continue;
      final directory = Directory(rule.watchFolderPath!);
      if (!directory.existsSync()) continue;
      _watchers[rule.id] = directory.watch().listen((event) {
        if (event is! FileSystemCreateEvent &&
            event is! FileSystemModifyEvent) {
          return;
        }
        unawaited(_handleWatchEvent(rule, event.path));
      });
    }
  }

  Future<void> _handleWatchEvent(AutomationRule rule, String filePath) async {
    final stablePath = await _waitForStableFile(filePath);
    if (stablePath == null) return;
    await maybeQueueWatchFolderFile(rule, stablePath);
  }

  Future<String?> _waitForStableFile(String path) async {
    final file = File(path);
    if (!await file.exists()) return null;
    var previousLength = -1;
    for (var attempt = 0; attempt < 6; attempt += 1) {
      try {
        final length = await file.length();
        if (length > 0 && length == previousLength) {
          return path;
        }
        previousLength = length;
      } catch (_) {}
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    return previousLength > 0 ? path : null;
  }

  Future<String> _signatureForPath(String filePath) async {
    try {
      final file = File(filePath);
      final stat = await file.stat();
      return '$filePath|${stat.size}|${stat.modified.millisecondsSinceEpoch}';
    } catch (_) {
      return '';
    }
  }

  void _markSignatureSent(String signature) {
    if (signature.isEmpty) return;
    _sentSignatures.add(signature);
    if (_sentSignatures.length > _maxSentSignatures) {
      final trimmed = _sentSignatures.toList(growable: false)..sort();
      _sentSignatures
        ..clear()
        ..addAll(trimmed.skip(trimmed.length - _maxSentSignatures));
    }
    _persistSentSignatures();
  }

  bool _matchesCategory(AutomationFileCategory category, String fileName) {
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

  void _persistRules() {
    _storage.write(
      _rulesKey,
      _rules.map((rule) => rule.toJson()).toList(growable: false),
    );
  }

  void _persistQueue() {
    _storage.write(
      _queueKey,
      _queue.map((item) => item.toJson()).toList(growable: false),
    );
  }

  void _persistTrustedDevices() {
    _storage.write(
      _trustedDevicesKey,
      _trustedDeviceIds.toList(growable: false),
    );
  }

  void _persistSentSignatures() {
    _storage.write(
      _sentSignaturesKey,
      _sentSignatures.toList(growable: false),
    );
  }

  List<AutomationRule> _readRules() {
    final raw = _storage.read<List<dynamic>>(_rulesKey) ?? const [];
    return raw
        .whereType<Map>()
        .map(AutomationRule.fromJson)
        .where((rule) => rule.id.isNotEmpty)
        .toList(growable: false);
  }

  List<AutomationQueueItem> _readQueue() {
    final raw = _storage.read<List<dynamic>>(_queueKey) ?? const [];
    return raw
        .whereType<Map>()
        .map(AutomationQueueItem.fromJson)
        .where((item) => item.id.isNotEmpty)
        .toList(growable: false);
  }

  Set<String> _readTrustedDevices() {
    final raw = _storage.read<List<dynamic>>(_trustedDevicesKey) ?? const [];
    return raw.whereType<String>().toSet();
  }

  Set<String> _readSentSignatures() {
    final raw = _storage.read<List<dynamic>>(_sentSignaturesKey) ?? const [];
    return raw.whereType<String>().toSet();
  }
}
