import 'package:get_storage/get_storage.dart';

class BackgroundAcceptJob {
  final String requestId;
  final String? senderId;
  final String filename;
  final int timestampMs;

  BackgroundAcceptJob({
    required this.requestId,
    this.senderId,
    required this.filename,
    required this.timestampMs,
  });

  Map<String, dynamic> toJson() => {
        'requestId': requestId,
        'senderId': senderId,
        'filename': filename,
        'timestampMs': timestampMs,
      };

  factory BackgroundAcceptJob.fromJson(Map<String, dynamic> json) =>
      BackgroundAcceptJob(
        requestId: json['requestId'] as String,
        senderId: json['senderId'] as String?,
        filename: json['filename'] as String,
        timestampMs: json['timestampMs'] as int,
      );
}

class BackgroundTransferJobStore {
  static const _key = 'bg.transfer.pending_accepts.v1';
  static const _ttlMs = 5 * 60 * 1000; // 5 min max age
  final GetStorage _storage;

  BackgroundTransferJobStore({GetStorage? storage})
      : _storage = storage ?? GetStorage();

  void addPendingAccept(BackgroundAcceptJob job) {
    final list = _readRawJobs();
    list.add(job);
    _writeRawJobs(list);
  }

  List<BackgroundAcceptJob> consumePendingAccepts() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final all = _readRawJobs();
    final valid = all.where((job) => (now - job.timestampMs) < _ttlMs).toList();
    _storage.remove(_key);
    return valid;
  }

  bool get hasPending {
    final now = DateTime.now().millisecondsSinceEpoch;
    final all = _readRawJobs();
    return all.any((job) => (now - job.timestampMs) < _ttlMs);
  }

  List<BackgroundAcceptJob> _readRawJobs() {
    final raw = _storage.read<List<dynamic>>(_key);
    if (raw == null) return [];
    return raw
        .map((e) => BackgroundAcceptJob.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  void _writeRawJobs(List<BackgroundAcceptJob> jobs) {
    _storage.write(_key, jobs.map((e) => e.toJson()).toList());
  }
}
