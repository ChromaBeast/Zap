import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppCopy.text('ui2124c3c5'),
              style: AppTokens.titleMd.copyWith(
                color: AppTokens.textFor(context),
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              AppCopy.text('uidfa4f7c7',
                  [(FileSizeFormatter.format(maxVolume.toInt())).toString()]),
              style: AppTokens.label.copyWith(
                color: AppTokens.mutedTextFor(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.space20),
        Container(
          height: 130,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: CustomPaint(
            size: Size.infinite,
            painter: _AreaChartPainter(
              volumes: dailyVolumes,
              maxVolume: maxVolume,
              themeColor: AppTokens.signalPurple,
              gridColor: AppTokens.borderFor(context).withValues(alpha: 0.1),
              textColor: AppTokens.mutedTextFor(context),
            ),
          ),
        ),
        const SizedBox(height: AppTokens.space12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(7, (index) {
            final date = days[index];
            final isToday = date == today;
            final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
            final dayLabel = weekdays[date.weekday - 1];

            return Expanded(
              child: Center(
                child: Text(
                  dayLabel,
                  style: AppTokens.label.copyWith(
                    color: isToday
                        ? AppTokens.signalPurple
                        : AppTokens.mutedTextFor(context),
                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _AreaChartPainter extends CustomPainter {
  final List<double> volumes;
  final double maxVolume;
  final Color themeColor;
  final Color gridColor;
  final Color textColor;

  _AreaChartPainter({
    required this.volumes,
    required this.maxVolume,
    required this.themeColor,
    required this.gridColor,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (volumes.length < 2) return;

    final double widthStep = size.width / (volumes.length - 1);
    final double maxVal = maxVolume > 0 ? maxVolume : 1.0;

    final List<Offset> points = [];
    for (int i = 0; i < volumes.length; i++) {
      final double x = i * widthStep;
      final double y =
          size.height - (volumes[i] / maxVal * (size.height - 20) + 10);
      points.add(Offset(x, y));
    }

    final Paint gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    for (int i = 1; i <= 3; i++) {
      final double y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final Path curvePath = Path();
    curvePath.moveTo(points[0].dx, points[0].dy);

    for (int i = 0; i < points.length - 1; i++) {
      final Offset p0 = points[i];
      final Offset p1 = points[i + 1];
      final double controlPointX = (p0.dx + p1.dx) / 2;
      curvePath.cubicTo(
        controlPointX,
        p0.dy,
        controlPointX,
        p1.dy,
        p1.dx,
        p1.dy,
      );
    }

    final Path fillPath = Path.from(curvePath)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final Paint fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          themeColor.withValues(alpha: 0.35),
          themeColor.withValues(alpha: 0.0),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;
    canvas.drawPath(fillPath, fillPaint);

    final Paint linePaint = Paint()
      ..color = themeColor
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(curvePath, linePaint);

    final Paint dotPaint = Paint()
      ..color = themeColor
      ..style = PaintingStyle.fill;
    final Paint dotOutlinePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length; i++) {
      final Offset p = points[i];
      canvas.drawCircle(
          p, 7.0, Paint()..color = themeColor.withValues(alpha: 0.25));
      canvas.drawCircle(p, 4.0, dotPaint);
      canvas.drawCircle(p, 4.0, dotOutlinePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AreaChartPainter oldDelegate) {
    return oldDelegate.maxVolume != maxVolume ||
        oldDelegate.themeColor != themeColor;
  }
}
