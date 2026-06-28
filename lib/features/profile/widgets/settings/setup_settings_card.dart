import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/state/app_runtime.dart';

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
    final notificationState = await _permissions.getNotificationPermissionState();
    final storageGranted = await _isStorageGranted();
    final cameraGranted = (await Permission.camera.status).isGranted;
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

  Future<bool> _isStorageGranted() async {
    final photos = await Permission.photos.status;
    final storage = await Permission.storage.status;
    final videos = await Permission.videos.status;
    final audio = await Permission.audio.status;
    return photos.isGranted || storage.isGranted || videos.isGranted || audio.isGranted;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AppGlassCard(
      blur: 20,
      opacity: isDark ? 0.45 : 0.65,
      padding: EdgeInsets.zero,
      child: AppSettingsTile(
        icon: Icons.checklist_rounded,
        title: 'Run Setup Checklist',
        subtitle: 'Configure permissions and options',
        trailing: AppProgressRing(
          value: _completion,
          size: 20,
          color: _completion == 1.0 ? AppTokens.signalGreen : AppTokens.signalBlue,
        ),
        onTap: () async {
          await context.push(AppRoutes.setupChecklist);
          _checkProgress();
        },
      ),
    );
  }
}
