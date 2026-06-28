import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';

class HistoryAnalyticsChart extends StatelessWidget {
  final List<TransferHistoryTableData> history;

  const HistoryAnalyticsChart({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Get last 7 days starting from 6 days ago to today
    final days = List.generate(
      7,
      (index) => today.subtract(Duration(days: 6 - index)),
    );

    final dailyVolumes = List.generate(7, (index) => 0.0);
    for (final entry in history) {
      final entryDate = DateTime(
        entry.timestamp.year,
        entry.timestamp.month,
        entry.timestamp.day,
      );
      final difference = today.difference(entryDate).inDays;
      if (difference >= 0 && difference < 7) {
        dailyVolumes[6 - difference] += entry.fileSize.toDouble();
      }
    }

    final maxVolume = dailyVolumes.reduce((a, b) => a > b ? a : b);

    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '7-Day Volume',
              style: AppTokens.titleMd.copyWith(
                color: AppTokens.textFor(context),
              ),
            ),
            Text(
              'Max: ${FileSizeFormatter.format(maxVolume.toInt())}',
              style: AppTokens.label.copyWith(
                color: AppTokens.mutedTextFor(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.space16),
        SizedBox(
          height: 120,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (index) {
              final volume = dailyVolumes[index];
              final date = days[index];
              final dayLabel = weekdays[date.weekday - 1];
              final isToday = date == today;

              // Scale height. If maxVolume is 0, height percentage is 0.
              final double heightPct =
                  maxVolume > 0 ? (volume / maxVolume) : 0.0;
              final displayHeight = heightPct * 68 + 4.0;

              return Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Tooltip-like value shown on top of the bar
                    if (volume > 0)
                      Padding(
                        padding:
                            const EdgeInsets.only(bottom: AppTokens.space4),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            FileSizeFormatter.format(volume.toInt()),
                            style: AppTokens.label.copyWith(
                              fontSize: 9,
                              color: AppTokens.mutedTextFor(context),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(height: 12),
                    // Animated bar container
                    Tooltip(
                      message:
                          '${date.year}-${date.month}-${date.day}: ${FileSizeFormatter.format(volume.toInt())}',
                      child: AnimatedContainer(
                        duration: AppMotion.normal,
                        curve: AppMotion.ease,
                        height: displayHeight,
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppTokens.space4,
                        ),
                        decoration: BoxDecoration(
                          color: isToday
                              ? AppTokens.signalPurple
                              : AppTokens.signalBlue.withValues(
                                  alpha: volume > 0 ? 0.85 : 0.15,
                                ),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(AppTokens.radiusSm),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space8),
                    Text(
                      dayLabel,
                      style: AppTokens.label.copyWith(
                        color: isToday
                            ? AppTokens.signalBlue
                            : AppTokens.mutedTextFor(context),
                        fontWeight:
                            isToday ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
