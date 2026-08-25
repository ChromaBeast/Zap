import 'package:flutter/material.dart';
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
    final bg = AppTokens.isDark(context)
        ? AppTokens.surfaceDark.withValues(alpha: 0.7)
        : AppTokens.raised;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(AppTokens.r18),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space16 + 2,
            vertical: AppTokens.space16,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppTokens.r18),
            border: Border.all(
              color: AppTokens.borderFor(context).withValues(alpha: 0.1),
            ),
          ),
          child: Row(
            children: [
              Icon(
                item.icon,
                size: 20,
                color: AppTokens.textFor(context),
              ),
              const SizedBox(width: AppTokens.space12 + 2),
              Expanded(
                child: Text(
                  item.title,
                  style: AppTokens.titleMd.copyWith(
                    color: AppTokens.textFor(context),
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppTokens.mutedTextFor(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
