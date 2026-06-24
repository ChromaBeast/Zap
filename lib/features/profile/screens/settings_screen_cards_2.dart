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
import 'package:zap/features/profile/widgets/settings/connection_routing_sheet.dart';
import 'package:zap/features/profile/widgets/settings/appearance_pickers.dart';
import 'settings_screen_cards.dart' show HairlineDivider;

class ConnectionSettingsCard extends StatelessWidget {
  const ConnectionSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final box = GetStorage();
    final routingMode = box.read<String>('connection_routing_mode') ?? 'automatic';
    final routingLabel = switch (routingMode) {
      'local_lan' => 'Force Local Network (LAN)',
      'privacy_relay' => 'Privacy Relay (TURN Only)',
      'automatic' || _ => 'Automatic (Best Route)',
    };

    return ZapCard(
      padding: EdgeInsets.zero,
      child: ZapSettingsTile(
        icon: Icons.route_rounded,
        title: 'Connection Routing',
        subtitle: routingLabel,
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => ConnectionRoutingSheet.show(context),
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
    final swatchIndex = activeSwatchIndex.clamp(0, swatches.length - 1);
    final activeSwatch = swatches[swatchIndex];

    final currentLang = localeService.locale.value.languageCode;
    final activeLangName = currentLang == 'hi' ? 'Hindi' : 'English';

    return ZapCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space16, vertical: ZapTokens.space8),
            child: ZapDropdown<AppThemeSelection>(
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
          ),
          const HairlineDivider(),
          ZapSettingsTile(
            icon: Icons.color_lens_outlined,
            title: 'Accent Color',
            subtitle: 'Current: ${activeSwatch.label}',
            trailing: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: activeSwatch.color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1),
              ),
            ),
            onTap: () => AccentColorPickerSheet.show(context),
          ),
          const HairlineDivider(),
          ZapSettingsTile(
            icon: Icons.language_rounded,
            title: 'Language',
            subtitle: 'Current: $activeLangName',
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => LanguagePickerSheet.show(context),
          ),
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
