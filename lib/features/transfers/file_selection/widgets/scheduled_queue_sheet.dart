import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/services/targets/send_schedule_preset_service.dart';
import 'package:zap/shared/state/app_runtime.dart';

void showScheduledQueueSheet(BuildContext context) {
  if (!Zap.isRegistered<SendSchedulePresetService>()) return;
  ZapBottomSheet.show<void>(
    context: context,
    title: 'Scheduled Queue',
    child: const ScheduledQueueSheet(),
    isScrollControlled: true,
  );
}

class ScheduledQueueSheet extends StatelessWidget {
  const ScheduledQueueSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final service = Zap.find<SendSchedulePresetService>();
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: Zap.height * 0.62),
      child: AppSignalBuilder(() {
        if (service.scheduled.isEmpty) {
          return const SizedBox(
            height: 180,
            child: ZapEmptyState(
              iconData: LucideIcons.calendarClock,
              headline: 'No scheduled sends',
              subtext: 'Scheduled transfers will appear here.',
            ),
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: ZapButton(
                label: 'Clear done',
                icon: LucideIcons.checkCheck,
                variant: ZapButtonVariant.ghost,
                size: ZapButtonSize.sm,
                onTap: service.clearTerminalScheduled,
              ),
            ),
            const SizedBox(height: ZapTokens.space8),
            for (final item in service.scheduled) ...[
              _ScheduledQueueCard(
                item: item,
                actions: _actions(service, item),
              ),
              const SizedBox(height: ZapTokens.space8),
            ],
          ],
        );
      }),
    );
  }

  List<Widget> _actions(
    SendSchedulePresetService service,
    ScheduledSendItem item,
  ) {
    if (item.canRetry) {
      return [
        ZapIconButton(
          tooltip: 'Retry',
          icon: LucideIcons.refreshCcw,
          onTap: () => service.retryScheduled(item.id),
          size: 40,
        ),
        _deleteButton(service, item),
      ];
    }
    if (item.canCancel) {
      return [
        ZapIconButton(
          tooltip: 'Cancel',
          icon: LucideIcons.x,
          onTap: () => service.cancelScheduled(item.id),
          size: 40,
        ),
      ];
    }
    return [_deleteButton(service, item)];
  }

  Widget _deleteButton(
    SendSchedulePresetService service,
    ScheduledSendItem item,
  ) {
    return ZapIconButton(
      tooltip: 'Delete',
      icon: LucideIcons.trash2,
      onTap: () => service.deleteScheduled(item.id),
      size: 40,
    );
  }
}

class _ScheduledQueueCard extends StatelessWidget {
  const _ScheduledQueueCard({
    required this.item,
    required this.actions,
  });

  final ScheduledSendItem item;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return ZapCard(
      elevated: true,
      padding: const EdgeInsets.all(ZapTokens.space12),
      child: Row(
        children: [
          ZapFileGlyph(size: 38, glow: item.canRetry),
          const SizedBox(width: ZapTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ZapTokens.titleMd.copyWith(
                    color: ZapTokens.textFor(context),
                  ),
                ),
                const SizedBox(height: ZapTokens.space4),
                Text(
                  _queueSubtitle(item),
                  style: ZapTokens.bodyMd.copyWith(
                    color: ZapTokens.mutedTextFor(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: ZapTokens.space8),
          Wrap(children: actions),
        ],
      ),
    );
  }
}

String _queueSubtitle(ScheduledSendItem item) {
  final failure = item.failureReason;
  final detail = failure == null || failure.isEmpty ? '' : ' - $failure';
  return '${item.fileCount} file(s) - ${item.status.label} - '
      '${item.runAt.toLocal()}$detail';
}
