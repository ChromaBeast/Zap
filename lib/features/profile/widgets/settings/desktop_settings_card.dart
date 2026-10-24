import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/utils/platform_detector.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/widgets/widgets.dart';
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
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      AppSectionHeader(title: AppCopy.text('uidb418603'), dim: true),
      const SizedBox(height: 8),
      DropdownButtonFormField<bool>(
          initialValue: service.closeToTray,
          decoration: InputDecoration(labelText: AppCopy.text('ui3a50cdbd')),
          items: [
            DropdownMenuItem(
                value: true, child: Text(AppCopy.text('uie352a53a'))),
            DropdownMenuItem(
                value: false, child: Text(AppCopy.text('uief198661')))
          ],
          onChanged: _busy
              ? null
              : (value) => _save(() => service.setCloseToTray(value!))),
      SwitchListTile(
          title: Text(AppCopy.text('uibf2098b8')),
          value: service.startWithWindows,
          onChanged:
              _busy ? null : (value) => _save(() => service.setStartup(value))),
      SwitchListTile(
          title: Text(AppCopy.text('uic9d7cf4d')),
          value: service.sendToEnabled,
          onChanged:
              _busy ? null : (value) => _save(() => service.setSendTo(value))),
      const SizedBox(height: 24),
    ]);
  }
}
