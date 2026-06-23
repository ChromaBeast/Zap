import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class ZapBottomSheet extends StatelessWidget {
  final String? title;
  final Widget child;
  final List<Widget>? actions;
  final bool handle;

  const ZapBottomSheet({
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
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      backgroundColor: Colors.transparent,
      builder: (context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: ZapMotion.normal,
        curve: ZapMotion.spring,
        builder: (context, value, child) => Transform.translate(
          offset: Offset(0, 28 * (1 - value)),
          child: Opacity(opacity: value.clamp(0, 1), child: child),
        ),
        child: ZapBottomSheet(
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
    return Container(
      decoration: BoxDecoration(
        color: ZapTokens.cardFor(context),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(ZapTokens.r32),
        ),
        boxShadow: ZapTokens.shadowMd,
      ),
      padding: EdgeInsets.only(
        top: ZapTokens.space16,
        left: ZapTokens.space16,
        right: ZapTokens.space16,
        bottom: MediaQuery.of(context).viewInsets.bottom + ZapTokens.space24,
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
                  color: ZapTokens.elevatedFor(context),
                  borderRadius: BorderRadius.circular(ZapTokens.rFull),
                ),
              ),
            ),
            const SizedBox(height: ZapTokens.space16),
          ],
          if (title != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title!,
                  style: ZapTokens.titleLg.copyWith(
                    color: ZapTokens.textFor(context),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  icon: const Icon(LucideIcons.x, size: 20),
                  color: ZapTokens.mutedTextFor(context),
                  onPressed: () => Navigator.pop(context),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: ZapTokens.space16),
          ],
          Flexible(child: SingleChildScrollView(child: child)),
          if (actions != null && actions!.isNotEmpty) ...[
            const SizedBox(height: ZapTokens.space24),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: ZapTokens.space12,
              runSpacing: ZapTokens.space8,
              children: actions!,
            ),
          ],
        ],
      ),
    );
  }
}
