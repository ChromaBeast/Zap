import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/widgets/settings/connection_routing_sheet.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/connection_preferences.dart';

class ConnectionSettingsCard extends StatefulWidget {
  const ConnectionSettingsCard({super.key});

  @override
  State<ConnectionSettingsCard> createState() => _ConnectionSettingsCardState();
}

class _ConnectionSettingsCardState extends State<ConnectionSettingsCard> {
  Future<void> _open() async {
    await ConnectionRoutingSheet.show(context);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final privacyRelay = ConnectionPreferences(GetStorage()).privacyRelay;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space4),
      child: AppSettingsTile(
        icon: Icons.route_rounded,
        title: AppCopy.text('uib66ebd5a'),
        subtitle: privacyRelay
            ? AppCopy.text('ui98651be4')
            : AppCopy.text('connectionAdvancedSubtitle'),
        trailing: const AppSettingsChevron(),
        onTap: _open,
      ),
    );
  }
}
