import 'dart:async';
import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:get/get.dart';
import 'package:unishare_app/core/routes/app_routes.dart';
import 'package:unishare_app/core/services/auth/auth_service.dart';
import 'package:unishare_app/core/services/device/device_service.dart';
import 'package:unishare_app/core/services/notification/notification_payload.dart';
import 'package:unishare_app/core/widgets/feedback/app_toast.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:unishare_app/features/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/core/services/transfer/requests/transfer_request_service.dart';
import 'package:unishare_app/core/services/transfer/progress/transfer_progress_service.dart';

part 'service/notification_service_init.dart';
part 'service/notification_service_token.dart';
part 'service/notification_service_display.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Handle background message
  Get.log('Handling a background message: ${message.messageId}');
}

class NotificationService extends GetxService {
  static const String acceptTransferActionId = 'accept_transfer_request';
  static const String declineTransferActionId = 'decline_transfer_request';
  static const String transferRequestCategoryId = 'transfer_request_actions';

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// Cached token to prevent redundant database writes
  String? _cachedToken;
  final Map<String, int> _notificationIdsByKey = {};
  final Set<String> _pendingTransferRequestKeys = <String>{};

  static NotificationService get to => Get.find<NotificationService>();

  /// Cleanup method to be called on logout
  void cleanup() {
    _cachedToken = null;
    _notificationIdsByKey.clear();
    _pendingTransferRequestKeys.clear();
    Get.log('NotificationService: Cleaned up');
  }
}
