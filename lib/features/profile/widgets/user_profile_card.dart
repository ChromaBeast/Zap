import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

/// Profile hero: large avatar, Display M name, muted handle and email lines
/// and a compact secondary "Edit" button. Stacks centred on phones and lays
/// out as a row on wide screens, where [trailing] (e.g. log out) sits beside
/// it.
class UserProfileCard extends StatelessWidget {
  final String name;

  /// Muted lines under the name, such as "@handle" and the email, one each.
  final List<String> details;
  final String? imageUrl;
  final VoidCallback onTap;
  final Widget? trailing;

  const UserProfileCard({
    super.key,
    required this.name,
    this.details = const [],
    this.imageUrl,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r28),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      padding: const EdgeInsets.all(AppTokens.space24),
      child: LayoutBuilder(builder: (context, constraints) {
        final wide = constraints.maxWidth >= 560;
        final avatar = AppAvatar(
          imageUrl: imageUrl,
          initials: avatarInitials(name),
          size: wide ? 72 : 88,
        );
        final editButton = AppButton(
          // Phones follow Figma's "Edit profile"; the side-by-side layout
          // is too tight for the longer label at large text sizes.
          label: AppCopy.text(wide ? 'uic2c76cb1' : 'ui6c31e08c'),
          icon: Icons.person_outline_rounded,
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.sm,
          onTap: onTap,
        );
        if (!wide) {
          return Column(
            children: [
              avatar,
              const SizedBox(height: AppTokens.space16),
              ..._identity(context, TextAlign.center),
              const SizedBox(height: AppTokens.space16),
              editButton,
            ],
          );
        }
        return Row(
          children: [
            avatar,
            const SizedBox(width: AppTokens.space20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _identity(context, TextAlign.start),
              ),
            ),
            const SizedBox(width: AppTokens.space16),
            editButton,
            if (trailing != null) ...[
              const SizedBox(width: AppTokens.space12),
              trailing!,
            ],
          ],
        );
      }),
    );
  }

  List<Widget> _identity(BuildContext context, TextAlign align) => [
        Text(
          name,
          textAlign: align,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTokens.displayMd.copyWith(
            color: AppTokens.textFor(context),
          ),
        ),
        if (details.isNotEmpty) const SizedBox(height: AppTokens.space4),
        for (final line in details)
          Text(
            line,
            textAlign: align,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.mutedTextFor(context),
            ),
          ),
      ];
}
