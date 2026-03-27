import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/theme/theme_controller.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/shared/services/system/onboarding/onboarding_service.dart';
import 'package:unishare_app/shared/services/system/permission/service/permission_service.dart';
import 'package:unishare_app/shared/services/system/shorebird/shorebird_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<FirebaseDatabase>(FirebaseDatabase.instance, permanent: true);

    Get.put(AuthService(), permanent: true);
    if (!Get.isRegistered<ThemeController>()) {
      Get.put(ThemeController(), permanent: true);
    }

    Get.put(OnboardingService(), permanent: true);
    Get.put(PermissionService(), permanent: true);
    Get.put(ShorebirdService(), permanent: true);
  }
}
