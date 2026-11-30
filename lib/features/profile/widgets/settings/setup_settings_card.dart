import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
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
  static const _totalSteps = 5;
  int _completeSteps = 0;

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
        _completeSteps = complete;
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
        // A static count reads as status; a tiny partial ring looked like a
        // spinner that never stopped and had no accessible name.
        trailing: Semantics(
          label: AppCopy.text(
              'ui917dae9', [_completeSteps.toString(), _totalSteps.toString()]),
          excludeSemantics: true,
          child: _completeSteps >= _totalSteps
              ? Icon(Icons.check_circle_rounded,
                  size: 20, color: AppTokens.successFor(context))
              : Text(
                  '$_completeSteps/$_totalSteps',
                  style: AppTokens.label.copyWith(
                    color: AppTokens.mutedTextFor(context),
                  ),
                ),
        ),
        onTap: () async {
          await context.push(AppRoutes.setupChecklist);
          _checkProgress();
        },
      ),
    );
  }
}
