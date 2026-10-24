import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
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
          title: Text(AppCopy.text('uiaff0c27f')),
          subtitle: Text(mode == TransferSendMode.auto
              ? AppCopy.text('ui1b4eb2a')
              : mode.description),
          initiallyExpanded: mode != TransferSendMode.auto,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppCopy.text('ui9ea4ff9'),
                    style: AppTokens.titleMd.copyWith(
                      color: AppTokens.textFor(context),
                    )),
                const SizedBox(height: 12),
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
                          label: Text(AppCopy.text('ui126befb6'))),
                      ButtonSegment(
                          value: TransferSendMode.local,
                          label: Text(AppCopy.text('ui28b223a8'))),
                      ButtonSegment(
                          value: TransferSendMode.remote,
                          label: Text(AppCopy.text('uida0f373'))),
                    ],
                    selected: {mode},
                    showSelectedIcon: false,
                    onSelectionChanged: (selection) =>
                        onChanged(selection.single),
                  ),
                ),
                const SizedBox(height: 8),
                Text(mode.description,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: AppTokens.mutedTextFor(context),
                    )),
                if (mode == TransferSendMode.local)
                  Wrap(spacing: 8, children: [
                    if (onRetryDiscovery != null)
                      TextButton.icon(
                          onPressed: onRetryDiscovery,
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text(AppCopy.text('uiafa6c0a3'))),
                    TextButton(
                        onPressed: () => onChanged(TransferSendMode.remote),
                        child: Text(AppCopy.text('ui37c9f0fa'))),
                  ]),
              ],
            )
          ],
        ));
  }
}
