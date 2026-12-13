import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/profile/models/setup_item.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_steps.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_skeleton.dart';
import 'package:zap/shared/services/system/permission/service/nearby_permissions.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/core/widgets/app_app_bar.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/shared/utils/platform_detector.dart';
import 'package:zap/app/routes/app_routes.dart';

class SetupChecklistScreen extends StatefulWidget {
  const SetupChecklistScreen({super.key});

  @override
  State<SetupChecklistScreen> createState() => _SetupChecklistScreenState();
}

class _SetupChecklistScreenState extends State<SetupChecklistScreen>
    with WidgetsBindingObserver {
  final PermissionService _permissions = Zap.find<PermissionService>();
  bool _loading = true;
  bool _storageGranted = false;
  bool _cameraGranted = false;
  bool _notificationsGranted = false;
  NearbyBlocker _nearbyBlocker = NearbyBlocker.none;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final notificationState =
          await _permissions.getNotificationPermissionState();
      final storageGranted = await _permissions.isStoragePermissionGranted();
      final cameraGranted = await _permissions.isCameraPermissionGranted();
      final nearbyBlocker = PlatformDetector.isAndroid
          ? await const NearbyPermissions().check()
          : NearbyBlocker.none;
      final notificationsGranted =
          notificationState == NotificationPermissionState.granted ||
              notificationState == NotificationPermissionState.notRequired;

      if (!mounted) return;
      setState(() {
        _storageGranted = storageGranted;
        _cameraGranted = cameraGranted;
        _notificationsGranted = notificationsGranted;
        _nearbyBlocker = nearbyBlocker;
      });
    } catch (e) {
      Zap.log('SetupChecklist: refresh failed: $e');
    } finally {
      // Never leave the skeleton up if a permission probe throws.
      if (mounted && _loading) setState(() => _loading = false);
    }
  }

  /// Permissions are often changed in system settings; re-check on return.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _fixNearby() async {
    if (_nearbyBlocker == NearbyBlocker.permissionPermanentlyDenied) {
      await _permissions.openSystemSettings();
    } else {
      final blocker = await const NearbyPermissions().request();
      if (blocker == NearbyBlocker.bluetoothOff ||
          blocker == NearbyBlocker.locationOff) {
        AppToast.info(NearbyPermissions.describe(blocker));
      }
    }
    await _refresh();
  }

  List<SetupItem> _buildItems() => [
        SetupItem(
          title: AppCopy.text('uia0c93121'),
          subtitle: AppCopy.text('ui6a53f14d'),
          complete: _storageGranted,
          icon: Icons.folder_open_rounded,
          action: () async {
            await _permissions.requestStoragePermissions();
            await _refresh();
          },
        ),
        if (CapabilityDetector.hasCameraSupport())
          SetupItem(
            title: AppCopy.text('ui1684f7fd'),
            subtitle: AppCopy.text('uibb8748ee'),
            complete: _cameraGranted,
            icon: Icons.qr_code_scanner_rounded,
            action: () async {
              if (PlatformDetector.isWeb) {
                await Zap.toNamed(AppRoutes.scanQr);
              } else {
                await _permissions.requestCameraPermission();
              }
              await _refresh();
            },
          ),
        if (PlatformDetector.isAndroid)
          SetupItem(
            title: AppCopy.text('uiSetupNearbyTitle'),
            subtitle: NearbyPermissions.describe(_nearbyBlocker),
            complete: _nearbyBlocker == NearbyBlocker.none,
            icon: Icons.bluetooth_searching_rounded,
            action: _fixNearby,
          ),
        if (CapabilityDetector.hasNotificationSupport())
          SetupItem(
            title: AppCopy.text('uied8c0511'),
            subtitle: AppCopy.text('ui8693f92b'),
            complete: _notificationsGranted,
            icon: Icons.notifications_active_rounded,
            action: () async {
              await _permissions.requestNotificationPermission();
              await _refresh();
            },
          ),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.backgroundFor(context),
      appBar: AppAppBar(titleText: AppCopy.text('uif629ec3e')),
      body: SafeArea(
        top: false,
        child: AnimatedSwitcher(
          duration: AppMotion.fadeFor(context, AppMotion.normal),
          child: _loading
              ? const Align(
                  alignment: Alignment.topCenter,
                  child: ChecklistSkeleton(),
                )
              : SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.space20,
                    vertical: AppTokens.space16,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: ChecklistSteps(
                        items: _buildItems(),
                        onRefresh: _refresh,
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
