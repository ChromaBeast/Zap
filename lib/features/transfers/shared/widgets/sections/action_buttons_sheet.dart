import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/widgets/sections/action_option_tile.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';

part 'action_buttons_sheet_recovery.dart';

Future<void> showSendOptionsSheet(RemoteShareWorkflow controller) {
  final theme = Zap.theme;
  return Zap.bottomSheet(
    Container(
      decoration: BoxDecoration(
        color: theme.bottomSheetTheme.backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: theme.dividerColor.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              AppCopy.text('ui34f48578'),
              style: Zap.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppCopy.text('uib7833b1d'),
              style: Zap.textTheme.bodyMedium?.copyWith(
                color: Zap.theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 20),
            ActionOptionTile(
              icon: LucideIcons.monitor_smartphone,
              title: AppCopy.text('ui17b9f9c'),
              subtitle: AppCopy.text('ui3dd0a1d9'),
              onTap: () async {
                Zap.back();
                final picked = await controller.pickFilesForSend(
                  replaceSelection: true,
                  allowRecentSuggestions: false,
                );
                if (!picked || controller.selectedFiles.isEmpty) return;
                await controller.showDeviceSelectionDialog();
              },
            ),
            const SizedBox(height: 12),
            ActionOptionTile(
              icon: LucideIcons.scan_line,
              title: AppCopy.text('ui334aaf1b'),
              subtitle: AppCopy.text('uie13c6bd0'),
              onTap: () async {
                Zap.back();
                Zap.toNamed(AppRoutes.scanQr);
              },
            ),
            const SizedBox(height: 12),
            ActionOptionTile(
              icon: LucideIcons.users,
              title: AppCopy.text('ui63cc7b7a'),
              subtitle: AppCopy.text('uic0a8e29e'),
              onTap: () async {
                Zap.back();
                final picked = await controller.pickFilesForSend(
                  replaceSelection: true,
                  allowRecentSuggestions: false,
                );
                if (!picked || controller.selectedFiles.isEmpty) return;
                await controller.showFriendSelectionDialog();
              },
            ),
          ],
        ),
      ),
    ),
    isScrollControlled: true,
  );
}

Future<void> showReceiveOptionsSheet(OfflineNearbyService discovery) {
  final theme = Zap.theme;
  return Zap.bottomSheet(
    Container(
      decoration: BoxDecoration(
        color: theme.bottomSheetTheme.backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: theme.dividerColor.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              AppCopy.text('ui13badd69'),
              style: Zap.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppCopy.text('ui5ba40b6c'),
              style: Zap.textTheme.bodyMedium?.copyWith(
                color: Zap.theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 20),
            ActionOptionTile(
              icon: LucideIcons.qr_code,
              title: AppCopy.text('ui31c91431'),
              subtitle: AppCopy.text('ui2fce5efe'),
              onTap: () {
                Zap.back();
                Zap.toNamed(AppRoutes.showQr);
              },
            ),
            const SizedBox(height: 12),
            _NearbyReceiveRecoveryCard(discovery: discovery),
          ],
        ),
      ),
    ),
    isScrollControlled: true,
  );
}
