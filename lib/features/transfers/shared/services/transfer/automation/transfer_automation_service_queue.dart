part of 'transfer_automation_service.dart';

Future<void> _maybeQueueWatchFolderFile(
  TransferAutomationService service,
  AutomationRule rule,
  String filePath,
) async {
  if (!rule.enabled || rule.type != AutomationRuleType.watchFolder) return;
  if (filePath.isEmpty || !await File(filePath).exists()) return;
  if (!_matchesAutomationCategory(rule.fileCategory, filePath)) return;

  final signature = await _signatureForPath(filePath);
  if (signature.isEmpty ||
      service._sentSignatures.contains(signature) ||
      service._queue.any((item) => item.signature == signature)) {
    return;
  }

  service._queue.add(
    AutomationQueueItem(
      id: const Uuid().v4(),
      ruleId: rule.id,
      filePath: filePath,
      targetDeviceId: rule.targetDeviceId ?? '',
      signature: signature,
      createdAt: DateTime.now(),
    ),
  );
  service._persistQueue();
  unawaited(service._processQueue());
}

Future<void> _processAutomationQueue(TransferAutomationService service) async {
  if (service._isProcessingQueue || service._queue.isEmpty) return;
  if (!AppResources.isRegistered<DeviceService>()) return;

  final currentUid = AppResources.find<AuthService>().currentUser?.uid;
  if (currentUid == null) return;

  service._isProcessingQueue = true;
  try {
    final deviceService = AppResources.find<DeviceService>();
    final controller = AppResources.isRegistered<RemoteShareWorkflow>()
        ? AppResources.find<RemoteShareWorkflow>()
        : AppResources.put(RemoteShareWorkflow(), permanent: true);

    for (var i = 0; i < service._queue.length; i += 1) {
      final item = service._queue[i];
      final rule =
          service._rules.firstWhereOrNull((value) => value.id == item.ruleId);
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
        service._queue.removeAt(i);
        i -= 1;
        service._persistQueue();
        continue;
      }
      service._queue[i] = item.copyWith(lastAttemptAt: DateTime.now());
      service._persistQueue();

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
        _markSignatureSent(service, item.signature);
        service._queue.removeAt(i);
        i -= 1;
        service._persistQueue();
      } catch (error) {
        AppResources.log('TransferAutomationService: queue send failed: $error');
      }
    }
  } finally {
    service._isProcessingQueue = false;
  }
}

void _refreshAutomationWatchers(TransferAutomationService service) {
  final desiredRules = service._rules
      .where((rule) =>
          rule.enabled &&
          rule.type == AutomationRuleType.watchFolder &&
          PlatformDetector.isWindows &&
          rule.watchFolderPath?.isNotEmpty == true)
      .toList(growable: false);

  final desiredIds = desiredRules.map((rule) => rule.id).toSet();
  for (final watcherId in service._watchers.keys.toList(growable: false)) {
    if (desiredIds.contains(watcherId)) continue;
    service._watchers.remove(watcherId)?.cancel();
  }

  for (final rule in desiredRules) {
    if (service._watchers.containsKey(rule.id)) continue;
    final directory = Directory(rule.watchFolderPath!);
    if (!directory.existsSync()) continue;
    service._watchers[rule.id] = directory.watch().listen((event) {
      if (event is! FileSystemCreateEvent && event is! FileSystemModifyEvent) {
        return;
      }
      unawaited(_handleAutomationWatchEvent(service, rule, event.path));
    });
  }
}

Future<void> _handleAutomationWatchEvent(
  TransferAutomationService service,
  AutomationRule rule,
  String filePath,
) async {
  final stablePath = await _waitForStableAutomationFile(filePath);
  if (stablePath == null) return;
  await service.maybeQueueWatchFolderFile(rule, stablePath);
}

Future<String?> _waitForStableAutomationFile(String path) async {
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

void _markSignatureSent(
  TransferAutomationService service,
  String signature,
) {
  if (signature.isEmpty) return;
  service._sentSignatures.add(signature);
  if (service._sentSignatures.length > TransferAutomationService._maxSentSignatures) {
    final trimmed = service._sentSignatures.toList(growable: false)..sort();
    service._sentSignatures
      ..clear()
      ..addAll(
        trimmed.skip(
          trimmed.length - TransferAutomationService._maxSentSignatures,
        ),
      );
  }
  service._persistSentSignatures();
}
