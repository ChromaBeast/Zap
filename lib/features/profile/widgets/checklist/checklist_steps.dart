import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/models/setup_item.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_completed_tile.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_pending_tile.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// The whole checklist: one progress line, the steps still to do, and the
/// finished ones folded under "Done (N)".
class ChecklistSteps extends StatelessWidget {
  final List<SetupItem> items;
  final VoidCallback onRefresh;

  const ChecklistSteps({
    super.key,
    required this.items,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final pending = items.where((item) => !item.complete).toList();
    final done = items.where((item) => item.complete).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _ProgressLine(doneCount: done.length, totalCount: items.length),
        if (pending.isNotEmpty) ...[
          const SizedBox(height: AppTokens.space12),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: AppTokens.space4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final item in pending)
                  ChecklistPendingTile(item: item, onCompleted: onRefresh),
              ],
            ),
          ),
        ],
        if (done.isNotEmpty) ...[
          const SizedBox(height: AppTokens.space16),
          _DoneSection(items: done),
        ],
      ],
    );
  }
}

class _ProgressLine extends StatelessWidget {
  final int doneCount;
  final int totalCount;

  const _ProgressLine({required this.doneCount, required this.totalCount});

  @override
  Widget build(BuildContext context) {
    final allDone = totalCount > 0 && doneCount >= totalCount;
    final text = allDone
        ? AppCopy.text('uiChecklistAllActive')
        : AppCopy.text('ui917dae9', ['$doneCount', '$totalCount']);
    final color = allDone
        ? AppTokens.successFor(context)
        : AppTokens.mutedTextFor(context);
    final label = Text(
      text,
      style: AppTokens.bodyMd.copyWith(
        color: allDone ? AppTokens.textFor(context) : color,
        fontWeight: FontWeight.w600,
        fontFeatures: AppTokens.tabularNums,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.space4),
      child: allDone
          ? Row(
              children: [
                Icon(LucideIcons.circle_check, size: 18, color: color),
                const SizedBox(width: AppTokens.space8),
                Expanded(child: label),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                label,
                const SizedBox(height: AppTokens.space8),
                _StepSegments(doneCount: doneCount, totalCount: totalCount),
              ],
            ),
    );
  }
}

/// One short segment per step, filled for each finished one. Reads at a
/// glance without a percentage or a ring.
class _StepSegments extends StatelessWidget {
  final int doneCount;
  final int totalCount;

  const _StepSegments({required this.doneCount, required this.totalCount});

  @override
  Widget build(BuildContext context) {
    final filled = AppTokens.progressFor(context);
    final track = AppTokens.subtleBorderFor(context);
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < totalCount; i++) ...[
            if (i > 0) const SizedBox(width: AppTokens.space4),
            Expanded(
              child: Container(
                key: ValueKey('checklist-segment-$i'),
                height: 6,
                decoration: BoxDecoration(
                  color: i < doneCount ? filled : track,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Finished steps stay out of the way until the user asks for them.
class _DoneSection extends StatefulWidget {
  final List<SetupItem> items;

  const _DoneSection({required this.items});

  @override
  State<_DoneSection> createState() => _DoneSectionState();
}

class _DoneSectionState extends State<_DoneSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final muted = AppTokens.mutedTextFor(context);
    final label = '${AppCopy.text('ui8dd31791')} (${widget.items.length})';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          expanded: _expanded,
          child: InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(AppTokens.r12),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space4,
                vertical: AppTokens.space8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: AppTokens.bodyMd.copyWith(
                        color: muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: AppMotion.moveFor(context, AppMotion.quick),
                    child: Icon(
                      LucideIcons.chevron_down,
                      size: 20,
                      color: muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: AppMotion.moveFor(context, AppMotion.quick),
          alignment: Alignment.topCenter,
          child: _expanded
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final item in widget.items)
                      ChecklistCompletedTile(item: item),
                  ],
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
