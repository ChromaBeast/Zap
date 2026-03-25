import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:unishare_app/core/bindings/initial_binding.dart';
import 'package:unishare_app/core/routes/app_pages.dart';
import 'package:unishare_app/core/services/firebase/firebase_service_manager.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/theme/theme_controller.dart';
import 'package:unishare_app/core/widgets/auth/auth_wrapper.dart';

void main() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();

  final firebaseManager = FirebaseServiceManager();
  final firebaseInitialized = await firebaseManager.initialize();
  if (!firebaseInitialized) {
    Get.log('WARNING: Firebase initialization failed');
  }

  runApp(const UniShareApp());
}

class UniShareApp extends StatelessWidget {
  final Bindings? initialBinding;

  const UniShareApp({super.key, this.initialBinding});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (theme) => GetMaterialApp(
        title: 'UniShare',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: theme.mode,
        initialBinding: initialBinding ?? InitialBinding(),
        getPages: AppPages.routes,
        home: const AuthWrapper(),
      ),
    );
  }
}
