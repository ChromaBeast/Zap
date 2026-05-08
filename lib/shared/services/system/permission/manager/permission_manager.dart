import 'package:device_info_plus/device_info_plus.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/shared/utils/platform_detector.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

part 'permission_manager_camera.dart';
part 'permission_manager_storage.dart';
part 'permission_manager_notifications.dart';
part 'permission_manager_ui.dart';

/// Permission Manager handles runtime permission requests appropriately
/// for each platform with graceful handling of denials and platform-specific
/// API level considerations.
///
/// Requirements: 4.4, 7.1, 7.2, 7.3, 7.4, 7.5
class PermissionManager extends AppResource {
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
}
