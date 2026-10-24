import 'package:zap/l10n/app_copy.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';

/// The tappable online-status row under the home greeting.
///
/// Bound to [DeviceService.shareOnlineStatus], which gates the public
/// `presence/{uid}/{deviceId}` node friends read. Going hidden asks for
/// confirmation first, because friends then see this account as offline.
class HomeHeaderVisibility extends StatelessWidget {
  const HomeHeaderVisibility({super.key});

  Future<void> _handleTap(BuildContext context, bool isVisible) async {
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

  Future<void> _apply(bool value) async {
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

  @override
  Widget build(BuildContext context) {
    final device = Zap.maybeFind<DeviceService>(logOnFailure: false);
    if (device == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final mutedText = AppTokens.mutedTextFor(context);

    return AppSignalBuilder(() {
      final isVisible = device.shareOnlineStatus.value;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _handleTap(context, isVisible),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: isVisible
                    ? AppTokens.signalGreen
                    : mutedText.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
                child: Text(
              isVisible
                  ? AppCopy.text('uicb7a044f')
                  : AppCopy.text('uidbaec539'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: isVisible ? mutedText : AppTokens.signalBlue,
                fontWeight: FontWeight.w500,
              ),
            )),
            if (!isVisible) ...[
              const SizedBox(width: 3),
              Icon(
                LucideIcons.chevron_right,
                size: 13,
                color: AppTokens.signalBlue.withValues(alpha: 0.7),
              ),
            ],
          ],
        ),
      );
    });
  }
}
