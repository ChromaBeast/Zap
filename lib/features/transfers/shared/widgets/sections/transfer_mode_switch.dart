import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';

/// Pill segmented control (Auto / Nearby / Internet) from the Mode Switch
/// component: sunken track, raised white thumb on the selected option.
class TransferModeSwitch extends StatelessWidget {
  const TransferModeSwitch({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final TransferSendMode mode;
  final ValueChanged<TransferSendMode> onChanged;

  static IconData _iconFor(TransferSendMode value) => switch (value) {
        TransferSendMode.auto => LucideIcons.zap,
        TransferSendMode.local => LucideIcons.wifi,
        TransferSendMode.remote => LucideIcons.globe,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.rFull),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: Row(children: [
        for (final value in TransferSendMode.values) ...[
          if (value != TransferSendMode.values.first) const SizedBox(width: 4),
          Expanded(child: _option(context, value)),
        ],
      ]),
    );
  }

  Widget _option(BuildContext context, TransferSendMode value) {
    final selected = value == mode;
    final iconColor =
        selected ? AppTokens.signalBlue : AppTokens.tertiaryTextFor(context);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: selected
              ? AppTokens.elevatedSurfaceFor(context)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTokens.rFull),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: selected ? null : () => onChanged(value),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_iconFor(value), size: 18, color: iconColor),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    value.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTokens.bodyMd.copyWith(
                      fontWeight: FontWeight.w500,
                      color: selected
                          ? AppTokens.textFor(context)
                          : AppTokens.mutedTextFor(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
