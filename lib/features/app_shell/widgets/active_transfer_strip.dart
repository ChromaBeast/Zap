import 'package:zap/core/theme/app_directional_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/features/transfers/shared/widgets/common/home_icon_tile.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_aggregate.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_source.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/state/zap.dart';

/// Compact progress for running transfers, docked above the navigation on
/// tabs that do not already list them. Tapping it opens Home's full list.
///
/// It stays mounted while hidden so it can warn iOS users, once per session,
/// to keep the app open as soon as a transfer starts rather than after they
/// have already left.
bool _warnedThisSession = false;

class ActiveTransferStrip extends StatefulWidget {
  const ActiveTransferStrip({
    super.key,
    required this.visible,
    required this.onOpen,
    this.isIOS,
  });

  final bool visible;
  final VoidCallback onOpen;

  /// Overrides platform detection in tests.
  final bool? isIOS;

  @visibleForTesting
  static void resetWarning() => _warnedThisSession = false;

  @override
  State<ActiveTransferStrip> createState() => _ActiveTransferStripState();
}

class _ActiveTransferStripState extends State<ActiveTransferStrip> {
  int _lastRunning = 0;

  void _maybeWarn(int running) {
    final started = _lastRunning == 0 && running > 0;
    _lastRunning = running;
    if (!started || _warnedThisSession) return;
    if (!(widget.isIOS ?? AppPlatform.isIOS)) return;
    _warnedThisSession = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => AppToast.info(
          AppCopy.text('ui502b7d7a'),
          detail: AppCopy.text('ui1aed6aaa'),
        ));
  }

  @override
  Widget build(BuildContext context) {
    if (!activeTransferSourcesReady()) return const SizedBox.shrink();
    return AppSignalBuilder(() {
      final running = (collectActiveTransfers() ?? const <ActiveTransfer>[])
          .where((transfer) => !transfer.phase.isTerminal)
          .toList(growable: false);
      _maybeWarn(running.length);
      if (!widget.visible || running.isEmpty) return const SizedBox.shrink();
      return _StripBody(transfers: running, onOpen: widget.onOpen);
    });
  }
}

class _StripBody extends StatelessWidget {
  const _StripBody({required this.transfers, required this.onOpen});

  final List<ActiveTransfer> transfers;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final progress = TransferAggregate.of(transfers).progress;
    final single = transfers.length == 1 ? transfers.single : null;
    final title =
        single?.fileName ?? AppCopy.text('uif61870e7', ['${transfers.length}']);
    final icon = single == null || !single.isDownload
        ? LucideIcons.arrow_up_right
        : LucideIcons.arrow_down_left;

    final sem = _StripSemantics.of(title, single, progress);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppTokens.space16, 0, AppTokens.space16, AppTokens.space8),
      child: Stack(
        children: [
          Semantics(
            liveRegion: true,
            label: sem.liveText,
            child: const SizedBox.shrink(),
          ),
          Semantics(
            container: true,
            button: true,
            label: sem.label,
            value: '${sem.percent}%',
            onTap: onOpen,
            excludeSemantics: true,
            child: Material(
              color: HomeToneColors.tint(context, HomeTone.blue),
              borderRadius: BorderRadius.circular(AppTokens.r16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onOpen,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: AppTokens.space12),
                      child: _StripRow(
                          icon: icon, title: title, status: sem.phaseText),
                    ),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 3,
                      color: AppTokens.progressFor(context),
                      backgroundColor: AppTokens.progressFor(context)
                          .withValues(alpha: 0.16),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Screen-reader strings for the strip. [liveText] changes only on phase
/// changes and 25% steps so the live region does not announce every tick.
class _StripSemantics {
  const _StripSemantics(
      this.phaseText, this.percent, this.label, this.liveText);

  factory _StripSemantics.of(
      String title, ActiveTransfer? single, double progress) {
    final percent = (progress * 100).round();
    final phased =
        single != null && single.phase != TransferUiPhase.transferring;
    final phaseText = phased ? single.phase.label : '$percent%';
    return _StripSemantics(
      phaseText,
      percent,
      '$title, $phaseText',
      phased
          ? '$title, ${single.phase.label}'
          : '$title, ${(progress * 4).floor() * 25}%',
    );
  }

  final String phaseText;
  final int percent;
  final String label;
  final String liveText;
}

class _StripRow extends StatelessWidget {
  const _StripRow(
      {required this.icon, required this.title, required this.status});

  final IconData icon;
  final String title;
  final String status;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTokens.accentFor(context)),
        const SizedBox(width: AppTokens.space12),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTokens.titleMd.copyWith(
              color: AppTokens.textFor(context),
            ),
          ),
        ),
        const SizedBox(width: AppTokens.space8),
        Text(
          status,
          style:
              AppTokens.bodyMd.copyWith(color: AppTokens.mutedTextFor(context)),
        ),
        const SizedBox(width: AppTokens.space4),
        Icon(AppDirectionalIcons.chevronRight,
            size: 16, color: AppTokens.mutedTextFor(context)),
      ],
    );
  }
}
