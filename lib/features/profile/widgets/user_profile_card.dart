import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

class UserProfileCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final String? imageUrl;
  final VoidCallback onTap;

  const UserProfileCard({
    super.key,
    required this.name,
    required this.subtitle,
    this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.r20),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space20,
            vertical: AppTokens.space20,
          ),
          child: Row(
            children: [
              AppAvatar(
                imageUrl: imageUrl,
                initials: _initialsFor(name),
                size: 72,
              ),
              const SizedBox(width: AppTokens.space16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      style: AppTokens.displayMd.copyWith(
                        color: AppTokens.textFor(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppTokens.space4),
                    Text(
                      subtitle,
                      style: AppTokens.titleMd.copyWith(
                        fontWeight: FontWeight.w400,
                        color: AppTokens.mutedTextFor(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              _EditChip(),
            ],
          ),
        ),
      ),
    );
  }

  String _initialsFor(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .toList(growable: false);
    if (parts.isEmpty) return 'U';
    return parts.map((part) => part[0]).join();
  }
}

class _EditChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppTokens.elevatedFor(context),
        borderRadius: BorderRadius.circular(AppTokens.radiusFull),
      ),
      child: Text(
        AppCopy.text('uic2c76cb1'),
        style: AppTokens.titleMd.copyWith(
          fontSize: 13,
          color: AppTokens.textFor(context),
        ),
      ),
    );
  }
}
