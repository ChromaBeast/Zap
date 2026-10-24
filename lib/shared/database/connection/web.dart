import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

DatabaseConnection openConnection({String databaseName = 'zap_db'}) {
  return DatabaseConnection.delayed(Future(() async {
    // Resolve against Flutter's <base>, including when a deep link is opened.
    final base = Uri.parse(web.document.baseURI);
    final result = await WasmDatabase.open(
      databaseName: databaseName,
      sqlite3Uri: base.resolve('sqlite3.wasm'),
      driftWorkerUri: base.resolve('drift_worker.dart.js'),
    );
    debugPrint('Browser database storage: ${result.chosenImplementation.name}');
    if (result.chosenImplementation == WasmStorageImplementation.inMemory) {
      debugPrint('Browser database persistence unavailable. Data will be lost '
          'when this tab closes. Missing features: ${result.missingFeatures}');
    }
    return result.resolvedExecutor;
  }));
}
