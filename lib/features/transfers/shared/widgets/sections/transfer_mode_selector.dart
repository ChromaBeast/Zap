import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';

class TransferModeSelector extends StatelessWidget {
  const TransferModeSelector({
    super.key,
    required this.mode,
    required this.onChanged,
    this.onRetryDiscovery,
  });

  final TransferSendMode mode;
  final ValueChanged<TransferSendMode> onChanged;
  final VoidCallback? onRetryDiscovery;

  @override
  Widget build(BuildContext context) {
    if (!CapabilityDetector.hasLanTransportSupport()) {
      return const Text(
          'Share with your devices and friends over the internet.');
    }
    return Material(
        type: MaterialType.transparency,
        child: ExpansionTile(
          title: Text(AppCopy.text('ui62fda38d')),
          subtitle: Text('${mode.label} · ${mode.description}'),
          initiallyExpanded: mode != TransferSendMode.auto,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<TransferSendMode>(
                    style: ButtonStyle(
                      backgroundColor:
                          WidgetStateProperty.resolveWith((states) {
                        return states.contains(WidgetState.selected)
                            ? AppTokens.primaryDark
                            : Colors.transparent;
                      }),
                      foregroundColor:
                          WidgetStateProperty.resolveWith((states) {
                        return states.contains(WidgetState.selected)
                            ? Colors.white
                            : AppTokens.textFor(context);
                      }),
                      side: WidgetStatePropertyAll(
                        BorderSide(color: AppTokens.mutedTextFor(context)),
                      ),
                    ),
                    segments: [
                      ButtonSegment(
                          value: TransferSendMode.auto,
                          label: Text(TransferSendMode.auto.label)),
                      ButtonSegment(
                          value: TransferSendMode.local,
                          label: Text(TransferSendMode.local.label)),
                      ButtonSegment(
                          value: TransferSendMode.remote,
                          label: Text(TransferSendMode.remote.label)),
                    ],
                    selected: {mode},
                    showSelectedIcon: false,
                    onSelectionChanged: (selection) =>
                        onChanged(selection.single),
                  ),
                ),
                const SizedBox(height: AppTokens.space8),
                if (mode == TransferSendMode.local)
                  Wrap(spacing: 8, children: [
                    if (onRetryDiscovery != null)
                      TextButton.icon(
                          onPressed: onRetryDiscovery,
                          icon: const Icon(LucideIcons.refresh_cw),
                          label: Text(AppCopy.text('uiafa6c0a3'))),
                    TextButton(
                        onPressed: () => onChanged(TransferSendMode.remote),
                        child: Text(AppCopy.text('ui4b91d34b'))),
                  ]),
              ],
            )
          ],
        ));
  }
}
