import 'package:material_ui/material_ui.dart';
import 'package:zap/core/widgets/app_settings_tile.dart';
import 'package:zap/core/theme/app_tokens.dart';

class ChecklistDiscoveryItem {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const ChecklistDiscoveryItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });
}

class ChecklistDiscoveryTile extends StatelessWidget {
  final ChecklistDiscoveryItem item;

  const ChecklistDiscoveryTile({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(AppTokens.r12),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space8,
            vertical: AppTokens.space8,
          ),
          child: Row(
            children: [
              AppSettingsIconTile(icon: item.icon),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: Text(
                  item.title,
                  style: AppTokens.titleMd.copyWith(
                    color: AppTokens.textFor(context),
                  ),
                ),
              ),
              const AppSettingsChevron(),
            ],
          ),
        ),
      ),
    );
  }
}
