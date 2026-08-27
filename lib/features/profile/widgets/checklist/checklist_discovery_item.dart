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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(AppTokens.r12),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space12,
            vertical: AppTokens.space12,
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
