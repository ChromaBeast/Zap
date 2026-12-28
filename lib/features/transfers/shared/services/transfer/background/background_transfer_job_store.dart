import 'package:get_storage/get_storage.dart';

class BackgroundAcceptJob {
  final String requestId;
  final String? senderId;
  final String filename;
  final int timestampMs;

  /// What the notification showed, when the push carried it.
  final int? fileCount;
  final int? totalSize;

  BackgroundAcceptJob({
    required this.requestId,
    this.senderId,
    required this.filename,
    required this.timestampMs,
    this.fileCount,
    this.totalSize,
  });

  Map<String, dynamic> toJson() => {
        'requestId': requestId,
        'senderId': senderId,
        'filename': filename,
        'timestampMs': timestampMs,
        if (fileCount != null) 'fileCount': fileCount,
        if (totalSize != null) 'totalSize': totalSize,
      };

  factory BackgroundAcceptJob.fromJson(Map<String, dynamic> json) =>
      BackgroundAcceptJob(
        requestId: json['requestId'] as String,
        senderId: json['senderId'] as String?,
        filename: json['filename'] as String,
        timestampMs: json['timestampMs'] as int,
        fileCount: json['fileCount'] as int?,
        totalSize: json['totalSize'] as int?,
      );
}

class BackgroundTransferJobStore {
  static const _key = 'bg.transfer.pending_accepts.v1';
  static const _ttlMs =
      24 * 60 * 60 * 1000; // Requests are revalidated before acceptance.
  final GetStorage _storage;

  BackgroundTransferJobStore({GetStorage? storage})
      : _storage = storage ?? GetStorage();

  void addPendingAccept(BackgroundAcceptJob job) {
    final list = _readRawJobs();
    list.add(job);
    _writeRawJobs(list);
  }

  List<BackgroundAcceptJob> loadPendingAccepts() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final all = _readRawJobs();
    final valid = all.where((job) => (now - job.timestampMs) < _ttlMs).toList();
    if (valid.length != all.length) _writeRawJobs(valid);
    return valid;
  }

  void complete(BackgroundAcceptJob completed) {
    final remaining = _readRawJobs()
        .where((job) =>
            job.requestId != completed.requestId ||
            job.timestampMs != completed.timestampMs)
        .toList();
    _writeRawJobs(remaining);
  }

  void remove(BackgroundAcceptJob job) => complete(job);

  bool get hasPending {
    final now = DateTime.now().millisecondsSinceEpoch;
    final all = _readRawJobs();
    return all.any((job) => (now - job.timestampMs) < _ttlMs);
  }

  List<BackgroundAcceptJob> _readRawJobs() {
    final raw = _storage.read<List<dynamic>>(_key);
    if (raw == null) return [];
    return raw
        .map((e) =>
            BackgroundAcceptJob.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  void _writeRawJobs(List<BackgroundAcceptJob> jobs) {
    _storage.write(_key, jobs.map((e) => e.toJson()).toList());
  }
}
