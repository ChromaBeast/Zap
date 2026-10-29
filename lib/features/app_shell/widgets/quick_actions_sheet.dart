import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/features/transfers/shared/widgets/text_share_composer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';

/// The single "Share" menu behind the nav bar's primary button: every way to
/// send or receive starts here, with the same names and icons as Home.
class QuickActionsSheet extends ConsumerWidget {
  const QuickActionsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (context) => const QuickActionsSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void close() => Navigator.pop(context);

    return AppBottomSheet(
      title: AppCopy.text('ui4f856dd8'),
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppTokens.space16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ShareActionTile(
              icon: LucideIcons.arrow_up_right,
              title: AppCopy.text('ui34f48578'),
              subtitle: AppCopy.text('ui4da23db0'),
              primary: true,
              onTap: () {
                close();
                ref.read(remoteShareWorkflowProvider).beginUnifiedSendFlow();
              },
            ),
            _ShareActionTile(
              icon: LucideIcons.file_text,
              title: AppCopy.text('ui8f185e21'),
              subtitle: AppCopy.text('ui6bbd49b1'),
              onTap: () {
                close();
                TextShareComposer.show(Zap.context ?? context);
              },
            ),
            _ShareActionTile(
              icon: LucideIcons.arrow_down_left,
              title: AppCopy.text('ui2e823442'),
              subtitle: AppCopy.text('uic4e23f84'),
              onTap: () {
                close();
                Zap.toNamed(AppRoutes.showQr);
              },
            ),
            if (CapabilityDetector.hasCameraSupport())
              _ShareActionTile(
                icon: LucideIcons.qr_code,
                title: AppCopy.text('ui334aaf1b'),
                subtitle: AppCopy.text('ui3bc0e3b7'),
                onTap: () {
                  close();
                  Zap.toNamed(AppRoutes.scanQr);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ShareActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool primary;

  const _ShareActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    final accent =
        primary ? AppTokens.signalBlue : AppTokens.mutedTextFor(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space8),
      child: Material(
        color: primary
            ? AppTokens.signalBlue.withValues(alpha: 0.12)
            : AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          focusColor: AppTokens.signalBlue.withValues(alpha: 0.2),
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.space12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: primary
                        ? AppTokens.signalBlue
                        : accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppTokens.r12),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon,
                      color: primary ? Colors.white : accent, size: 20),
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTokens.titleMd
                              .copyWith(color: AppTokens.textFor(context))),
                      Text(subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTokens.bodyMd.copyWith(
                              color: AppTokens.mutedTextFor(context))),
                    ],
                  ),
                ),
                Icon(LucideIcons.chevron_right, size: 18, color: accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
