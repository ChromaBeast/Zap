import 'package:flutter/material.dart';
import 'package:zap/features/transfers/file_selection/widgets/scheduled_send_targets.dart';

class ScheduleDateTimeRow extends StatelessWidget {
  const ScheduleDateTimeRow({
    super.key,
    required this.date,
    required this.time,
    required this.onPickDate,
    required this.onPickTime,
  });

  final DateTime date;
  final TimeOfDay time;
  final VoidCallback onPickDate;
  final VoidCallback onPickTime;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onPickDate,
            icon: const Icon(Icons.event_rounded),
            label:
                Text(MaterialLocalizations.of(context).formatMediumDate(date)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onPickTime,
            icon: const Icon(Icons.schedule_rounded),
            label: Text(time.format(context)),
          ),
        ),
      ],
    );
  }
}

class ScheduleTargetList extends StatelessWidget {
  const ScheduleTargetList({
    super.key,
    required this.targets,
    required this.selectedId,
    required this.onChanged,
  });

  final List<ScheduleTarget> targets;
  final String? selectedId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    if (targets.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('No devices or friends are available.'),
      );
    }
    return Flexible(
      child: RadioGroup<String>(
        groupValue: selectedId,
        onChanged: onChanged,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: targets.length,
          itemBuilder: (context, index) {
            final target = targets[index];
            return RadioListTile<String>(
              value: target.id,
              title: Text(target.label),
              subtitle: Text(target.subtitle),
            );
          },
        ),
      ),
    );
  }
}

class ScheduleSheetHandle extends StatelessWidget {
  const ScheduleSheetHandle({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 5,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}
