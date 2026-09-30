import 'package:flutter/material.dart';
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
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Connection',
              style: AppTokens.titleMd.copyWith(
                color: AppTokens.textFor(context),
              )),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<TransferSendMode>(
              segments: const [
                ButtonSegment(
                    value: TransferSendMode.auto, label: Text('Auto')),
                ButtonSegment(
                    value: TransferSendMode.local, label: Text('Local')),
                ButtonSegment(
                    value: TransferSendMode.remote, label: Text('Remote')),
              ],
              selected: {mode},
              showSelectedIcon: false,
              onSelectionChanged: (selection) => onChanged(selection.single),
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
                    label: const Text('Retry discovery')),
              TextButton(
                  onPressed: () => onChanged(TransferSendMode.remote),
                  child: const Text('Use Remote')),
            ]),
        ],
      );
}
