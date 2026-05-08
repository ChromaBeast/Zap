import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/transfers/shared/services/targets/send_schedule_preset_service.dart';

void showScheduledQueueSheet(BuildContext context) {
  if (!AppResources.isRegistered<SendSchedulePresetService>()) return;
  AppResources.bottomSheet(
    const ScheduledQueueSheet(),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
  );
}

class ScheduledQueueSheet extends StatelessWidget {
  const ScheduledQueueSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final service = AppResources.find<SendSchedulePresetService>();
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: AppResources.height * 0.75),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(16),
        child: AppSignalBuilder(() {
          if (service.scheduled.isEmpty) {
            return const SizedBox(
              height: 140,
              child: Center(child: Text('No scheduled sends')),
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Scheduled Queue',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  TextButton(
                    onPressed: service.clearTerminalScheduled,
                    child: const Text('Clear done'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: service.scheduled.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = service.scheduled[index];
                    return ListTile(
                      leading: const Icon(Icons.schedule_send_rounded),
                      title: Text(item.label),
                      subtitle: Text(_queueSubtitle(item)),
                      trailing: Wrap(children: _actions(service, item)),
                    );
                  },
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  List<Widget> _actions(
    SendSchedulePresetService service,
    ScheduledSendItem item,
  ) {
    if (item.canRetry) {
      return [
        IconButton(
          tooltip: 'Retry',
          icon: const Icon(Icons.refresh_rounded),
          onPressed: () => service.retryScheduled(item.id),
        ),
        _deleteButton(service, item),
      ];
    }
    if (item.canCancel) {
      return [
        IconButton(
          tooltip: 'Cancel',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => service.cancelScheduled(item.id),
        ),
      ];
    }
    return [_deleteButton(service, item)];
  }

  Widget _deleteButton(
    SendSchedulePresetService service,
    ScheduledSendItem item,
  ) {
    return IconButton(
      tooltip: 'Delete',
      icon: const Icon(Icons.delete_outline_rounded),
      onPressed: () => service.deleteScheduled(item.id),
    );
  }
}

String _queueSubtitle(ScheduledSendItem item) {
  final failure = item.failureReason;
  final detail = failure == null || failure.isEmpty ? '' : ' - $failure';
  return '${item.fileCount} file(s) - ${item.status.label} - '
      '${item.runAt.toLocal()}$detail';
}
