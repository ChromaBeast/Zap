import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/utils/platform_detector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/features/profile/widgets/settings/settings_section_label.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/widgets/settings/settings_hairline_divider.dart';
import 'package:zap/shared/services/system/desktop/desktop_integration_service.dart';
import 'package:zap/shared/state/zap.dart';

class DesktopSettingsCard extends StatefulWidget {
  const DesktopSettingsCard({super.key, this.service});
  final DesktopIntegrationService? service;
  @override
  State<DesktopSettingsCard> createState() => _DesktopSettingsCardState();
}

class _DesktopSettingsCardState extends State<DesktopSettingsCard> {
  bool _busy = false;
  DesktopIntegrationService get service =>
      widget.service ?? Zap.find<DesktopIntegrationService>();
  Future<void> _save(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      AppToast.error(AppCopy.text('ui2bf6e11a'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!PlatformDetector.isWindows ||
        !Zap.isRegistered<DesktopIntegrationService>() &&
            widget.service == null) {
      return const SizedBox.shrink();
    }
    Widget toggleRow(
        String label, bool value, Future<void> Function(bool) set) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space16,
          vertical: AppTokens.space12,
        ),
        child: AppToggle(
          label: label,
          value: value,
          onChanged: _busy ? null : (next) => _save(() => set(next)),
        ),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SettingsSectionLabel(AppCopy.text('uidb418603')),
      const SizedBox(height: AppTokens.space8),
      AppCard(
        padding: EdgeInsets.zero,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: DropdownButtonFormField<bool>(
                initialValue: service.closeToTray,
                decoration:
                    InputDecoration(labelText: AppCopy.text('ui3a50cdbd')),
                items: [
                  DropdownMenuItem(
                      value: true, child: Text(AppCopy.text('uie352a53a'))),
                  DropdownMenuItem(
                      value: false, child: Text(AppCopy.text('uief198661')))
                ],
                onChanged: _busy
                    ? null
                    : (value) => _save(() => service.setCloseToTray(value!))),
          ),
          const SettingsHairlineDivider(inset: false),
          toggleRow(AppCopy.text('uibf2098b8'), service.startWithWindows,
              service.setStartup),
          const SettingsHairlineDivider(inset: false),
          toggleRow(AppCopy.text('uic9d7cf4d'), service.sendToEnabled,
              service.setSendTo),
        ]),
      ),
      const SizedBox(height: AppTokens.space24),
    ]);
  }
}
