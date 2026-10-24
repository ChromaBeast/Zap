import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_dialog_surface.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class AppBottomSheet extends StatelessWidget {
  final String? title;
  final Widget child;
  final List<Widget>? actions;
  final bool handle;

  const AppBottomSheet({
    super.key,
    this.title,
    required this.child,
    this.actions,
    this.handle = true,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    String? title,
    required Widget child,
    List<Widget>? actions,
    bool isScrollControlled = false,
    bool handle = true,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktopPlatform =
        Theme.of(context).platform == TargetPlatform.windows ||
            Theme.of(context).platform == TargetPlatform.linux ||
            Theme.of(context).platform == TargetPlatform.macOS;
    final useDialog = isDesktopPlatform || appUsesTwoPaneLayout(width);

    if (useDialog) {
      return showDialog<T>(
        context: context,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: appSheetMaxWidth(context)),
            child: AppDialogSurface(
              title: title,
              actions: actions,
              child: child,
            ),
          ),
        ),
      );
    }

    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      backgroundColor: Colors.transparent,
      builder: (context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: AppMotion.fadeFor(context, AppMotion.normal),
        curve: AppMotion.sheet,
        builder: (context, value, child) => Transform.translate(
          offset: AppMotion.offsetFor(
            context,
            Offset(0, 24 * (1 - value)),
          ),
          child: Opacity(
            opacity: AppMotion.isReduced(context) ? 1 : value.clamp(0, 1),
            child: child,
          ),
        ),
        child: AppBottomSheet(
          title: title,
          actions: actions,
          handle: handle,
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: appSheetMaxWidth(context)),
        child: _buildSurface(context),
      ),
    );
  }

  Widget _buildSurface(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppTokens.r32),
        ),
        boxShadow: AppTokens.shadowMd,
      ),
      padding: EdgeInsets.only(
        top: AppTokens.space16,
        left: AppTokens.space16,
        right: AppTokens.space16,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppTokens.space24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (handle) ...[
            Center(
              child: Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTokens.elevatedFor(context),
                  borderRadius: BorderRadius.circular(AppTokens.rFull),
                ),
              ),
            ),
            const SizedBox(height: AppTokens.space16),
          ],
          if (title != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title!,
                    style: AppTokens.titleLg.copyWith(
                      color: AppTokens.textFor(context),
                    ),
                  ),
                ),
                SizedBox(
                  width: 44,
                  height: 44,
                  child: IconButton(
                    tooltip: AppCopy.text('uicd86acc3'),
                    icon: const Icon(LucideIcons.x, size: 20),
                    color: AppTokens.mutedTextFor(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space16),
          ],
          Flexible(child: SingleChildScrollView(child: child)),
          if (actions != null && actions!.isNotEmpty) ...[
            const SizedBox(height: AppTokens.space24),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppTokens.space12,
              runSpacing: AppTokens.space8,
              children: actions!,
            ),
          ],
        ],
      ),
    );
  }
}
