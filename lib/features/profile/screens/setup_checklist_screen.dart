import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/models/setup_item.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_first_setup_card.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_more_things_card.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_skeleton.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/state/zap.dart';

class SetupChecklistScreen extends StatefulWidget {
  const SetupChecklistScreen({super.key});

  @override
  State<SetupChecklistScreen> createState() => _SetupChecklistScreenState();
}

class _SetupChecklistScreenState extends State<SetupChecklistScreen> {
  final PermissionService _permissions = Zap.find<PermissionService>();
  bool _loading = true;
  bool _storageGranted = false;
  bool _cameraGranted = false;
  bool _locationGranted = false;
  bool _notificationsGranted = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final notificationState =
        await _permissions.getNotificationPermissionState();
    final storageGranted = await _permissions.isStoragePermissionGranted();
    final cameraGranted = await _permissions.isCameraPermissionGranted();
    final locationGranted = await _permissions.isLocationPermissionGranted();
    final notificationsGranted =
        notificationState == NotificationPermissionState.granted ||
            notificationState == NotificationPermissionState.notRequired;

    if (!mounted) return;
    setState(() {
      _storageGranted = storageGranted;
      _cameraGranted = cameraGranted;
      _locationGranted = locationGranted;
      _notificationsGranted = notificationsGranted;
      _loading = false;
    });
  }

  List<SetupItem> _buildItems() => [
        SetupItem(
          title: 'Photos & Files',
          subtitle: 'To pick files to send and save received ones.',
          completedSubtitle: 'Ready to pick & save files!',
          estimatedTime: '~ 1 min',
          complete: _storageGranted,
          icon: Icons.folder_open_rounded,
          color: AppTokens.signalBlue,
          action: () async {
            await _permissions.requestStoragePermissions();
            await _refresh();
          },
        ),
        SetupItem(
          title: 'Local Network',
          subtitle: 'To find nearby devices on Wi-Fi without internet.',
          completedSubtitle: 'Nearby Wi-Fi discovery active!',
          estimatedTime: '~ 1 min',
          complete: _locationGranted,
          icon: Icons.radar_rounded,
          color: AppTokens.signalBlue,
          action: () async {
            await _permissions.requestLocationPermission();
            await _refresh();
          },
        ),
        SetupItem(
          title: 'Camera',
          subtitle: 'To pair devices by scanning QR codes.',
          completedSubtitle: 'Looking official already!',
          estimatedTime: '~ 30 sec',
          complete: _cameraGranted,
          icon: Icons.qr_code_scanner_rounded,
          color: AppTokens.signalPurple,
          action: () async {
            await _permissions.requestCameraPermission();
            await _refresh();
          },
        ),
        SetupItem(
          title: 'Notifications',
          subtitle: 'To alert you when transfers finish in background.',
          completedSubtitle: 'Background alerts enabled!',
          estimatedTime: '~ 15 sec',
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
    final completeCount = items.where((item) => item.complete).length;
    final completion = items.isNotEmpty ? completeCount / items.length : 0.0;

    return AppScaffold(
      ambient: AmbientMode.breathe,
      ambientColor:
          completion == 1.0 ? AppTokens.signalGreen : AppTokens.signalBlue,
      padding: EdgeInsets.zero,
      safeArea: false,
      appBar: AppAppBar(
        titleText: 'Permissions Setup',
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.maybePop(context),
        ),
      ),
      body: SafeArea(
        top: false,
        child: AnimatedSwitcher(
          duration: AppMotion.fadeFor(context, AppMotion.normal),
          child: _loading
              ? const ChecklistSkeleton(key: ValueKey('checklist-skeleton'))
              : RefreshIndicator(
                  key: const ValueKey('checklist-content'),
                  color: AppTokens.signalBlue,
                  backgroundColor: AppTokens.isDark(context)
                      ? AppTokens.surfaceDark
                      : AppTokens.surface,
                  onRefresh: _refresh,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppTokens.space16,
                      AppTokens.space12,
                      AppTokens.space16,
                      AppTokens.space32,
                    ),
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
                              const SizedBox(width: AppTokens.space20),
                              const Expanded(child: ChecklistMoreThingsCard()),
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
    );
  }
}
