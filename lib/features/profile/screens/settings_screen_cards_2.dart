import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/app/theme/app_color.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'settings_screen_cards.dart' show HairlineDivider;

class ConnectionSettingsCard extends StatefulWidget {
  const ConnectionSettingsCard({super.key});

  @override
  State<ConnectionSettingsCard> createState() => _ConnectionSettingsCardState();
}

class _ConnectionSettingsCardState extends State<ConnectionSettingsCard> {
  final _box = GetStorage();

  bool get _webRTC => _box.read<bool>('zap_override_webrtc') ?? true;
  bool get _wifiDirect => _box.read<bool>('zap_override_wifidirect') ?? false;
  bool get _bluetooth => _box.read<bool>('zap_override_bluetooth') ?? false;

  void _toggle(String key, bool value) {
    _box.write(key, value);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ZapCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space16, vertical: ZapTokens.space12),
            child: ZapToggle(
              value: _webRTC,
              onChanged: (val) => _toggle('zap_override_webrtc', val),
              label: 'WebRTC',
              subtitle: 'Lower latency, needs relay server',
            ),
          ),
          const HairlineDivider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space16, vertical: ZapTokens.space12),
            child: ZapToggle(
              value: _wifiDirect,
              onChanged: (val) => _toggle('zap_override_wifidirect', val),
              label: 'WiFi Direct',
              subtitle: 'High speed peer-to-peer transfer',
            ),
          ),
          const HairlineDivider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space16, vertical: ZapTokens.space12),
            child: ZapToggle(
              value: _bluetooth,
              onChanged: (val) => _toggle('zap_override_bluetooth', val),
              label: 'Bluetooth',
              subtitle: 'Low power discovery & handshake',
            ),
          ),
        ],
      ),
    );
  }
}

class AppearanceSettingsCard extends ConsumerWidget {
  const AppearanceSettingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.watch(themeSettingsProvider);
    final localeService = ref.watch(localeServiceProvider);

    final swatches = [
      (color: ZapTokens.signalBlue, appColor: AppColor.blue, label: 'Voltage'),
      (color: const Color(0xFF00B0FF), appColor: AppColor.blue, label: 'Ocean'),
      (color: ZapTokens.signalPurple, appColor: AppColor.indigo, label: 'Circuit'),
      (color: const Color(0xFF9C27B0), appColor: AppColor.indigo, label: 'Royal'),
      (color: ZapTokens.signalRose, appColor: AppColor.violet, label: 'Afterburn'),
      (color: ZapTokens.signalAmber, appColor: AppColor.violet, label: 'Orange'),
    ];

    final box = GetStorage();
    final activeSwatchIndex = box.read<int>('zap_accent_color_index') ?? 0;

    return ZapCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ZapDropdown<AppThemeSelection>(
            label: 'Theme Mode',
            value: ctrl.selection,
            items: AppThemeSelection.values.map((selection) {
              return DropdownMenuItem(
                value: selection,
                child: Text(selection.label),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) ctrl.setSelection(val);
            },
          ),
          const SizedBox(height: ZapTokens.space16),
          Text(
            'Accent Color',
            style: ZapTokens.titleMd.copyWith(color: ZapTokens.textFor(context)),
          ),
          const SizedBox(height: ZapTokens.space8),
          AppSignalBuilder(() {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(swatches.length, (index) {
                final swatch = swatches[index];
                final isSelected = activeSwatchIndex == index;
                return ZapColorSwatch(
                  color: swatch.color,
                  selected: isSelected,
                  label: swatch.label,
                  onTap: () {
                    box.write('zap_accent_color_index', index);
                    ctrl.setAppColor(swatch.appColor);
                  },
                );
              }),
            );
          }),
          const SizedBox(height: ZapTokens.space16),
          AppSignalBuilder(() {
            return ZapDropdown<String>(
              label: 'Language',
              value: localeService.locale.value.languageCode,
              items: const [
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'hi', child: Text('Hindi')),
              ],
              onChanged: (lang) {
                if (lang != null) localeService.setLocale(Locale(lang));
              },
            );
          }),
        ],
      ),
    );
  }
}

class NotificationsSettingsCard extends StatefulWidget {
  const NotificationsSettingsCard({super.key});

  @override
  State<NotificationsSettingsCard> createState() => _NotificationsSettingsCardState();
}

class _NotificationsSettingsCardState extends State<NotificationsSettingsCard> {
  @override
  Widget build(BuildContext context) {
    final notificationService = NotificationService.to;
    final prefs = notificationService.notificationPreferences;

    return ZapCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space16, vertical: ZapTokens.space12),
            child: ZapToggle(
              value: prefs.completionAlertsEnabled,
              onChanged: (val) async {
                await notificationService.updateNotificationPreferences(completionAlertsEnabled: val);
                setState(() {});
              },
              label: 'Transfer Completions',
              subtitle: 'Notify on completed files',
            ),
          ),
          const HairlineDivider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space16, vertical: ZapTokens.space12),
            child: ZapToggle(
              value: prefs.requestAlertsEnabled,
              onChanged: (val) async {
                await notificationService.updateNotificationPreferences(requestAlertsEnabled: val);
                setState(() {});
              },
              label: 'Transfer Requests',
              subtitle: 'Alert on incoming files',
            ),
          ),
        ],
      ),
    );
  }
}

class SetupSettingsCard extends StatefulWidget {
  const SetupSettingsCard({super.key});

  @override
  State<SetupSettingsCard> createState() => _SetupSettingsCardState();
}

class _SetupSettingsCardState extends State<SetupSettingsCard> {
  final PermissionService _permissions = Zap.find<PermissionService>();
  double _completion = 0.0;

  @override
  void initState() {
    super.initState();
    _checkProgress();
  }

  Future<void> _checkProgress() async {
    final notificationState = await _permissions.getNotificationPermissionState();
    final storageGranted = await _isStorageGranted();
    final cameraGranted = (await Permission.camera.status).isGranted;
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
        _completion = complete / 5.0;
      });
    }
  }

  Future<bool> _isStorageGranted() async {
    final photos = await Permission.photos.status;
    final storage = await Permission.storage.status;
    final videos = await Permission.videos.status;
    final audio = await Permission.audio.status;
    return photos.isGranted || storage.isGranted || videos.isGranted || audio.isGranted;
  }

  @override
  Widget build(BuildContext context) {
    return ZapCard(
      padding: EdgeInsets.zero,
      child: ZapSettingsTile(
        icon: Icons.checklist_rounded,
        title: 'Run Setup Checklist',
        subtitle: 'Configure permissions and options',
        trailing: ZapProgressRing(
          value: _completion,
          size: 20,
          color: _completion == 1.0 ? ZapTokens.signalGreen : ZapTokens.signalBlue,
        ),
        onTap: () async {
          await context.push(AppRoutes.setupChecklist);
          _checkProgress();
        },
      ),
    );
  }
}
