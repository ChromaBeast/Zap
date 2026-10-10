import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

class BulkActionBar extends StatelessWidget {
  final int count;
  final bool visible;
  final VoidCallback onResend;
  final VoidCallback onRemove;
  final VoidCallback onDelete;

  const BulkActionBar({
    super.key,
    required this.count,
    required this.visible,
    required this.onResend,
    required this.onRemove,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      offset: visible ? Offset.zero : const Offset(0, 1.5),
      duration: AppMotion.normal,
      curve: AppMotion.spring,
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: AppCard(
          elevated: true,
          borderRadius: AppTokens.r20,
          child: Row(
            children: [
              Text(
                AppCopy.text('ui3826ddde', [(count).toString()]),
                style: AppTokens.titleMd.copyWith(
                  color: AppTokens.textFor(context),
                ),
              ),
              const Spacer(),
              AppIconButton(
                icon: LucideIcons.rotate_ccw,
                onTap: onResend,
              ),
              const SizedBox(width: AppTokens.space8),
              AppIconButton(
                icon: LucideIcons.trash,
                onTap: onRemove,
              ),
              const SizedBox(width: AppTokens.space8),
              AppIconButton(
                icon: LucideIcons.file_x,
                onTap: onDelete,
                glow: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
