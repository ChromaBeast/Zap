import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/bootstrap/zap_app.dart';
import 'package:zap/app/theme/theme_controller.dart';
import 'package:zap/shared/services/firebase/firebase_service_manager.dart';
import 'package:zap/shared/services/system/locale/locale_service.dart';

Future<void> bootstrapZapApp() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  if (!Get.isRegistered<ThemeController>()) {
    Get.put(ThemeController(), permanent: true);
  }
  if (!Get.isRegistered<LocaleService>()) {
    Get.put(LocaleService(), permanent: true);
  }

  final firebaseManager = FirebaseServiceManager();
  final firebaseInitialized = await firebaseManager.initialize();
  if (!firebaseInitialized) {
    Get.log('WARNING: Firebase initialization failed');
  }

  runApp(const ZapApp());
}
