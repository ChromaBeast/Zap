import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/routes/app_routes.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';

part 'action_buttons_section_chip.dart';

class ActionButtonsSection extends StatelessWidget {
  const ActionButtonsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final hasSignedInUser = Get.find<AuthService>().currentUser != null;

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _ShortcutChip(
          icon: Icons.qr_code_scanner_rounded,
          label: 'Scan QR',
          onTap: () => Get.toNamed(AppRoutes.scanQr),
        ),
        _ShortcutChip(
          icon: Icons.people_alt_rounded,
          label: 'Friends',
          onTap: () async {
            final controller = Get.find<RemoteShareController>();
            final picked =
                await controller.pickFilesForSend(replaceSelection: true);
            if (!picked) return;
            await controller.showFriendSelectionDialog();
          },
        ),
        if (hasSignedInUser)
          _ShortcutChip(
            icon: Icons.more_horiz_rounded,
            label: 'All Targets',
            onTap: () => Get.find<RemoteShareController>().beginUnifiedSendFlow(),
          ),
      ],
    );
  }
}
