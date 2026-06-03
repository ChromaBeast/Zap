import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/state/app_runtime.dart';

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
  bool _notificationPrefsReady = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final notificationState =
        await _permissions.getNotificationPermissionState();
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
      _notificationPrefsReady = Zap.isRegistered<NotificationService>() &&
          Zap.find<NotificationService>().notificationPreferences.anyEnabled;
      _loading = false;
    });
  }

  Future<bool> _isStorageGrantedForPlatform() async {
    final photos = await Permission.photos.status;
    final storage = await Permission.storage.status;
    final videos = await Permission.videos.status;
    final audio = await Permission.audio.status;
    return photos.isGranted ||
        storage.isGranted ||
        videos.isGranted ||
        audio.isGranted;
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      _SetupItem(
        title: 'Can access files',
        subtitle: 'Pick files to send and save received ones.',
        complete: _storageGranted,
        icon: Icons.folder_open_rounded,
        color: ZapTokens.signalBlue,
        action: () async {
          await _permissions.requestStoragePermissions();
          await _refresh();
        },
      ),
      _SetupItem(
        title: 'Can scan QR',
        subtitle: 'Pair devices by scanning Zap QR codes.',
        complete: _cameraGranted,
        icon: Icons.qr_code_scanner_rounded,
        color: ZapTokens.signalPurple,
        action: () async {
          await _permissions.requestCameraPermission();
          await _refresh();
        },
      ),
      _SetupItem(
        title: 'Can discover nearby',
        subtitle: 'Find nearby devices automatically.',
        complete: _locationGranted,
        icon: Icons.radar_rounded,
        color: ZapTokens.signalBlue,
        action: () async {
          await _permissions.requestLocationPermission();
          await _refresh();
        },
      ),
      _SetupItem(
        title: 'Direct transfer ready',
        subtitle: 'Peer-to-peer transfer engine is initialized.',
        complete: _webrtcReady,
        icon: Icons.swap_calls_rounded,
        color: ZapTokens.signalAmber,
        action: _refresh,
      ),
      _SetupItem(
        title: 'Can alert you',
        subtitle: _notificationPrefsReady
            ? 'Transfer and friend alerts are configured.'
            : 'Incoming transfer and friend request alerts.',
        complete: _notificationsGranted,
        icon: Icons.notifications_active_rounded,
        color: ZapTokens.signalGreen,
        action: () async {
          await _permissions.requestNotificationPermission();
          await _refresh();
        },
      ),
    ];
    final completeCount = items.where((item) => item.complete).length;
    final completion = completeCount / items.length;
    final activeIndex = items.indexWhere((item) => !item.complete);

    return ZapScaffold(
      ambient: AmbientMode.pulse,
      ambientColor:
          completion == 1 ? ZapTokens.signalGreen : ZapTokens.signalBlue,
      padding: EdgeInsets.zero,
      safeArea: false,
      appBar: ZapAppBar(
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
            _ProgressHero(
              completion: completion,
              completeCount: completeCount,
              totalCount: items.length,
            ),
            Expanded(
              child: _loading
                  ? const Center(child: ZapRadarPulse(size: 72))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        ZapTokens.space16,
                        ZapTokens.space12,
                        ZapTokens.space16,
                        ZapTokens.space32,
                      ),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return _ChecklistCard(
                          item: item,
                          active: index == activeIndex,
                        );
                      },
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: ZapTokens.space12),
                      itemCount: items.length,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressHero extends StatelessWidget {
  final double completion;
  final int completeCount;
  final int totalCount;

  const _ProgressHero({
    required this.completion,
    required this.completeCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    final complete = completion == 1;
    final color = complete ? ZapTokens.signalGreen : ZapTokens.signalBlue;

    return SizedBox(
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (complete)
            ZapRadarPulse(active: true, color: color, ringCount: 3, size: 124),
          SizedBox(
            width: 88,
            height: 88,
            child: Stack(
              alignment: Alignment.center,
              children: [
                ZapProgressRing(value: completion, size: 88, color: color),
                Text(
                  '${(completion * 100).round()}%',
                  style: ZapTokens.displayMd.copyWith(
                    color: ZapTokens.textFor(context),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: ZapTokens.space12,
            child: Text(
              '$completeCount of $totalCount complete',
              style: ZapTokens.bodyMd.copyWith(
                color: ZapTokens.mutedTextFor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistCard extends StatelessWidget {
  final _SetupItem item;
  final bool active;

  const _ChecklistCard({
    required this.item,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: item.complete ? 0.58 : 1,
      child: ZapCard(
        elevated: !item.complete,
        glow: active ? ZapTokens.signalBlue : null,
        child: Row(
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ZapProgressRing(
                    value: item.complete ? 1 : 0,
                    size: 36,
                    color: item.complete
                        ? ZapTokens.signalGreen
                        : ZapTokens.signalBlue,
                  ),
                  Icon(
                    item.complete ? Icons.check_rounded : item.icon,
                    color: item.complete ? ZapTokens.signalGreen : item.color,
                    size: 20,
                  ),
                ],
              ),
            ),
            const SizedBox(width: ZapTokens.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: ZapTokens.titleMd.copyWith(
                      color: ZapTokens.textFor(context),
                    ),
                  ),
                  const SizedBox(height: ZapTokens.space4),
                  Text(
                    item.subtitle,
                    style: ZapTokens.bodyMd.copyWith(
                      color: ZapTokens.mutedTextFor(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: ZapTokens.space12),
            if (item.complete)
              Icon(
                Icons.check_circle_rounded,
                color: ZapTokens.signalGreen,
                size: 32,
              )
            else
              ZapButton(
                label: 'Allow',
                size: ZapButtonSize.sm,
                onTap: item.action,
              ),
          ],
        ),
      ),
    );
  }
}

class _SetupItem {
  const _SetupItem({
    required this.title,
    required this.subtitle,
    required this.complete,
    required this.icon,
    required this.color,
    required this.action,
  });

  final String title;
  final String subtitle;
  final bool complete;
  final IconData icon;
  final Color color;
  final Future<void> Function() action;
}
