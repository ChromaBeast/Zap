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
import 'package:zap/shared/widgets/surfaces/custom_app_bar.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class SetupChecklistScreen extends StatefulWidget {
  const SetupChecklistScreen({super.key});

  @override
  State<SetupChecklistScreen> createState() => _SetupChecklistScreenState();
}

class _SetupChecklistScreenState extends State<SetupChecklistScreen> {
  final PermissionService _permissions = AppResources.find<PermissionService>();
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
    final notificationState =
        await _permissions.getNotificationPermissionState();
    final storageGranted = await _isStorageGrantedForPlatform();
    final cameraGranted = _isGranted(await Permission.camera.status);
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
      _networkReady = _checkNetworkReady();
      _storageReady = _checkStorageReady();
      _nearbyReady = _checkNearbyReady();
      _webrtcReady = _checkWebrtcReady();
      _notificationTokenReady = _checkNotificationTokenReady();
      _loading = false;
    });
  }

  Future<bool> _isStorageGrantedForPlatform() async {
    final photos = await Permission.photos.status;
    final storage = await Permission.storage.status;
    final videos = await Permission.videos.status;
    final audio = await Permission.audio.status;
    return _isGranted(photos) ||
        _isGranted(storage) ||
        _isGranted(videos) ||
        _isGranted(audio);
  }

  bool _isGranted(PermissionStatus status) {
    return status.isGranted || status.isLimited;
  }

  bool _checkNetworkReady() {
    if (!AppResources.isRegistered<DeviceService>()) return false;
    final service = AppResources.find<DeviceService>();
    final current = service.myDevices.firstWhereOrNull(
      (device) => device.id == service.currentDeviceId,
    );
    return current?.ipAddress?.trim().isNotEmpty == true;
  }

  bool _checkStorageReady() {
    return AppResources.isRegistered<StorageHealthService>();
  }

  bool _checkNearbyReady() {
    if (!AppResources.isRegistered<OfflineNearbyService>()) return false;
    final availability = AppResources.find<OfflineNearbyService>().availability.value;
    return availability.isReady;
  }

  bool _checkWebrtcReady() => AppResources.isRegistered<WebRTCManager>();

  bool _checkNotificationTokenReady() {
    if (!AppResources.isRegistered<NotificationService>()) return false;
    return AppResources.find<NotificationService>().notificationPreferences.anyEnabled;
  }

  @override
  Widget build(BuildContext context) {
    final readyCount = [
      _storageGranted,
      _cameraGranted,
      _locationGranted,
      _notificationsGranted,
      _networkReady,
      _storageReady,
      _nearbyReady,
      _webrtcReady,
      _notificationTokenReady,
    ].where((item) => item).length;
    final allReady = readyCount == 9;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AppScreenBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ResponsiveContent(
                padding: EdgeInsets.zero,
                child: CustomAppBar(
                  title: 'Transfer Setup Checklist',
                  implyLeading: true,
                ),
              ),
              Expanded(
                child: ResponsiveContent(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(0, 8, 0, 120),
                    children: [
                      SetupProgressCard(
                        readyCount: readyCount,
                        allReady: allReady,
                      ),
                      if (_loading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else ...[
                        SetupChecklistTile(
                          title: 'Storage access',
                          subtitle: 'Needed to pick files for sending.',
                          ready: _storageGranted,
                          onPressed: () async {
                            await _permissions.requestStoragePermissions();
                            await _refresh();
                          },
                        ),
                        SetupChecklistTile(
                          title: 'Camera access',
                          subtitle: 'Needed for QR pairing and quick connect.',
                          ready: _cameraGranted,
                          onPressed: () async {
                            await _permissions.requestCameraPermission();
                            await _refresh();
                          },
                        ),
                        SetupChecklistTile(
                          title: 'Location access',
                          subtitle: 'Needed for nearby discovery on mobile.',
                          ready: _locationGranted,
                          onPressed: () async {
                            await _permissions.requestLocationPermission();
                            await _refresh();
                          },
                        ),
                        SetupChecklistTile(
                          title: 'Notifications',
                          subtitle:
                              'Helps you track incoming requests and progress.',
                          ready: _notificationsGranted,
                          onPressed: () async {
                            await _permissions.requestNotificationPermission();
                            await _refresh();
                          },
                        ),
                        SetupChecklistTile(
                          title: 'Network context',
                          subtitle:
                              'Checks if a usable local network address exists.',
                          ready: _networkReady,
                          onPressed: _refresh,
                        ),
                        SetupChecklistTile(
                          title: 'Storage health',
                          subtitle:
                              'Checks whether the storage layer is healthy.',
                          ready: _storageReady,
                          onPressed: _refresh,
                        ),
                        SetupChecklistTile(
                          title: 'Nearby discovery ready',
                          subtitle: 'Validates nearby transport availability.',
                          ready: _nearbyReady,
                          onPressed: _refresh,
                        ),
                        SetupChecklistTile(
                          title: 'WebRTC service',
                          subtitle:
                              'Ensures direct-transfer engine is initialized.',
                          ready: _webrtcReady,
                          onPressed: _refresh,
                        ),
                        SetupChecklistTile(
                          title: 'Notification preferences',
                          subtitle:
                              'Checks in-app notification pipeline settings.',
                          ready: _notificationTokenReady,
                          onPressed: _refresh,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () async {
                            await _permissions.openSystemSettings();
                            await _refresh();
                          },
                          icon: const Icon(Icons.settings_outlined),
                          label: const Text('Open System Settings'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
