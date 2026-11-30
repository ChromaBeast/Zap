import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;
import 'package:zap/shared/database/connection/web.dart';
import 'package:zap/shared/database/database.dart';

/// Standalone browser smoke entrypoint; uses an isolated database, no Firebase.
/// Build with --target=integration_test/browser_persistence_smoke.dart.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var message = 'FAIL';
  try {
    final database = AppDatabase(
        openConnection(databaseName: 'zap_browser_persistence_smoke'));
    try {
      await database.customStatement('CREATE TABLE IF NOT EXISTS '
          'browser_smoke (id INTEGER PRIMARY KEY, value TEXT NOT NULL)');
      final stage = Uri.base.queryParameters['stage'] ?? 'write';
      const marker = 'zap-browser-persistent-row';
      if (stage == 'write') {
        await database.customStatement(
            'INSERT OR REPLACE INTO browser_smoke (id, value) VALUES (1, ?)',
            [marker]);
        message = 'PASS: database row written; reload with ?stage=read';
      } else {
        final row = await database
            .customSelect('SELECT value FROM browser_smoke WHERE id = 1')
            .getSingle();
        if (row.read<String>('value') != marker) {
          throw StateError('Persisted database marker was lost.');
        }
        message = 'PASS: database row survived browser reload';
        await database.customStatement('DROP TABLE browser_smoke');
      }
    } finally {
      await database.close();
    }
  } catch (error, stack) {
    message = 'FAIL: $error';
    debugPrint('$message\n$stack');
  }
  web.document.body!.setAttribute('data-zap-smoke', message);
  runApp(MaterialApp(home: Scaffold(body: Center(child: Text(message)))));
}
