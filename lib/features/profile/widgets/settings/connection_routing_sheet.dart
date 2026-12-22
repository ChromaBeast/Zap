import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_bottom_sheet.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/core/widgets/app_settings_tile.dart';
import 'package:zap/core/widgets/app_text_field.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/core/widgets/app_toggle.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/connection_preferences.dart';

/// Advanced internet-connection options. Auto / Nearby / Internet is chosen
/// where you send, so this sheet holds only what that choice cannot express:
/// the privacy relay and custom STUN/TURN servers.
class ConnectionRoutingSheet extends StatefulWidget {
  const ConnectionRoutingSheet({super.key});

  static Future<void> show(BuildContext context) {
    final form = GlobalKey<_ConnectionRoutingSheetState>();
    return AppBottomSheet.show<void>(
      context: context,
      title: AppCopy.text('uib66ebd5a'),
      isScrollControlled: true,
      // Pinned under the scrolling form so the keyboard never covers it.
      actions: [
        AppButton(
          label: AppCopy.text('ui61efb279'),
          onTap: () => form.currentState?._save(),
          fullWidth: true,
        ),
      ],
      child: ConnectionRoutingSheet(key: form),
    );
  }

  @override
  State<ConnectionRoutingSheet> createState() => _ConnectionRoutingSheetState();
}

class _ConnectionRoutingSheetState extends State<ConnectionRoutingSheet> {
  final _preferences = ConnectionPreferences(GetStorage());
  late bool _privacyRelay;
  late final TextEditingController _iceController;

  @override
  void initState() {
    super.initState();
    _privacyRelay = _preferences.privacyRelay;
    _iceController = TextEditingController(
      text: _preferences.customIceServers,
    );
  }

  @override
  void dispose() {
    _iceController.dispose();
    super.dispose();
  }

  void _save() {
    _preferences.privacyRelay = _privacyRelay;
    _preferences.customIceServers = _iceController.text;
    AppToast.success(AppCopy.text('ui70ef668d'));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppCopy.text('connectionAdvancedIntro'),
          style: AppTokens.bodyMd.copyWith(
            color: AppTokens.mutedTextFor(context),
          ),
        ),
        const SizedBox(height: AppTokens.space16),
        _PrivacyRelayRow(
          value: _privacyRelay,
          onChanged: (value) => setState(() => _privacyRelay = value),
        ),
        const SizedBox(height: AppTokens.space16),
        AppTextField(
          label: AppCopy.text('uieaa9a274'),
          hint: AppCopy.text('ui71c0f1f0'),
          controller: _iceController,
        ),
      ],
    );
  }
}

/// The privacy relay switch. Its title wraps rather than truncating, since
/// the sheet is narrow on phones.
class _PrivacyRelayRow extends StatelessWidget {
  const _PrivacyRelayRow({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Row(
        children: [
          const AppSettingsIconTile(icon: LucideIcons.shield_check),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppCopy.text('ui98651be4'),
                  style: AppTokens.titleMd
                      .copyWith(color: AppTokens.textFor(context)),
                ),
                const SizedBox(height: 2),
                Text(
                  AppCopy.text('ui71aeb879'),
                  style: AppTokens.bodyMd.copyWith(
                    color: AppTokens.mutedTextFor(context),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          AppToggle(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
