import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:get/get.dart';

import 'package:unishare_app/core/bindings/initial_binding.dart';
import 'package:unishare_app/core/routes/app_pages.dart';
import 'package:unishare_app/core/services/auth/auth_service.dart';
import 'package:unishare_app/core/services/device/device_service.dart';
import 'package:unishare_app/core/services/firebase/firebase_service_manager.dart';
import 'package:unishare_app/core/services/webrtc/webrtc_manager.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/widgets/auth/auth_wrapper.dart';
import 'package:unishare_app/features/main/controllers/main_controller.dart';
import 'package:unishare_app/core/services/friends/friends_service.dart';
import 'package:unishare_app/features/friends/controllers/friends_controller.dart';
import 'package:unishare_app/features/history/controllers/history_controller.dart';
import 'package:unishare_app/core/services/notification/notification_service.dart';
import 'package:unishare_app/core/services/permission/service/permission_service.dart';
import 'package:unishare_app/core/services/history/history_service.dart';
import 'package:unishare_app/core/services/share/share_service.dart';
import 'package:unishare_app/core/services/qr/qr_module_manager.dart';
import 'package:unishare_app/core/services/transfer/session/transfer_session_service.dart';
import 'package:unishare_app/core/services/transfer/telemetry/transfer_log_file_service.dart';
import 'package:unishare_app/core/services/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:get_storage/get_storage.dart';
import 'package:unishare_app/core/theme/theme_controller.dart';
import 'package:unishare_app/core/services/shorebird/shorebird_service.dart';

void main() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();

  // Initialize Firebase with platform-specific configuration
  final firebaseManager = FirebaseServiceManager();
  final firebaseInitialized = await firebaseManager.initialize();

  if (!firebaseInitialized) {
    Get.log(
        'WARNING: Firebase initialization failed - app may not function correctly');
  }

  // Register Firebase Database instance AFTER Firebase is initialized
  Get.put<FirebaseDatabase>(FirebaseDatabase.instance, permanent: true);

  // Initialize global services early
  Get.put(AuthService(), permanent: true);
  Get.put(WebRTCManager(), permanent: true);
  Get.put(TransferSessionService(), permanent: true);
  await Get.putAsync(() => TransferLogFileService().init(), permanent: true);
  Get.put(TransferTelemetryService(), permanent: true);
  Get.put(DeviceService(), permanent: true);
  Get.put(PermissionService(), permanent: true);
  Get.put(QRModuleManager(), permanent: true);
  // Theme controller — must be permanent so the root widget always finds it
  Get.put(ThemeController(), permanent: true);
  // Async init for database
  await Get.putAsync(() => HistoryService().init(), permanent: true);

  // Shorebird updater
  Get.put(ShorebirdService(), permanent: true);

  Get.put(NotificationService(), permanent: true).init().catchError((e) {
    Get.log('NotificationService init error: $e');
    return Get.find<NotificationService>();
  });

  // Initialize ShareService
  Get.put(ShareService(), permanent: true);

  // Tab controllers — permanent so GetX never auto-disposes on tab switch.
  // Registered here because AuthWrapper renders MainScreen as a widget
  // (not via Get.toNamed), so HomeBinding never fires.
  Get.put<MainController>(MainController(), permanent: true);
  Get.put<FriendsService>(FriendsService(), permanent: true);
  Get.put<FriendsController>(FriendsController(), permanent: true);
  Get.put<HistoryController>(HistoryController(), permanent: true);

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

