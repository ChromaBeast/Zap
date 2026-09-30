part of 'send_target_picker_sheet.dart';

class _TargetAvatarButton extends StatelessWidget {
  const _TargetAvatarButton(
      {required this.avatar,
      required this.label,
      required this.onTap,
      required this.subtitle});
  final Widget avatar;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          focusColor: AppTokens.signalBlue.withValues(alpha: 0.16),
          onTap: onTap,
          child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                avatar,
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(subtitle,
                          style: TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: AppTokens.mutedTextFor(context))),
                    ])),
                const Icon(Icons.chevron_right_rounded),
              ])),
        ),
      );
}
