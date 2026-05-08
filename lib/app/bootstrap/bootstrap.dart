import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/bootstrap/zap_app.dart';
import 'package:zap/shared/services/firebase/firebase_service_manager.dart';

Future<void> bootstrapZapApp() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();

  final firebaseManager = FirebaseServiceManager();
  final firebaseInitialized = await firebaseManager.initialize();
  if (!firebaseInitialized) {
    debugPrint('WARNING: Firebase initialization failed');
  }

  runApp(
    const ProviderScope(
      child: ZapApp(),
    ),
  );
}
