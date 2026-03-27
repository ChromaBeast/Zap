import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:unishare_app/core/utils/download_directory.dart';

enum DuplicateNamePolicy {
  rename,
  replace,
  skip,
}

extension DuplicateNamePolicyX on DuplicateNamePolicy {
  String get label {
    switch (this) {
      case DuplicateNamePolicy.rename:
        return 'Keep both';
      case DuplicateNamePolicy.replace:
        return 'Replace existing';
      case DuplicateNamePolicy.skip:
        return 'Skip duplicate';
    }
  }

  String get storageValue {
    return name;
  }
}

class ReceiveFilePlan {
  const ReceiveFilePlan({
    required this.fileName,
    required this.size,
    this.transferId,
    this.relativePath,
    this.sha256,
  });

  final String fileName;
  final int size;
  final String? transferId;
  final String? relativePath;
  final String? sha256;

  Map<String, dynamic> toJson() {
    return {
      'fileName': fileName,
      'size': size,
      if (transferId != null) 'transferId': transferId,
      if (relativePath != null) 'relativePath': relativePath,
      if (sha256 != null) 'sha256': sha256,
    };
  }

  factory ReceiveFilePlan.fromJson(Map<dynamic, dynamic> json) {
    return ReceiveFilePlan(
      fileName: json['fileName'] as String? ?? 'Incoming file',
      size: json['size'] as int? ?? 0,
      transferId: json['transferId'] as String?,
      relativePath: json['relativePath'] as String?,
      sha256: json['sha256'] as String?,
    );
  }
}

class PendingReceivePlan {
  const PendingReceivePlan({
    required this.destinationDirectory,
    required this.duplicatePolicy,
    required this.files,
  });

  final String destinationDirectory;
  final DuplicateNamePolicy duplicatePolicy;
  final List<ReceiveFilePlan> files;

  ReceiveFilePlan? fileForTransfer(String? transferId) {
    if (transferId == null) return null;
    return files.firstWhereOrNull((file) => file.transferId == transferId);
  }

  PendingReceivePlan removeTransfer(String? transferId) {
    if (transferId == null) return this;
    return PendingReceivePlan(
      destinationDirectory: destinationDirectory,
      duplicatePolicy: duplicatePolicy,
      files: files.where((file) => file.transferId != transferId).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'destinationDirectory': destinationDirectory,
      'duplicatePolicy': duplicatePolicy.storageValue,
      'files': files.map((file) => file.toJson()).toList(growable: false),
    };
  }

  factory PendingReceivePlan.fromJson(Map<dynamic, dynamic> json) {
    final duplicatePolicyValue = json['duplicatePolicy'] as String?;
    final filesJson = json['files'] as List? ?? const [];
    return PendingReceivePlan(
      destinationDirectory: json['destinationDirectory'] as String? ?? '',
      duplicatePolicy: DuplicateNamePolicy.values.firstWhereOrNull(
            (policy) => policy.storageValue == duplicatePolicyValue,
          ) ??
          DuplicateNamePolicy.rename,
      files: filesJson
          .whereType<Map>()
          .map(ReceiveFilePlan.fromJson)
          .toList(growable: false),
    );
  }
}

class ReceivePreferencesService extends GetxService {
  ReceivePreferencesService({GetStorage? storage})
      : _storage = storage ?? GetStorage();

  static const _lastDirectoryKey = 'receive.lastDirectory';
  static const _defaultDirectoryKey = 'receive.defaultDirectory';
  static const _duplicatePolicyKey = 'receive.duplicatePolicy';
  static const _autoOpenOnReceiveKey = 'receive.autoOpenOnReceive';
  static const _pendingPlanKey = 'receive.pendingPlan';
  static const defaultDesktopFallbackDirectory = 'UniShare';

  final GetStorage _storage;
  PendingReceivePlan? _pendingPlan;

  String? get lastDirectory => _storage.read<String>(_lastDirectoryKey);
  String? get defaultDirectory =>
      _storage.read<String>(_defaultDirectoryKey) ??
      _storage.read<String>(_lastDirectoryKey);

  DuplicateNamePolicy get duplicatePolicy {
    final value = _storage.read<String>(_duplicatePolicyKey);
    return DuplicateNamePolicy.values.firstWhereOrNull(
          (policy) => policy.storageValue == value,
        ) ??
        DuplicateNamePolicy.rename;
  }

  bool get autoOpenOnReceive =>
      _storage.read<bool>(_autoOpenOnReceiveKey) ?? false;

  Future<String> initialDirectory() async {
    final stored = defaultDirectory;
    if (stored != null && stored.isNotEmpty) {
      return stored;
    }
    final defaultDir = await getUniShareDownloadDirectory();
    return defaultDir.path;
  }

  void remember({
    required String destinationDirectory,
    required DuplicateNamePolicy duplicatePolicy,
  }) {
    _storage.write(_lastDirectoryKey, destinationDirectory);
    _storage.write(_defaultDirectoryKey, destinationDirectory);
    _storage.write(_duplicatePolicyKey, duplicatePolicy.storageValue);
  }

  void updateDefaults({
    String? destinationDirectory,
    DuplicateNamePolicy? duplicatePolicy,
    bool? autoOpenOnReceive,
  }) {
    if (destinationDirectory != null &&
        destinationDirectory.trim().isNotEmpty) {
      _storage.write(_defaultDirectoryKey, destinationDirectory);
      _storage.write(_lastDirectoryKey, destinationDirectory);
    }
    if (duplicatePolicy != null) {
      _storage.write(_duplicatePolicyKey, duplicatePolicy.storageValue);
    }
    if (autoOpenOnReceive != null) {
      _storage.write(_autoOpenOnReceiveKey, autoOpenOnReceive);
    }
  }

  void setPendingPlan(PendingReceivePlan? plan) {
    _pendingPlan = plan;
    if (plan != null) {
      remember(
        destinationDirectory: plan.destinationDirectory,
        duplicatePolicy: plan.duplicatePolicy,
      );
      _storage.write(_pendingPlanKey, plan.toJson());
    } else {
      _storage.remove(_pendingPlanKey);
    }
  }

  PendingReceivePlan? get pendingPlan => _pendingPlan ??= _readPendingPlan();

  void completeTransfer(String? transferId) {
    final plan = _pendingPlan;
    if (plan == null) return;
    final nextPlan = plan.removeTransfer(transferId);
    setPendingPlan(nextPlan.files.isEmpty ? null : nextPlan);
  }

  void clearPendingPlan() {
    setPendingPlan(null);
  }

  PendingReceivePlan? _readPendingPlan() {
    final raw = _storage.read(_pendingPlanKey);
    if (raw is! Map) {
      return null;
    }
    final plan = PendingReceivePlan.fromJson(raw);
    return plan.files.isEmpty ? null : plan;
  }
}
