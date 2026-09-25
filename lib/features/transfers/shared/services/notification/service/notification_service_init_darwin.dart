part of '../notification_service.dart';

DarwinInitializationSettings _buildDarwinInitializationSettings() {
  return DarwinInitializationSettings(
    notificationCategories: <DarwinNotificationCategory>[
      DarwinNotificationCategory(
        NotificationService.transferRequestCategoryId,
        actions: <DarwinNotificationAction>[
          DarwinNotificationAction.plain(
            NotificationService.acceptTransferActionId,
            'Accept',
            options: <DarwinNotificationActionOption>{
              DarwinNotificationActionOption.foreground,
            },
          ),
          DarwinNotificationAction.plain(
            NotificationService.declineTransferActionId,
            'Decline',
            options: <DarwinNotificationActionOption>{
              DarwinNotificationActionOption.foreground,
              DarwinNotificationActionOption.destructive,
            },
          ),
        ],
      ),
      DarwinNotificationCategory(
        NotificationService.transferActivityCategoryId,
        actions: <DarwinNotificationAction>[
          DarwinNotificationAction.plain(
            NotificationService.cancelTransferActionId,
            'Cancel',
            options: <DarwinNotificationActionOption>{
              DarwinNotificationActionOption.destructive,
            },
          ),
        ],
      ),
      DarwinNotificationCategory(
        NotificationService.transferCompletedCategoryId,
        actions: <DarwinNotificationAction>[
          DarwinNotificationAction.plain(
            NotificationService.openFileActionId,
            'Open',
            options: <DarwinNotificationActionOption>{
              DarwinNotificationActionOption.foreground,
            },
          ),
        ],
      ),
    ],
  );
}
