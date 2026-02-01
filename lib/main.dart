import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/bindings/initial_binding.dart';
import 'core/routes/app_pages.dart';
import 'core/services/auth_service.dart';
import 'core/services/device_service.dart';
import 'core/services/webrtc_manager.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/local_share/controllers/local_share_controller.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Initialize global services early
  Get.put(AuthService(), permanent: true);
  Get.put(DeviceService(), permanent: true);
  Get.put(WebRTCManager(), permanent: true);
  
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
      if (controller.user != null) {
        // If we are at the root and logged in, we should ensure Home dependencies are loaded
        // and show the HomeScreen.
        if (!Get.isRegistered<LocalShareController>()) {
          Get.lazyPut(() => LocalShareController());
        }
        return const HomeScreen();
      }
      return const LoginScreen();
    });
  }
}
