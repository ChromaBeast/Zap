import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/bootstrap/zap_app.dart';
import 'package:zap/shared/services/firebase/firebase_service_manager.dart';
import 'package:zap/shared/state/app_runtime.dart';

Future<void> bootstrapZapApp() async {
  final startupStopwatch = Stopwatch()..start();
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();

  final firebaseManager = FirebaseServiceManager();
  final firebaseInitialized = await firebaseManager.initialize();
  if (!firebaseInitialized) {
    debugPrint('WARNING: Firebase initialization failed');
  }

  startupStopwatch.stop();
  Zap.log(
    'Startup: pre-run initialization completed in '
    '${startupStopwatch.elapsedMilliseconds}ms',
  );

  runApp(
    const ProviderScope(
      child: ZapApp(),
    ),
  );
}
