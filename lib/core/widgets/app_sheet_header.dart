import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/l10n/app_copy.dart';

/// Sheet/dialog header: 22/700 title with a round close button.
class AppSheetHeader extends StatelessWidget {
  final String title;

  const AppSheetHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTokens.displayMd.copyWith(
              color: AppTokens.textFor(context),
            ),
          ),
        ),
        const SizedBox(width: AppTokens.space12),
        AppSheetCloseButton(onPressed: () => Navigator.pop(context)),
      ],
    );
  }
}

/// 36px round close button on the raised fill, with a 48px hit target.
class AppSheetCloseButton extends StatelessWidget {
  final VoidCallback onPressed;

  const AppSheetCloseButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: IconButton(
        tooltip: AppCopy.text('uicd86acc3'),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        onPressed: onPressed,
        icon: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppTokens.elevatedFor(context),
            shape: BoxShape.circle,
          ),
          child: Icon(
            LucideIcons.x,
            size: 18,
            color: AppTokens.mutedTextFor(context),
          ),
        ),
      ),
    );
  }
}
