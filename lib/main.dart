import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:get/get.dart';

import 'package:unishare_app/core/bindings/initial_binding.dart';
import 'package:unishare_app/core/routes/app_pages.dart';
import 'package:unishare_app/core/services/auth_service.dart';
import 'package:unishare_app/core/services/device_service.dart';
import 'package:unishare_app/core/services/firebase_service_manager.dart';
import 'package:unishare_app/core/services/webrtc_manager.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/features/auth/screens/login_screen.dart';
import 'package:unishare_app/features/home/screens/home_screen.dart';
import 'package:unishare_app/core/services/notification_service.dart';
import 'package:unishare_app/core/services/permission_service.dart';
import 'package:unishare_app/core/services/history_service.dart';
import 'package:unishare_app/core/widgets/app_loading.dart';
import 'package:unishare_app/core/services/share_service.dart';
import 'package:unishare_app/core/services/qr_module_manager.dart';

void main() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase with platform-specific configuration
  final firebaseManager = FirebaseServiceManager();
  final firebaseInitialized = await firebaseManager.initialize();
  
  if (!firebaseInitialized) {
    Get.log('WARNING: Firebase initialization failed - app may not function correctly');
  }

  // Register Firebase Database instance AFTER Firebase is initialized
  Get.put<FirebaseDatabase>(FirebaseDatabase.instance, permanent: true);
  
  
  // Initialize global services early
  Get.put(AuthService(), permanent: true);
  Get.put(WebRTCManager(), permanent: true);
  Get.put(DeviceService(), permanent: true);
  Get.put(PermissionService(), permanent: true);
  Get.put(QRModuleManager(), permanent: true);
  // Async init for database
  await Get.putAsync(() => HistoryService().init(), permanent: true);
  
  Get.put(NotificationService(), permanent: true).init().catchError((e) {
    Get.log('NotificationService init error: $e');
    return Get.find<NotificationService>();
  });
  
  // Initialize ShareService
  Get.put(ShareService(), permanent: true);
  
  runApp(const UniShareApp());
}

class UniShareApp extends StatelessWidget {
  final Bindings? initialBinding;

  const UniShareApp({super.key, this.initialBinding});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'UniShare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialBinding: initialBinding ?? InitialBinding(),
      getPages: AppPages.routes,
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends GetView<AuthService> {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!controller.isReady) {
        return const AppLoading(
            isFullScreen: true, message: 'Starting UniShare...');
      }
      
      if (controller.user != null) {
        return const HomeScreen();
      }
      return const LoginScreen();
    });
  }
}
