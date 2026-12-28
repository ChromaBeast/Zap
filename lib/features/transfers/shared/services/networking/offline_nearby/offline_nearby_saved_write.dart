import 'package:get_storage/get_storage.dart';

/// Writes [value] and waits until it reached the storage file.
///
/// Awaiting [GetStorage.write] alone does not wait: it only schedules the
/// file write. By the time it returns that write is queued, so an empty job
/// behind it finishes once the file is written. Throws a TimeoutException
/// when storage does not get there.
Future<void> writeAndWaitForStorage(
  GetStorage storage,
  String key,
  Object value,
) async {
  await storage.write(key, value);
  await storage.queue.add<void>(() {}).timeout(const Duration(seconds: 5));
}
