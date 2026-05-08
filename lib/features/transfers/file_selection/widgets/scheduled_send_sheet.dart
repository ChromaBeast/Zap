import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/transfers/file_selection/widgets/scheduled_send_sheet_parts.dart';
import 'package:zap/features/transfers/file_selection/widgets/scheduled_send_targets.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/targets/send_schedule_preset_service.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

Future<void> showScheduledSendSheet(
  BuildContext context,
  RemoteShareWorkflow controller,
) {
  if (!AppResources.isRegistered<SendSchedulePresetService>()) {
    AppToast.error('Scheduling unavailable');
    return Future.value();
  }
  return AppResources.bottomSheet(
    ScheduledSendSheet(controller: controller),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
  );
}

class ScheduledSendSheet extends StatefulWidget {
  const ScheduledSendSheet({super.key, required this.controller});

  final RemoteShareWorkflow controller;

  @override
  State<ScheduledSendSheet> createState() => _ScheduledSendSheetState();
}

class _ScheduledSendSheetState extends State<ScheduledSendSheet> {
  final _labelController = TextEditingController(text: 'Scheduled send');
  DateTime _date = DateTime.now().add(const Duration(minutes: 10));
  TimeOfDay _time = TimeOfDay.fromDateTime(
    DateTime.now().add(const Duration(minutes: 10)),
  );
  String? _targetId;

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final targets = scheduleTargets(widget.controller);
    final selected = targets.firstWhereOrNull((item) => item.id == _targetId);
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: AppResources.height * 0.86),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: ScheduleSheetHandle(color: theme.dividerColor)),
            const SizedBox(height: 16),
            Text('Schedule Send', style: theme.textTheme.titleLarge),
            const SizedBox(height: 6),
            Text('${widget.controller.selectedFiles.length} file(s) ready'),
            const SizedBox(height: 16),
            TextField(
              controller: _labelController,
              decoration: const InputDecoration(labelText: 'Label'),
            ),
            const SizedBox(height: 12),
            ScheduleDateTimeRow(
              date: _date,
              time: _time,
              onPickDate: _pickDate,
              onPickTime: _pickTime,
            ),
            const SizedBox(height: 16),
            Text('Target', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            ScheduleTargetList(
              targets: targets,
              selectedId: _targetId,
              onChanged: (value) => setState(() => _targetId = value),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: selected == null ? null : () => _save(selected),
              icon: const Icon(Icons.schedule_send_rounded),
              label: const Text('Schedule Send'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: _date,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  void _save(ScheduleTarget target) {
    final runAt = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _time.hour,
      _time.minute,
    );
    if (!runAt.isAfter(DateTime.now())) {
      AppToast.info('Choose a future time');
      return;
    }
    AppResources.find<SendSchedulePresetService>().addScheduled(
      label: _labelController.text,
      runAt: runAt,
      targetUserId: target.targetUserId,
      targetDeviceId: target.targetDeviceId,
      fileCount: widget.controller.selectedFiles.length,
    );
    AppToast.success('Send scheduled');
    AppResources.back();
  }
}
