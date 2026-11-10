import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/features/transfers/shared/widgets/sections/transfer_mode_switch.dart';

/// "How it connects": header, Auto/Nearby/Internet pill switch, and a one-line
/// explanation of the selected mode.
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
    final muted = AppTokens.mutedTextFor(context);
    if (!CapabilityDetector.hasLanTransportSupport()) {
      return Text('Share with your devices and friends over the internet.',
          style: AppTokens.bodyMd.copyWith(color: muted));
    }
    final accent = AppTokens.accentFor(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(AppCopy.text('ui62fda38d'),
                  style: AppTokens.titleLg
                      .copyWith(color: AppTokens.textFor(context))),
            ),
          ),
          Tooltip(
            message: mode.description,
            child: Icon(LucideIcons.info,
                size: 18, color: AppTokens.tertiaryTextFor(context)),
          ),
        ]),
        const SizedBox(height: 10),
        TransferModeSwitch(mode: mode, onChanged: onChanged),
        const SizedBox(height: 10),
        Text(mode.description,
            style: AppTokens.bodyMd.copyWith(color: muted, height: 1.5)),
        if (mode == TransferSendMode.local)
          Padding(
            padding: const EdgeInsets.only(top: AppTokens.space4),
            child: Wrap(spacing: 8, children: [
              if (onRetryDiscovery != null)
                TextButton.icon(
                    onPressed: onRetryDiscovery,
                    style: TextButton.styleFrom(foregroundColor: accent),
                    icon: const Icon(LucideIcons.refresh_cw, size: 16),
                    label: Text(AppCopy.text('uiafa6c0a3'))),
              TextButton(
                  onPressed: () => onChanged(TransferSendMode.remote),
                  style: TextButton.styleFrom(foregroundColor: accent),
                  child: Text(AppCopy.text('ui4b91d34b'))),
            ]),
          ),
      ],
    );
  }
}
