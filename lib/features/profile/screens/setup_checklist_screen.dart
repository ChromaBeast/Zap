import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/profile/models/setup_item.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_first_setup_card.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_more_things_card.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_skeleton.dart';
import 'package:zap/shared/services/system/permission/service/nearby_permissions.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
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
          completedSubtitle: AppCopy.text('uiSetupFilesReady'),
          estimatedTime: AppCopy.text('uiSetupNoSetupNeeded'),
          complete: _storageGranted,
          icon: Icons.folder_open_rounded,
          color: AppTokens.signalBlue,
          action: () async {
            await _permissions.requestStoragePermissions();
            await _refresh();
          },
        ),
        if (CapabilityDetector.hasCameraSupport())
          SetupItem(
            title: AppCopy.text('ui1684f7fd'),
            subtitle: AppCopy.text('uibb8748ee'),
            completedSubtitle: PlatformDetector.isWeb
                ? AppCopy.text('uiSetupCameraWeb')
                : AppCopy.text('uiSetupCameraReady'),
            estimatedTime: AppCopy.text('uiSetupTimeSeconds', ['30']),
            complete: _cameraGranted,
            icon: Icons.qr_code_scanner_rounded,
            color: AppTokens.signalPurple,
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
            completedSubtitle: AppCopy.text('uiSetupNearbyReady'),
            estimatedTime: AppCopy.text('uiSetupTimeSeconds', ['20']),
            complete: _nearbyBlocker == NearbyBlocker.none,
            icon: Icons.bluetooth_searching_rounded,
            color: AppTokens.signalBlue,
            action: _fixNearby,
          ),
        if (CapabilityDetector.hasNotificationSupport())
          SetupItem(
            title: AppCopy.text('uied8c0511'),
            subtitle: AppCopy.text('ui8693f92b'),
            completedSubtitle: AppCopy.text('uiSetupNotificationsReady'),
            estimatedTime: AppCopy.text('uiSetupTimeSeconds', ['15']),
            complete: _notificationsGranted,
            icon: Icons.notifications_active_rounded,
            color: AppTokens.signalGreen,
            action: () async {
              await _permissions.requestNotificationPermission();
              await _refresh();
            },
          ),
      ];

  @override
  Widget build(BuildContext context) {
    final items = _buildItems();
    final canvasBg = AppTokens.backgroundFor(context);

    return Scaffold(
      backgroundColor: canvasBg,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: AppMotion.fadeFor(context, AppMotion.normal),
          child: _loading
              ? const Center(child: ChecklistSkeleton())
              : Center(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.space20,
                      vertical: AppTokens.space24,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth >= 768;
                          if (isWide) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: ChecklistFirstSetupCard(
                                    items: items,
                                    onRefresh: _refresh,
                                    onClose: () => Navigator.maybePop(context),
                                  ),
                                ),
                                const SizedBox(width: AppTokens.space24),
                                const Expanded(
                                  child: ChecklistMoreThingsCard(),
                                ),
                              ],
                            );
                          }
                          return Column(
                            children: [
                              ChecklistFirstSetupCard(
                                items: items,
                                onRefresh: _refresh,
                                onClose: () => Navigator.maybePop(context),
                              ),
                              const SizedBox(height: AppTokens.space20),
                              const ChecklistMoreThingsCard(),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
