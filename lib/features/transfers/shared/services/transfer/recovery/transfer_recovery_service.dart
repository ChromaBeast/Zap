import 'dart:async';

import 'package:zap/shared/state/zap.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_models.dart';
import 'package:zap/shared/services/system/storage/encrypted_local_storage_service.dart';

class TransferRecoveryService extends AppResource {
  TransferRecoveryService({
    GetStorage? storage,
    EncryptedLocalStorageService? encryptedStorage,
  })  : _storage = storage ?? GetStorage(),
        _encryptedStorageOverride = encryptedStorage;

  static const _storageKey = 'transfer.recovery.jobs';
  final GetStorage _storage;
  final EncryptedLocalStorageService? _encryptedStorageOverride;
  EncryptedLocalStorageService get _encryptedStorage =>
      _encryptedStorageOverride ??
      (Zap.maybeFind<EncryptedLocalStorageService>() ??
          Zap.put(EncryptedLocalStorageService(), permanent: true));

  final jobs = <TransferRecoveryJob>[].signal;

  @override
  void onInit() {
    super.onInit();
    _hydrateJobs();
  }

  List<TransferRecoveryJob> jobsForKind(TransferRecoveryKind kind) {
    return jobs.where((job) => job.kind == kind).toList(growable: false);
  }

  TransferRecoveryJob? jobForTransferId(String transferId) {
    for (final job in jobs) {
      for (final file in job.files) {
        if (file.transferId == transferId) {
          return job;
        }
      }
    }
    return null;
  }

  void upsertJob(TransferRecoveryJob job) {
    final index = jobs.indexWhere((item) => item.jobId == job.jobId);
    if (index == -1) {
      jobs.add(job);
    } else {
      jobs[index] = job;
    }
    _scheduleWrite();
  }

  void removeJob(String jobId) {
    jobs.removeWhere((job) => job.jobId == jobId);
    _scheduleWrite();
  }

  void removeTransferIds(Iterable<String> transferIds) {
    final ids = transferIds.toSet();
    if (ids.isEmpty) return;
    final nextJobs = jobs
        .map((job) => job.removeTransferIds(ids))
        .where((job) => !job.isEmpty)
        .toList(growable: false);
    jobs.assignAll(nextJobs);
    _scheduleWrite();
  }

  void updateJob(
    String jobId, {
    String? status,
    String? detail,
    List<TransferRecoveryFile>? files,
    Map<String, dynamic>? metadata,
  }) {
    final index = jobs.indexWhere((job) => job.jobId == jobId);
    if (index == -1) return;
    jobs[index] = jobs[index].copyWith(
      status: status,
      detail: detail,
      files: files,
      metadata: metadata,
      updatedAt: DateTime.now(),
    );
    _scheduleWrite();
  }

  List<TransferRecoveryJob> _readJobs() {
    final raw = _storage.read(_storageKey);
    if (raw is! List) return const <TransferRecoveryJob>[];
    return _jobsFromRaw(raw);
  }

  List<TransferRecoveryJob> _jobsFromRaw(List raw) {
    return raw
        .whereType<Map>()
        .map(TransferRecoveryJob.fromJson)
        .where((job) => job.jobId.isNotEmpty && job.files.isNotEmpty)
        .toList(growable: false);
  }

  Future<void>? _pendingWrite;
  Future<void> flush() => _pendingWrite ?? Future<void>.value();

  void _scheduleWrite() {
    final payload = jobs.map((job) => job.toJson()).toList(growable: false);
    _pendingWrite = (_pendingWrite ?? Future<void>.value())
        .then((_) => _encryptedStorage.writeJson(_storageKey, payload));
  }

  Future<void> _hydrateJobs() async {
    try {
      final encrypted = await _encryptedStorage.readJson(_storageKey);
      if (encrypted is List) {
        jobs.assignAll(_jobsFromRaw(encrypted));
        if (_storage.hasData(_storageKey)) {
          await _storage.remove(_storageKey);
        }
        _pruneStaleJobs();
        return;
      }

      final legacy = _readJobs();
      jobs.assignAll(legacy);
      if (legacy.isNotEmpty) {
        await _encryptedStorage.writeJson(
          _storageKey,
          legacy.map((job) => job.toJson()).toList(growable: false),
        );
        await _storage.remove(_storageKey);
      }
      _pruneStaleJobs();
    } catch (error) {
      Zap.log('TransferRecoveryService: secure hydration failed: $error');
      jobs.assignAll(_readJobs());
      _pruneStaleJobs();
    }
  }

  void _pruneStaleJobs() {
    final now = DateTime.now();
    final pruned = jobs.where((job) {
      final isExpired = now.difference(job.updatedAt).inDays > 7;
      if (isExpired) return false;
      final allMissing = job.files.every(
          (file) => file.filePath != '__content_uri__' && !file.existsSync);
      if (allMissing) return false;
      return true;
    }).toList();

    if (pruned.length != jobs.length) {
      jobs.assignAll(pruned);
      _scheduleWrite();
    }
  }
}
