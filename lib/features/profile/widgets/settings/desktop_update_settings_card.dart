import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/features/profile/widgets/settings/settings_section_label.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/shared/services/system/app_update/desktop_update_copy.dart';
import 'package:zap/shared/services/system/app_update/desktop_update_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class DesktopUpdateSettingsCard extends StatefulWidget {
  const DesktopUpdateSettingsCard({super.key, this.service});
  final DesktopUpdateService? service;

  @override
  State<DesktopUpdateSettingsCard> createState() =>
      _DesktopUpdateSettingsCardState();
}

class _DesktopUpdateSettingsCardState extends State<DesktopUpdateSettingsCard> {
  bool _saving = false;

  Future<void> _setMode(
      DesktopUpdateService service, DesktopUpdateMode value) async {
    setState(() => _saving = true);
    try {
      await service.setMode(value);
    } catch (_) {
      AppToast.error(AppCopy.text('uiUpdatePreferenceSaveFailed'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service ?? Zap.maybeFind<DesktopUpdateService>();
    if (service == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.only(bottom: AppTokens.space24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SettingsSectionLabel(DesktopUpdateCopy.title),
          const SizedBox(height: AppTokens.space8),
          AppCard(
            padding: const EdgeInsets.all(AppTokens.space16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Zap ${service.installedVersion}',
                  style: AppTokens.titleMd
                      .copyWith(color: AppTokens.textFor(context))),
              const SizedBox(height: AppTokens.space16),
              _UpdateModePicker(
                service: service,
                saving: _saving,
                setMode: _setMode,
              ),
              const SizedBox(height: AppTokens.space12),
              Text(service.mode == DesktopUpdateMode.manual
                  ? DesktopUpdateCopy.manualDescription
                  : DesktopUpdateCopy.description),
              const SizedBox(height: AppTokens.space16),
              Semantics(
                  liveRegion: true,
                  child: Text(service.configured
                      ? DesktopUpdateCopy.status(service)
                      : DesktopUpdateCopy.unconfigured)),
              if (service.status == DesktopUpdateStatus.downloading) ...[
                const SizedBox(height: AppTokens.space8),
                LinearProgressIndicator(value: service.progress),
              ],
              if (service.release?.notes.isNotEmpty ?? false) ...[
                const SizedBox(height: AppTokens.space8),
                Text(service.release!.notes,
                    maxLines: 8, overflow: TextOverflow.ellipsis),
              ],
              const SizedBox(height: AppTokens.space12),
              _UpdateActions(
                service: service,
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _UpdateModePicker extends StatelessWidget {
  const _UpdateModePicker({
    required this.service,
    required this.saving,
    required this.setMode,
  });

  final DesktopUpdateService service;
  final bool saving;
  final Future<void> Function(DesktopUpdateService, DesktopUpdateMode) setMode;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<DesktopUpdateMode>(
      key: ValueKey(service.mode),
      initialValue: service.mode,
      isExpanded: true,
      decoration: InputDecoration(labelText: DesktopUpdateCopy.preference),
      items: DesktopUpdateMode.values
          .map((mode) => DropdownMenuItem(
                value: mode,
                child: Text(DesktopUpdateCopy.mode(mode),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
              ))
          .toList(),
      onChanged: saving || service.status == DesktopUpdateStatus.installing
          ? null
          : (mode) {
              if (mode != null) setMode(service, mode);
            },
    );
  }
}

class _UpdateActions extends StatelessWidget {
  const _UpdateActions({
    required this.service,
  });

  final DesktopUpdateService service;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppTokens.space8,
      runSpacing: AppTokens.space8,
      children: [
        OutlinedButton.icon(
          icon: const Icon(LucideIcons.refresh_cw),
          label: Text(DesktopUpdateCopy.check),
          onPressed: !service.configured ||
                  service.busy ||
                  service.status == DesktopUpdateStatus.waiting
              ? null
              : () => service.check(userInitiated: true),
        ),
        if (service.status == DesktopUpdateStatus.waiting)
          TextButton(
              onPressed: service.cancelPendingInstall,
              child: Text(DesktopUpdateCopy.cancel))
        else if (service.release != null)
          FilledButton.icon(
            icon: const Icon(LucideIcons.download),
            label: Text(DesktopUpdateCopy.install),
            onPressed: service.busy ? null : () => service.install(),
          ),
      ],
    );
  }
}
