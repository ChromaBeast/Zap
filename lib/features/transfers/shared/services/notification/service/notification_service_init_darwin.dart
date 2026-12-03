part of '../notification_service.dart';

/// Action titles are fixed when categories register, i.e. in the language
/// active at launch.
DarwinInitializationSettings _buildDarwinInitializationSettings() {
  return DarwinInitializationSettings(
    notificationCategories: <DarwinNotificationCategory>[
      DarwinNotificationCategory(
        NotificationService.transferRequestCategoryId,
        actions: <DarwinNotificationAction>[
          DarwinNotificationAction.plain(
            NotificationService.acceptTransferActionId,
            AppCopy.text('ui50b26149'),
            options: <DarwinNotificationActionOption>{
              DarwinNotificationActionOption.foreground,
            },
          ),
          DarwinNotificationAction.plain(
            NotificationService.declineTransferActionId,
            AppCopy.text('ui58eaef39'),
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
            AppCopy.text('ui35afca3b'),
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
            AppCopy.text('ui79d04770'),
            options: <DarwinNotificationActionOption>{
              DarwinNotificationActionOption.foreground,
            },
          ),
        ],
      ),
    ],
  );
}
