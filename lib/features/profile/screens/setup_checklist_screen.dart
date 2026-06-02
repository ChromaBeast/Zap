import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zap/features/profile/widgets/settings/setup_checklist_tiles.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/core/widgets/zap_app_bar.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_progress_bar.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';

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
  bool _networkReady = false;
  bool _storageReady = false;
  bool _nearbyReady = false;
  bool _webrtcReady = false;
  bool _notificationTokenReady = false;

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
    final notificationsGranted = notificationState == NotificationPermissionState.granted ||
        notificationState == NotificationPermissionState.notRequired;
    if (!mounted) return;
    setState(() {
      _storageGranted = storageGranted;
      _cameraGranted = cameraGranted;
      _locationGranted = locationGranted;
      _notificationsGranted = notificationsGranted;
      _networkReady = _checkNetworkReady();
      _storageReady = Zap.isRegistered<StorageHealthService>();
      _nearbyReady = Zap.isRegistered<OfflineNearbyService>() &&
          Zap.find<OfflineNearbyService>().availability.value.isReady;
      _webrtcReady = Zap.isRegistered<WebRTCManager>();
      _notificationTokenReady = Zap.isRegistered<NotificationService>() &&
          Zap.find<NotificationService>().notificationPreferences.anyEnabled;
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

  bool _checkNetworkReady() {
    if (!Zap.isRegistered<DeviceService>()) return false;
    final service = Zap.find<DeviceService>();
    final current = service.myDevices.firstWhereOrNull((d) => d.id == service.currentDeviceId);
    return current?.ipAddress?.trim().isNotEmpty == true;
  }

  @override
  Widget build(BuildContext context) {
    final coreGrantedCount = [
      _storageGranted,
      _cameraGranted,
      _locationGranted,
      _webrtcReady,
      _notificationsGranted,
    ].where((item) => item).length;
    final progressPercent = coreGrantedCount / 5.0;
    final canContinue = _storageGranted && _locationGranted && _webrtcReady;

    return Scaffold(
      backgroundColor: AppColors.getSurfaceAlt(context),
      appBar: const ZapAppBar(titleText: 'Setup Checklist'),
      body: AppScreenBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ZapCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Permissions & Services', style: AppTextStyles.titleMedium),
                        Text(
                          '${(progressPercent * 100).toInt()}% Ready',
                          style: AppTextStyles.labelLarge.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ZapProgressBar(value: progressPercent),
                  ],
                ),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      children: [
                        SetupChecklistTile(
                          title: 'Can access files',
                          subtitle: 'Needed to pick files to send and save received ones.',
                          ready: _storageGranted,
                          icon: Icons.folder_open_rounded,
                          iconColor: AppColors.primary,
                          onPressed: () async {
                            await _permissions.requestStoragePermissions();
                            await _refresh();
                          },
                        ),
                        SetupChecklistTile(
                          title: 'Can scan QR',
                          subtitle: 'Allows pairing devices by scanning QR codes.',
                          ready: _cameraGranted,
                          icon: Icons.camera_alt_rounded,
                          iconColor: AppColors.accent,
                          isOptional: true,
                          onPressed: () async {
                            await _permissions.requestCameraPermission();
                            await _refresh();
                          },
                        ),
                        SetupChecklistTile(
                          title: 'Can discover nearby',
                          subtitle: 'Allows finding nearby devices automatically.',
                          ready: _locationGranted,
                          icon: Icons.location_on_rounded,
                          iconColor: AppColors.info,
                          onPressed: () async {
                            await _permissions.requestLocationPermission();
                            await _refresh();
                          },
                        ),
                        SetupChecklistTile(
                          title: 'Can alert you',
                          subtitle: 'Keeps you updated on incoming transfers and friend requests.',
                          ready: _notificationsGranted,
                          icon: Icons.notifications_rounded,
                          iconColor: AppColors.warning,
                          isOptional: true,
                          onPressed: () async {
                            await _permissions.requestNotificationPermission();
                            await _refresh();
                          },
                        ),
                        SetupChecklistTile(
                          title: 'Network ready',
                          subtitle: 'Ensures your device has an active IP address.',
                          ready: _networkReady,
                          icon: Icons.wifi_rounded,
                          iconColor: AppColors.info,
                          onPressed: _refresh,
                        ),
                        SetupChecklistTile(
                          title: 'Storage ready',
                          subtitle: 'Ensures the database and saving layer are fully active.',
                          ready: _storageReady,
                          icon: Icons.storage_rounded,
                          iconColor: AppColors.success,
                          onPressed: _refresh,
                        ),
                        SetupChecklistTile(
                          title: 'Nearby scan ready',
                          subtitle: 'Validates nearby discoverability and radio services.',
                          ready: _nearbyReady,
                          icon: Icons.radar_rounded,
                          iconColor: AppColors.accent,
                          onPressed: _refresh,
                        ),
                        SetupChecklistTile(
                          title: 'Direct transfer ready',
                          subtitle: 'Ensures peer-to-peer connection engine is initialized.',
                          ready: _webrtcReady,
                          icon: Icons.swap_calls_rounded,
                          iconColor: AppColors.primary,
                          onPressed: _refresh,
                        ),
                        SetupChecklistTile(
                          title: 'Alert preferences ready',
                          subtitle: 'Checks notification configuration settings.',
                          ready: _notificationTokenReady,
                          icon: Icons.notifications_active_rounded,
                          iconColor: AppColors.warning,
                          isOptional: true,
                          onPressed: _refresh,
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                      ],
                    ),
            ),
            Container(
              decoration: BoxDecoration(
                color: AppColors.getSurface(context),
                border: Border(top: BorderSide(color: AppColors.getBorder(context), width: 1)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: ZapButton(
                        label: 'Open Settings',
                        variant: ZapButtonVariant.ghost,
                        onTap: () async {
                          await _permissions.openSystemSettings();
                          await _refresh();
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: ZapButton(
                        label: 'Continue to App',
                        variant: ZapButtonVariant.primary,
                        onTap: canContinue ? () => Navigator.of(context).pop() : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
