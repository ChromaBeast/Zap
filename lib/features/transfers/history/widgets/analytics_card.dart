import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';

class AnalyticsCard extends StatefulWidget {
  final List<TransferHistoryTableData> history;

  const AnalyticsCard({super.key, required this.history});

  @override
  State<AnalyticsCard> createState() => _AnalyticsCardState();
}

class _AnalyticsCardState extends State<AnalyticsCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _expandController;
  late final Animation<double> _expandAnimation;
  bool _isCollapsed = false;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: AppMotion.normal,
    );
    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: AppMotion.spring,
    );
    _expandController.value = 1.0; // Start expanded
  }

  @override
  void dispose() {
    _expandController.dispose();
    super.dispose();
  }

  void _toggleCollapse() {
    setState(() {
      _isCollapsed = !_isCollapsed;
      if (_isCollapsed) {
        _expandController.reverse();
      } else {
        _expandController.forward();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Compute stats
    int sentCount = 0;
    int receivedCount = 0;
    double totalBytes = 0;
    final dailyVolumes = List.generate(7, (index) => 0.0);

    for (final entry in widget.history) {
      totalBytes += entry.fileSize;
      final isSent = entry.isSender;
      if (isSent) {
        sentCount++;
      } else {
        receivedCount++;
      }

      final entryDate = DateTime(
        entry.timestamp.year,
        entry.timestamp.month,
        entry.timestamp.day,
      );
      final diff = today.difference(entryDate).inDays;
      if (diff >= 0 && diff < 7) {
        dailyVolumes[6 - diff] += entry.fileSize.toDouble();
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space20, vertical: AppTokens.space12),
      child: AppCard(
        glow: AppTokens.signalGreen,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppCopy.text('uibcade02b'),
                  style: AppTokens.titleMd.copyWith(
                    color: AppTokens.textFor(context),
                  ),
                ),
                RotationTransition(
                  turns: Tween<double>(begin: 0, end: 0.5)
                      .animate(_expandAnimation),
                  child: AppIconButton(
                    icon: LucideIcons.chevron_down,
                    onTap: _toggleCollapse,
                    size: 32,
                  ),
                ),
              ],
            ),
            SizeTransition(
              sizeFactor: _expandAnimation,
              child: Column(
                children: [
                  const SizedBox(height: AppTokens.space16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      AppStatCard(
                        value: '$sentCount',
                        label: AppCopy.text('uie28dfb9f'),
                      ),
                      AppStatCard(
                        value: '$receivedCount',
                        label: AppCopy.text('ui5cf817d2'),
                      ),
                      AppStatCard(
                        value: FileSizeFormatter.format(totalBytes.toInt()),
                        label: AppCopy.text('ui3f5279c5'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.space24),
                  SizedBox(
                    height: 80,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _BarChartPainter(
                        values: dailyVolumes,
                        activeIndex: 6, // Today
                        activeColor: AppTokens.signalBlue,
                        inactiveColor: AppTokens.elevatedFor(context),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTokens.space8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  final List<double> values;
  final int activeIndex;
  final Color activeColor;
  final Color inactiveColor;

  _BarChartPainter({
    required this.values,
    required this.activeIndex,
    required this.activeColor,
    required this.inactiveColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double spacing = 12.0;
    final int barCount = values.length;
    final double totalSpacing = spacing * (barCount - 1);
    final double barWidth = (size.width - totalSpacing) / barCount;
    final double maxValue =
        values.fold(0.0, (max, val) => val > max ? val : max);

    for (var i = 0; i < barCount; i++) {
      final val = values[i];
      final double pct = maxValue > 0 ? (val / maxValue) : 0.0;
      final double barHeight = (pct * size.height).clamp(4.0, size.height);
      final double x = i * (barWidth + spacing);
      final double y = size.height - barHeight;

      final paint = Paint()
        ..color = i == activeIndex ? activeColor : inactiveColor
        ..style = PaintingStyle.fill;

      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, barWidth, barHeight),
        const Radius.circular(AppTokens.radiusSm),
      );

      canvas.drawRRect(rect, paint);

      if (i == activeIndex) {
        final glowPaint = Paint()
          ..color = activeColor.withValues(alpha: 0.18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
        canvas.drawRRect(rect, glowPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) => true;
}
