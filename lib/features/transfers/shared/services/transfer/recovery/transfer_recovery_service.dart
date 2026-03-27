import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/recovery/transfer_recovery_models.dart';

class TransferRecoveryService extends GetxService {
  TransferRecoveryService({GetStorage? storage})
      : _storage = storage ?? GetStorage();

  static const _storageKey = 'transfer.recovery.jobs';
  final GetStorage _storage;
  final jobs = <TransferRecoveryJob>[].obs;

  @override
  void onInit() {
    super.onInit();
    jobs.assignAll(_readJobs());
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
    _writeJobs();
  }

  void removeJob(String jobId) {
    jobs.removeWhere((job) => job.jobId == jobId);
    _writeJobs();
  }

  void removeTransferIds(Iterable<String> transferIds) {
    final ids = transferIds.toSet();
    if (ids.isEmpty) return;
    final nextJobs = jobs
        .map((job) => job.removeTransferIds(ids))
        .where((job) => !job.isEmpty)
        .toList(growable: false);
    jobs.assignAll(nextJobs);
    _writeJobs();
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
    _writeJobs();
  }

  List<TransferRecoveryJob> _readJobs() {
    final raw = _storage.read(_storageKey);
    if (raw is! List) return const <TransferRecoveryJob>[];
    return raw
        .whereType<Map>()
        .map(TransferRecoveryJob.fromJson)
        .where((job) => job.jobId.isNotEmpty && job.files.isNotEmpty)
        .toList(growable: false);
  }

  void _writeJobs() {
    _storage.write(
      _storageKey,
      jobs.map((job) => job.toJson()).toList(growable: false),
    );
  }
}
