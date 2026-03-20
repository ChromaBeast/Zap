import 'dart:async';
import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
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
import 'package:unishare_app/firebase_options.dart';

part 'service/notification_service_init.dart';
part 'service/notification_service_token.dart';
part 'service/notification_service_display.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (kIsWeb) return;

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final localNotifications = FlutterLocalNotificationsPlugin();
  const initializationSettings = InitializationSettings(
    android: AndroidInitializationSettings('ic_unishare_notification'),
    iOS: DarwinInitializationSettings(),
  );
  await localNotifications.initialize(settings: initializationSettings);

  final payload = NotificationPayload.tryParse(message.data);
  final isTransferRequest = payload is TransferRequestNotificationPayload;
  final title = message.notification?.title ??
      (isTransferRequest ? payload.senderName : 'UniShare');
  final body = message.notification?.body ??
      (isTransferRequest
          ? '${payload.filename} is ready to receive'
          : 'Open UniShare to view this update');

  final androidDetails = AndroidNotificationDetails(
    'unishare_transfers',
    'File Transfers',
    channelDescription: 'Notifications for incoming file transfers',
    importance: Importance.max,
    priority: Priority.high,
    onlyAlertOnce: true,
    showWhen: true,
    actions: isTransferRequest
        ? <AndroidNotificationAction>[
            const AndroidNotificationAction(
              NotificationService.acceptTransferActionId,
              'Accept',
              showsUserInterface: true,
              cancelNotification: true,
            ),
            const AndroidNotificationAction(
              NotificationService.declineTransferActionId,
              'Decline',
              showsUserInterface: true,
              cancelNotification: true,
            ),
          ]
        : null,
  );

  final platformDetails = NotificationDetails(
    android: androidDetails,
    iOS: isTransferRequest
        ? const DarwinNotificationDetails(
            categoryIdentifier: NotificationService.transferRequestCategoryId,
          )
        : null,
  );

  final idSource = payload is TransferRequestNotificationPayload &&
          payload.requestId != null &&
          payload.requestId!.trim().isNotEmpty
      ? payload.requestId!
      : (message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString());
  final notificationId = idSource.hashCode & 0x7fffffff;

  await localNotifications.show(
    id: notificationId,
    title: title,
    body: body,
    notificationDetails: platformDetails,
    payload: jsonEncode(message.data),
  );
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
  final Map<String, DateTime> _suppressedTransferRequestUi =
      <String, DateTime>{};

  static NotificationService get to => Get.find<NotificationService>();

  /// Cleanup method to be called on logout
  void cleanup() {
    _cachedToken = null;
    _notificationIdsByKey.clear();
    _pendingTransferRequestKeys.clear();
    Get.log('NotificationService: Cleaned up');
  }
}
