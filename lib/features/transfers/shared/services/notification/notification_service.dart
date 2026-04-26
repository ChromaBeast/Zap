import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/routes/app_shell_navigation.dart';
import 'package:zap/features/app_shell/controllers/main_controller.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/utils/asset_directory.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_payload.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/incoming_transfer_workflow_service.dart';
import 'package:zap/firebase_options.dart';

part 'service/notification_service_init.dart';
part 'service/notification_service_token.dart';
part 'service/notification_service_display.dart';
part 'service/notification_service_display_models_base.dart';
part 'service/notification_service_display_models.dart';
part 'service/notification_service_transfer_notifications.dart';
part 'service/notification_service_transfer_animation.dart';
part 'service/notification_service_live_updates.dart';
part 'service/notification_service_transfer_request_actions.dart';
part 'service/notification_service_transfer_action_service.dart';
part 'service/notification_service_message_data.dart';
part 'service/notification_service_icon_factory.dart';
part 'service/notification_service_permissions.dart';
part 'service/notification_service_preferences_models.dart';
part 'service/notification_service_preferences.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (kIsWeb) return;

  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final localNotifications = FlutterLocalNotificationsPlugin();
  const initializationSettings = InitializationSettings(
    android: AndroidInitializationSettings('ic_zap_notification'),
    iOS: DarwinInitializationSettings(),
  );
  await localNotifications.initialize(settings: initializationSettings);

  final payload = NotificationPayload.tryParse(message.data);
  final preferences = _readNotificationPreferencesSafely();
  if (!_shouldDisplayNotificationPayload(payload, preferences)) {
    return;
  }
  final isTransferRequest = payload is TransferRequestNotificationPayload;
  final resolvedNotification = _resolveNotificationPresentation(
    message: message,
    payload: payload,
  );

  final androidDetails = isTransferRequest
      ? await _buildTransferRequestAndroidDetails(includeActions: true)
      : await _buildDefaultAndroidMessageDetails();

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
    title: resolvedNotification.title,
    body: resolvedNotification.body,
    notificationDetails: platformDetails,
    payload: jsonEncode(message.data),
  );
}

@pragma('vm:entry-point')
Future<void> _notificationBackgroundTapHandler(
  NotificationResponse details,
) async {
  if (kIsWeb) return;
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await _handleNotificationBackgroundAction(details);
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
  final Map<String, DateTime> _recentTransferRequestPayloads =
      <String, DateTime>{};
  final Map<String, _TransferNotificationState> _transferNotificationsById =
      <String, _TransferNotificationState>{};
  final Map<String, Timer> _transferNotificationAnimationTimers =
      <String, Timer>{};
  _LiveUpdateCapability _liveUpdateCapability = _LiveUpdateCapability.unknown;

  static NotificationService get to => Get.find<NotificationService>();

  NotificationService({GetStorage? storage})
      : _storage = storage ?? GetStorage();

  final GetStorage _storage;

  void _disposeTransferNotificationAnimations() {
    for (final timer in _transferNotificationAnimationTimers.values) {
      timer.cancel();
    }
    _transferNotificationAnimationTimers.clear();
  }

  /// Cleanup method to be called on logout
  void cleanup() {
    _cachedToken = null;
    _notificationIdsByKey.clear();
    _pendingTransferRequestKeys.clear();
    _suppressedTransferRequestUi.clear();
    _recentTransferRequestPayloads.clear();
    _disposeTransferNotificationAnimations();
    _transferNotificationsById.clear();
    _liveUpdateCapability = _LiveUpdateCapability.unknown;
    Get.log('NotificationService: Cleaned up');
  }

  @override
  void onClose() {
    _disposeTransferNotificationAnimations();
    _transferNotificationsById.clear();
    super.onClose();
  }
}
