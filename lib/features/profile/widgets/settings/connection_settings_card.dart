import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/widgets/settings/connection_routing_sheet.dart';

class ConnectionSettingsCard extends StatelessWidget {
  const ConnectionSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final box = GetStorage();
    final routingMode =
        box.read<String>('connection_routing_mode') ?? 'automatic';
    final routingLabel = switch (routingMode) {
      'local_lan' when CapabilityDetector.hasLanTransportSupport() =>
        AppCopy.text('ui22fab1fb'),
      "privacy_relay" => AppCopy.text('ui98651be4'),
      'automatic' || _ => AppCopy.text('ui7d7f936a'),
    };

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space4),
      child: AppSettingsTile(
        icon: Icons.route_rounded,
        title: AppCopy.text('uib66ebd5a'),
        subtitle: routingLabel,
        trailing: const AppSettingsChevron(),
        onTap: () => ConnectionRoutingSheet.show(context),
      ),
    );
  }
}
