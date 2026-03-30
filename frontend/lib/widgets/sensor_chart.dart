import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/sensor_reading.dart';

class SensorChart extends StatelessWidget {
  final String label;
  final String unit;
  final Color color;
  final double? thresholdMin;
  final double? thresholdMax;
  final List<SensorReading> history;
  final double Function(SensorReading) valueSelector;

  const SensorChart({
    super.key,
    required this.label,
    required this.unit,
    required this.color,
    required this.history,
    required this.valueSelector,
    this.thresholdMin,
    this.thresholdMax,
  });

  @override
  Widget build(BuildContext context) {
    final spots = history.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), valueSelector(e.value));
    }).toList();

    double minY = spots.isEmpty
        ? 0
        : spots.map((s) => s.y).reduce((a, b) => a < b ? a : b) - 2;
    double maxY = spots.isEmpty
        ? 10
        : spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) + 2;
    if (thresholdMin != null) {
      minY = minY < thresholdMin! - 2 ? minY : thresholdMin! - 2;
    }
    if (thresholdMax != null) {
      maxY = maxY > thresholdMax! + 2 ? maxY : thresholdMax! + 2;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          clipBehavior: Clip.hardEdge,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E2E),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                        color: color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (history.isNotEmpty)
                    Text(
                      '${valueSelector(history.last).toStringAsFixed(1)} $unit',
                      style: TextStyle(
                        color: color,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 100,
                width: constraints.maxWidth - 24,
                child: LineChart(
                  LineChartData(
                    minY: minY,
                    maxY: maxY,
                    clipData: const FlClipData.all(),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: Colors.white10,
                        strokeWidth: 0.5,
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: const FlTitlesData(
                      leftTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                    ),
                    extraLinesData: ExtraLinesData(
                      horizontalLines: [
                        if (thresholdMax != null)
                          HorizontalLine(
                            y: thresholdMax!,
                            color: Colors.redAccent.withValues(alpha: 0.6),
                            strokeWidth: 1,
                            dashArray: [4, 4],
                            label: HorizontalLineLabel(
                              show: true,
                              alignment: Alignment.topRight,
                              style: const TextStyle(
                                  color: Colors.redAccent, fontSize: 10),
                              labelResolver: (_) => 'MAX',
                            ),
                          ),
                        if (thresholdMin != null && thresholdMin! > 0)
                          HorizontalLine(
                            y: thresholdMin!,
                            color: Colors.orangeAccent.withValues(alpha: 0.6),
                            strokeWidth: 1,
                            dashArray: [4, 4],
                            label: HorizontalLineLabel(
                              show: true,
                              alignment: Alignment.bottomRight,
                              style: const TextStyle(
                                  color: Colors.orangeAccent, fontSize: 10),
                              labelResolver: (_) => 'MIN',
                            ),
                          ),
                      ],
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        curveSmoothness: 0.3,
                        color: color,
                        barWidth: 2,
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(
                          show: true,
                          color: color.withValues(alpha: 0.08),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}