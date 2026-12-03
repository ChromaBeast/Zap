import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/features/transfers/shared/widgets/sections/transfer_mode_switch.dart';

/// How a send connects. Auto is the default and needs no decision, so it
/// shows as one quiet line with a "Change" link; the Auto/Nearby/Internet
/// switch appears only once the user asks for it or has picked another mode.
class TransferModeSelector extends StatefulWidget {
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
  State<TransferModeSelector> createState() => _TransferModeSelectorState();
}

class _TransferModeSelectorState extends State<TransferModeSelector> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final muted = AppTokens.mutedTextFor(context);
    if (!CapabilityDetector.hasLanTransportSupport()) {
      return Text(AppCopy.text('uid4e6f803'),
          style: AppTokens.bodyMd.copyWith(color: muted));
    }
    final mode = widget.mode;
    if (mode == TransferSendMode.auto && !_expanded) {
      return _CompactModeRow(onChange: () => setState(() => _expanded = true));
    }
    final accent = AppTokens.accentFor(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(AppCopy.text('ui62fda38d'),
              style: AppTokens.titleLg
                  .copyWith(color: AppTokens.textFor(context))),
        ),
        const SizedBox(height: 10),
        TransferModeSwitch(mode: mode, onChanged: widget.onChanged),
        const SizedBox(height: 10),
        Text(mode.description,
            style: AppTokens.bodyMd.copyWith(color: muted, height: 1.5)),
        if (mode == TransferSendMode.local)
          Padding(
            padding: const EdgeInsets.only(top: AppTokens.space4),
            child: Wrap(spacing: 8, children: [
              if (widget.onRetryDiscovery != null)
                TextButton.icon(
                    onPressed: widget.onRetryDiscovery,
                    style: TextButton.styleFrom(foregroundColor: accent),
                    icon: const Icon(LucideIcons.refresh_cw, size: 16),
                    label: Text(AppCopy.text('uiafa6c0a3'))),
              TextButton(
                  onPressed: () => widget.onChanged(TransferSendMode.remote),
                  style: TextButton.styleFrom(foregroundColor: accent),
                  child: Text(AppCopy.text('ui4b91d34b'))),
            ]),
          ),
      ],
    );
  }
}

class _CompactModeRow extends StatelessWidget {
  const _CompactModeRow({required this.onChange});

  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final muted = AppTokens.mutedTextFor(context);
    return Row(children: [
      Icon(LucideIcons.zap, size: 16, color: muted),
      const SizedBox(width: AppTokens.space8),
      Expanded(
        child: Text(
          AppCopy.text('uiModeAutoSummary'),
          style: AppTokens.bodyMd.copyWith(color: muted),
        ),
      ),
      TextButton(
        onPressed: onChange,
        style:
            TextButton.styleFrom(foregroundColor: AppTokens.accentFor(context)),
        child: Text(AppCopy.text('uia1de2fdd')),
      ),
    ]);
  }
}
