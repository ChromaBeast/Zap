import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/profile/models/setup_item.dart';
import 'package:zap/features/profile/widgets/progress_hero.dart';
import 'package:zap/features/profile/widgets/checklist_card.dart';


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
  bool _webrtcReady = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final notificationState = await _permissions.getNotificationPermissionState();
    final storageGranted = await _isStorageGrantedForPlatform();
    final cameraGranted = (await Permission.camera.status).isGranted;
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
      _webrtcReady = Zap.isRegistered<WebRTCManager>();
      _loading = false;
    });
  }

  Future<bool> _isStorageGrantedForPlatform() async {
    final photos = await Permission.photos.status;
    final storage = await Permission.storage.status;
    final videos = await Permission.videos.status;
    final audio = await Permission.audio.status;
    return photos.isGranted || storage.isGranted || videos.isGranted || audio.isGranted;
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      SetupItem(
        title: 'Can access files',
        subtitle: 'Pick files to send and save received ones.',
        complete: _storageGranted,
        icon: Icons.folder_open_rounded,
        color: AppTokens.signalBlue,
        action: () async {
          await _permissions.requestStoragePermissions();
          await _refresh();
        },
      ),
      SetupItem(
        title: 'Can scan QR',
        subtitle: 'Pair devices by scanning Zap QR codes.',
        complete: _cameraGranted,
        icon: Icons.qr_code_scanner_rounded,
        color: AppTokens.signalPurple,
        action: () async {
          await _permissions.requestCameraPermission();
          await _refresh();
        },
      ),
      SetupItem(
        title: 'Can discover nearby',
        subtitle: 'Find nearby devices automatically.',
        complete: _locationGranted,
        icon: Icons.radar_rounded,
        color: AppTokens.signalBlue,
        action: () async {
          await _permissions.requestLocationPermission();
          await _refresh();
        },
      ),
      SetupItem(
        title: 'Direct transfer ready',
        subtitle: 'Peer-to-peer transfer engine is initialized.',
        complete: _webrtcReady,
        icon: Icons.swap_calls_rounded,
        color: AppTokens.signalAmber,
        action: _refresh,
        actionLabel: 'Recheck',
      ),
      SetupItem(
        title: 'Can alert you',
        subtitle: 'Incoming transfer and friend request alerts.',
        complete: _notificationsGranted,
        icon: Icons.notifications_active_rounded,
        color: AppTokens.signalGreen,
        action: () async {
          await _permissions.requestNotificationPermission();
          await _refresh();
        },
      ),
    ];
    final completeCount = items.where((item) => item.complete).length;
    final completion = completeCount / items.length;
    final activeIndex = items.indexWhere((item) => !item.complete);

    return AppScaffold(
      ambient: AmbientMode.breathe,
      ambientColor: completion == 1.0 ? AppTokens.signalGreen : AppTokens.signalBlue,
      padding: EdgeInsets.zero,
      safeArea: false,
      appBar: AppAppBar(
        titleText: 'Setup',
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.maybePop(context),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            ProgressHero(
              completion: completion,
              completeCount: completeCount,
              totalCount: items.length,
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: AppMotion.fadeFor(context, AppMotion.normal),
                child: _loading
                    ? const _ChecklistSkeleton(
                        key: ValueKey('checklist-skeleton'),
                      )
                    : KeyedSubtree(
                        key: const ValueKey('checklist-content'),
                        child: RefreshIndicator(
                      color: AppTokens.signalBlue,
                      backgroundColor: AppTokens.isDark(context)
                          ? AppTokens.surfaceDark
                          : AppTokens.surface,
                      onRefresh: _refresh,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          AppTokens.space16,
                          AppTokens.space12,
                          AppTokens.space16,
                          AppTokens.space32,
                        ),
                        itemBuilder: (context, index) {
                          return ChecklistCard(
                            item: items[index],
                            active: index == activeIndex,
                          );
                        },
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppTokens.space12),
                        itemCount: items.length,
                      ),
                      ),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChecklistSkeleton extends StatelessWidget {
  const _ChecklistSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.space16,
        AppTokens.space12,
        AppTokens.space16,
        AppTokens.space32,
      ),
      itemCount: 4,
      separatorBuilder: (_, __) => const SizedBox(height: AppTokens.space12),
      itemBuilder: (_, __) {
        return AppCard(
          borderRadius: AppTokens.r16,
          child: Row(
            children: [
              const AppLoadingSkeleton(
                width: 44,
                height: 44,
                radius: AppTokens.rFull,
              ),
              const SizedBox(width: AppTokens.space16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    AppLoadingSkeleton(width: 140, height: 14),
                    SizedBox(height: AppTokens.space8),
                    AppLoadingSkeleton(height: 12),
                  ],
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              AppLoadingSkeleton(
                width: 88,
                height: 40,
                radius: AppTokens.r12,
              ),
            ],
          ),
        );
      },
    );
  }
}
