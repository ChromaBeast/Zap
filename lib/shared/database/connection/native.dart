import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

const _fileName = 'db.sqlite';

DatabaseConnection openConnection() {
  return DatabaseConnection(
    LazyDatabase(() async {
      final file = await databaseFile();
      return NativeDatabase.createInBackground(file);
    }),
  );
}

/// On desktop the documents folder is the user's own Documents, where the
/// database is visible and gets synced or backed up. Keep it in the app's
/// support folder there, moving an existing one across once.
Future<File> databaseFile({
  bool? isDesktop,
  Future<Directory> Function()? supportDirectory,
  Future<Directory> Function()? documentsDirectory,
}) async {
  final documents =
      await (documentsDirectory ?? getApplicationDocumentsDirectory)();
  final desktop =
      isDesktop ?? (Platform.isWindows || Platform.isLinux || Platform.isMacOS);
  if (!desktop) return File(p.join(documents.path, _fileName));

  final support = await (supportDirectory ?? getApplicationSupportDirectory)();
  final target = File(p.join(support.path, _fileName));
  final legacy = File(p.join(documents.path, _fileName));
  if (!target.existsSync() && legacy.existsSync()) {
    await support.create(recursive: true);
    for (final suffix in const ['', '-wal', '-shm']) {
      final from = File('${legacy.path}$suffix');
      if (from.existsSync()) await _move(from, '${target.path}$suffix');
    }
  }
  return target;
}

Future<void> _move(File from, String to) async {
  try {
    await from.rename(to);
  } on FileSystemException {
    // A rename cannot cross drives; copy, then remove the old file.
    await from.copy(to);
    await from.delete();
  }
}
