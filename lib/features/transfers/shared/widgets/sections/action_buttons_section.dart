import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';

part 'action_buttons_section_chip.dart';

class ActionButtonsSection extends StatelessWidget {
  const ActionButtonsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _PrimaryShortcutChip(
          icon: Icons.upload_file_rounded,
          label: 'Send Files',
          onTap: () => AppResources.find<RemoteShareWorkflow>().beginUnifiedSendFlow(),
        ),
        _ShortcutChip(
          icon: Icons.qr_code_scanner_rounded,
          label: 'Scan QR',
          onTap: () => AppResources.toNamed(AppRoutes.scanQr),
        ),
        _ShortcutChip(
          icon: Icons.people_alt_rounded,
          label: 'Friends',
          onTap: () async {
            final controller = AppResources.find<RemoteShareWorkflow>();
            final picked = await controller.pickFilesForSend(
              replaceSelection: true,
              allowRecentSuggestions: false,
            );
            if (!picked) return;
            await controller.showFriendSelectionDialog();
          },
        ),
      ],
    );
  }
}

class _PrimaryShortcutChip extends StatelessWidget {
  const _PrimaryShortcutChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: FilledButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: Theme.of(context)
              .textTheme
              .labelLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
