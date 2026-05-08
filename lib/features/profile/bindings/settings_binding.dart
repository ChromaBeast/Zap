import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/bindings/authenticated_session_binding.dart';

class SettingsBinding extends AppModule {
  @override
  void dependencies() {
    AuthenticatedSessionBinding().dependencies();
  }
}
