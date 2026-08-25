import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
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
          title: 'Photos & Files access',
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
          title: 'Local Network sharing',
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
          title: 'Camera QR pairing',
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
          title: 'Background notifications',
          subtitle: 'To alert you when transfers finish in background.',
          completedSubtitle: 'Transfer alerts enabled!',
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
    final isDark = AppTokens.isDark(context);
    final items = _buildItems();
    final canvasBg = isDark ? const Color(0xFF101010) : const Color(0xFFE5E7EB);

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
