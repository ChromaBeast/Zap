import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/widgets/settings/connection_routing_sheet.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/connection_preferences.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// The Advanced connection row, shown inside the Transfers group.
class ConnectionSettingsTile extends StatefulWidget {
  const ConnectionSettingsTile({super.key});

  @override
  State<ConnectionSettingsTile> createState() => _ConnectionSettingsTileState();
}

class _ConnectionSettingsTileState extends State<ConnectionSettingsTile> {
  Future<void> _open() async {
    await ConnectionRoutingSheet.show(context);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final privacyRelay = ConnectionPreferences(GetStorage()).privacyRelay;
    return AppSettingsTile(
      icon: LucideIcons.route,
      title: AppCopy.text('uib66ebd5a'),
      subtitle: privacyRelay
          ? AppCopy.text('ui98651be4')
          : AppCopy.text('connectionAdvancedSubtitle'),
      trailing: const AppSettingsChevron(),
      onTap: _open,
    );
  }
}
