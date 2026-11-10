import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/state/zap.dart';

class SetupSettingsCard extends StatefulWidget {
  const SetupSettingsCard({super.key});

  @override
  State<SetupSettingsCard> createState() => _SetupSettingsCardState();
}

class _SetupSettingsCardState extends State<SetupSettingsCard> {
  final PermissionService _permissions = Zap.find<PermissionService>();
  double _completion = 0.0;

  @override
  void initState() {
    super.initState();
    _checkProgress();
  }

  Future<void> _checkProgress() async {
    final notificationState =
        await _permissions.getNotificationPermissionState();
    final storageGranted = await _permissions.isStoragePermissionGranted();
    final cameraGranted = await _permissions.isCameraPermissionGranted();
    final locationGranted = await _permissions.isLocationPermissionGranted();
    final notificationsGranted =
        notificationState == NotificationPermissionState.granted ||
            notificationState == NotificationPermissionState.notRequired;
    final webrtcReady = Zap.isRegistered<WebRTCManager>();

    int complete = 0;
    if (storageGranted) complete++;
    if (cameraGranted) complete++;
    if (locationGranted) complete++;
    if (notificationsGranted) complete++;
    if (webrtcReady) complete++;

    if (mounted) {
      setState(() {
        _completion = complete / 5.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space4),
      child: AppSettingsTile(
        icon: Icons.checklist_rounded,
        title: AppCopy.text('ui65f50b6b'),
        subtitle: AppCopy.text('uia2e83a6c'),
        trailing: AppProgressRing(
          value: _completion,
          size: 20,
          color: _completion == 1.0
              ? AppTokens.successFor(context)
              : AppTokens.accentFor(context),
        ),
        onTap: () async {
          await context.push(AppRoutes.setupChecklist);
          _checkProgress();
        },
      ),
    );
  }
}
