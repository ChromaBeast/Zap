import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AppGlassCard(
      blur: 20,
      opacity: isDark ? 0.45 : 0.65,
      padding: EdgeInsets.zero,
      child: AppSettingsTile(
        icon: Icons.route_rounded,
        title: AppCopy.text('uib66ebd5a'),
        subtitle: routingLabel,
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => ConnectionRoutingSheet.show(context),
      ),
    );
  }
}
