import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zap/features/profile/widgets/settings/setup_checklist_tiles.dart';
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
  final PermissionService _permissions = Get.find<PermissionService>();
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

  @override
  Widget build(BuildContext context) {
    final readyCount = [
      _storageGranted,
      _cameraGranted,
      _locationGranted,
      _notificationsGranted,
    ].where((item) => item).length;
    final allReady = readyCount == 4;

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
