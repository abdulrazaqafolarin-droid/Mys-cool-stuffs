import 'package:flutter/material.dart';

import '../design/app_theme.dart';
import 'app_card.dart';

/// "Performance Chart" card from `screen1.png`: title, axis labels, red
/// sparkline over a soft rose fill.
class PerformanceChartCard extends StatelessWidget {
  const PerformanceChartCard({
    super.key,
    this.values = const [42, 58, 51, 66, 61, 78, 74, 88, 94],
    this.title = 'Performance Chart',
    this.highLabel = '100',
    this.lowLabels = const ['9', '10'],
  });

  final List<double> values;
  final String title;
  final String highLabel;
  final List<String> lowLabels;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const Icon(
                Icons.show_chart_rounded,
                size: 18,
                color: AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 96,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  child: Text(
                    highLabel,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.inkFaint,
                    ),
                  ),
                ),
                Positioned.fill(
                  top: 14,
                  bottom: 14,
                  child: CustomPaint(
                    painter: _SparklinePainter(values: values),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Row(
                    children: [
                      for (var i = 0; i < lowLabels.length; i++) ...[
                        if (i > 0) const SizedBox(width: 18),
                        Text(
                          lowLabels[i],
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.inkFaint,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({required this.values});

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2 || size.width <= 0 || size.height <= 0) return;

    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final span = (maxValue - minValue).abs() < 0.001
        ? 1.0
        : maxValue - minValue;

    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final normalised = (values[i] - minValue) / span;
      final y = size.height - normalised * size.height;
      points.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];
      final midX = (previous.dx + current.dx) / 2;
      linePath.cubicTo(
        midX,
        previous.dy,
        midX,
        current.dy,
        current.dx,
        current.dy,
      );
    }

    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primary.withOpacity(0.18),
            AppColors.primary.withOpacity(0.01),
          ],
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      linePath,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.drawCircle(points.last, 3.2, Paint()..color = AppColors.primary);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.values != values;
}
