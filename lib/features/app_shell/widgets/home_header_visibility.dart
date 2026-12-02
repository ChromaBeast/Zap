import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';

/// Online-status toggle behind the home avatar menu.
///
/// Bound to [DeviceService.shareOnlineStatus], which gates the public
/// `presence/{uid}/{deviceId}` node friends read. Going hidden asks for
/// confirmation first, because friends then see this account as offline.
abstract final class HomeHeaderVisibility {
  static Future<void> toggle(BuildContext context, bool isVisible) async {
    if (!isVisible) {
      await _apply(true);
      return;
    }
    await AppConfirmSheet.show<void>(
      context: context,
      title: AppCopy.text('ui9cb97ca5'),
      body: AppCopy.text('ui48363871'),
      confirmLabel: AppCopy.text('ui9cb97ca5'),
      onConfirm: () => unawaited(_apply(false)),
    );
  }

  static Future<void> _apply(bool value) async {
    final friends = Zap.maybeFind<FriendsService>(logOnFailure: false);
    if (friends == null) {
      // No signed-in friends session yet — still honour the local preference.
      await Zap.maybeFind<DeviceService>()?.setShareOnlineStatus(value);
      return;
    }
    try {
      await friends.setOnlineStatusSharing(value);
    } catch (e) {
      Zap.log('HomeHeaderVisibility: setOnlineStatusSharing failed => $e');
      AppToast.error(
        AppCopy.text('ui24d8dcdf'),
        detail: AppCopy.text('ui48ef35cc'),
      );
    }
  }
}
