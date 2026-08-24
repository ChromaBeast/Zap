// No-op variant compiled where dart:io is unavailable (web) and used by
// desktop_error_log_service.dart's conditional import.

Future<void> ensureInitialized() async {}

void recordUncaught(Object error, StackTrace stackTrace) {}
