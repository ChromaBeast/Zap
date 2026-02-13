// Mock generation configuration for UniShare testing suite
// Run: flutter pub run build_runner build --delete-conflicting-outputs
// to generate mock implementations

import 'package:mockito/annotations.dart';
import 'package:unishare_app/core/services/auth_service.dart';
import 'package:unishare_app/core/services/device_service.dart';
import 'package:unishare_app/core/services/webrtc_manager.dart';
import 'package:unishare_app/core/services/webrtc_signaling_service.dart';
import 'package:unishare_app/core/services/file_picker_service.dart';
import 'package:unishare_app/core/services/permission_service.dart';
import 'package:unishare_app/core/services/history_service.dart';
import 'package:unishare_app/core/services/notification_service.dart';
import 'package:unishare_app/core/services/share_service.dart';
import 'package:unishare_app/core/services/friends_service.dart';
import 'package:unishare_app/core/services/transfer_request_service.dart';

// Generate mocks for all app services
@GenerateMocks([
  AuthService,
  DeviceService,
  WebRTCManager,
  WebRTCSignalingService,
  FilePickerService,
  PermissionService,
  HistoryService,
  NotificationService,
  ShareService,
  FriendsService,
  TransferRequestService,
])
void main() {}
