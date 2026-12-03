import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/telemetry_model.dart';
import '../theme/app_theme.dart';

class RealtimeLineChartWidget extends StatelessWidget {
  final List<TelemetryData> history;
  final bool showAmmonia;
  final double? warnThreshold;
  final double? hazardThreshold;

  const RealtimeLineChartWidget({
    super.key,
    required this.history,
    this.showAmmonia = true,
    this.warnThreshold,
    this.hazardThreshold,
  });

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return Container(
        height: 220,
        alignment: Alignment.center,
        child: const Text(
          'Awaiting live telemetry stream...',
          style: TextStyle(color: AppTheme.darkTextMuted),
        ),
      );
    }

    final List<FlSpot> spots = [];
    for (int i = 0; i < history.length; i++) {
      final val = showAmmonia ? history[i].ammoniaPpm : history[i].temperatureC;
      spots.add(FlSpot(i.toDouble(), val));
    }

    final double minY = showAmmonia ? 5.0 : 24.0;
    final double maxY = showAmmonia ? 35.0 : 42.0;
    final primaryColor = showAmmonia ? AppTheme.accentAmber : AppTheme.dangerRose;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 20, 10),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.darkCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: primaryColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    showAmmonia
                        ? 'Ammonia (MQ-137) [PPM]'
                        : 'Temperature (DHT22) [°C]',
                    style: const TextStyle(
                      color: AppTheme.darkTextPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  showAmmonia
                      ? 'Threshold: ${(warnThreshold ?? 20).toStringAsFixed(0)}/${(hazardThreshold ?? 25).toStringAsFixed(0)} PPM'
                      : 'Threshold: ${(warnThreshold ?? 32).toStringAsFixed(0)}/${(hazardThreshold ?? 35).toStringAsFixed(0)} °C',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                minY: minY,
                maxY: maxY,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: AppTheme.darkCardBorder.withValues(alpha: 0.5),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 22,
                      interval: 5,
                      getTitlesWidget: (value, meta) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'T-${(history.length - value.toInt()) * 5}s',
                            style: const TextStyle(color: AppTheme.darkTextMuted, fontSize: 10),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      interval: showAmmonia ? 10 : 5,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: const TextStyle(color: AppTheme.darkTextMuted, fontSize: 10),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.35,
                    color: primaryColor,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          primaryColor.withValues(alpha: 0.28),
                          primaryColor.withValues(alpha: 0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
