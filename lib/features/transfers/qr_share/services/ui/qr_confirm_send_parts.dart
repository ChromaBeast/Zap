part of '../qr_module_manager.dart';

/// Blue send tile above a left-aligned dialog title.
class _ConfirmSendTitle extends StatelessWidget {
  const _ConfirmSendTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppTokens.signalBlue.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(LucideIcons.send,
              size: 22, color: AppTokens.accentFor(context)),
        ),
        const SizedBox(height: AppTokens.space16),
        Text(
          title,
          style: AppTokens.titleLg.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppTokens.textFor(context),
          ),
        ),
      ],
    );
  }
}

/// Warning copy plus a raised box listing the scanned device and user.
class _ConfirmSendDetails extends StatelessWidget {
  const _ConfirmSendDetails({required this.lines});

  final List<(IconData, String)> lines;

  @override
  Widget build(BuildContext context) {
    final muted = AppTokens.mutedTextFor(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppCopy.text('ui86b3c8a8'),
          style: AppTokens.bodyMd.copyWith(color: muted),
        ),
        const SizedBox(height: AppTokens.space12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppTokens.space12),
          decoration: BoxDecoration(
            color: AppTokens.cardFor(context),
            borderRadius: BorderRadius.circular(AppTokens.r12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < lines.length; i++) ...[
                if (i > 0) const SizedBox(height: AppTokens.space8),
                Row(
                  children: [
                    Icon(lines[i].$1, size: 16, color: muted),
                    const SizedBox(width: AppTokens.space8),
                    Expanded(
                      child: Text(
                        lines[i].$2,
                        style: AppTokens.bodyMd.copyWith(
                          fontSize: 13,
                          color: AppTokens.textFor(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
