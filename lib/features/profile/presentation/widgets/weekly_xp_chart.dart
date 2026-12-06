import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/features/profile/domain/entities/profile_summary.dart';

class WeeklyXpChart extends StatelessWidget {
  const WeeklyXpChart({required this.points, super.key});

  final List<DailyXpPoint> points;

  static const _weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final maxXp = points.fold<int>(0, (m, p) => math.max(m, p.xp));
    final chartMaxY = math.max(20, ((maxXp / 10).ceil() * 10)).toDouble();

    return Container(
      height: 180,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        AppSpacing.l,
        AppSpacing.m,
        AppSpacing.s,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: colors.outlineVariant, width: 2),
      ),
      child: BarChart(
        BarChartData(
          maxY: chartMaxY,
          minY: 0,
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: chartMaxY / 2,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: colors.outlineVariant, strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          barTouchData: const BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                interval: chartMaxY / 2,
                getTitlesWidget: (value, _) => Text(
                  '${value.toInt()}',
                  style: context.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) {
                  final i = value.toInt();
                  if (i < 0 || i >= points.length) {
                    return const SizedBox.shrink();
                  }
                  final weekday = points[i].weekday;
                  final label = _weekdayLabels[(weekday - 1).clamp(0, 6)];
                  return Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      label,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: i == points.length - 1
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < points.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: points[i].xp.toDouble(),
                    width: 18,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(6),
                    ),
                    color: points[i].xp > 0
                        ? colors.primary
                        : colors.outlineVariant,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
