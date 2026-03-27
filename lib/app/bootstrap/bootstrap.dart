import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:unishare_app/app/bootstrap/unishare_app.dart';
import 'package:unishare_app/app/theme/theme_controller.dart';
import 'package:unishare_app/shared/services/firebase/firebase_service_manager.dart';

Future<void> bootstrapUniShareApp() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  if (!Get.isRegistered<ThemeController>()) {
    Get.put(ThemeController(), permanent: true);
  }

  final firebaseManager = FirebaseServiceManager();
  final firebaseInitialized = await firebaseManager.initialize();
  if (!firebaseInitialized) {
    Get.log('WARNING: Firebase initialization failed');
  }

  runApp(const UniShareApp());
}
