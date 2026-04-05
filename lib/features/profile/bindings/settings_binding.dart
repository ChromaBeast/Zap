import 'package:get/get.dart';
import 'package:unishare_app/app/bindings/authenticated_session_binding.dart';

class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    AuthenticatedSessionBinding().dependencies();
  }
}
