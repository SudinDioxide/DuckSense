import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';

class SensorGaugeCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final IconData icon;
  final Color accentColor;
  final String statusText;
  final bool isHazard;
  final bool isWarning;
  final String? subtitle;
  final double? progress;
  final String? trendText;
  final IconData? trendIcon;
  final Color? trendColor;
  final List<double>? historyValues;

  const SensorGaugeCard({
    super.key,
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    required this.accentColor,
    required this.statusText,
    this.isHazard = false,
    this.isWarning = false,
    this.subtitle,
    this.progress,
    this.trendText,
    this.trendIcon,
    this.trendColor,
    this.historyValues,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = isHazard
        ? AppTheme.statusHazard
        : (isWarning ? AppTheme.statusWarning : AppTheme.statusOptimal);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1B2436),
            const Color(0xFF141A27),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isHazard
              ? AppTheme.statusHazard.withValues(alpha: 0.8)
              : (isWarning
                  ? AppTheme.statusWarning.withValues(alpha: 0.6)
                  : const Color(0xFF26334D)),
          width: isHazard ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isHazard
                ? AppTheme.statusHazard.withValues(alpha: 0.2)
                : (isWarning ? AppTheme.statusWarning.withValues(alpha: 0.12) : Colors.black.withValues(alpha: 0.25)),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Header: Icon + Status Pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: accentColor.withValues(alpha: 0.35)),
                ),
                child: Icon(icon, color: accentColor, size: 16),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),

          // Title
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppTheme.darkTextSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),

          // Value, Unit & Integrated Sparkline Graph
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 3,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        value,
                        style: const TextStyle(
                          color: AppTheme.darkTextPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        unit,
                        style: TextStyle(
                          color: accentColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (historyValues != null && historyValues!.length >= 2) ...[
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 30,
                    child: _buildSparkline(
                      historyValues!,
                      isHazard
                          ? AppTheme.statusHazard
                          : (isWarning ? AppTheme.statusWarning : accentColor),
                    ),
                  ),
                ),
              ],
            ],
          ),

          // Micro Progress & Subtitle
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress ?? 0.5,
                  minHeight: 4,
                  backgroundColor: const Color(0xFF26334D),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isHazard
                        ? AppTheme.statusHazard
                        : (isWarning ? AppTheme.statusWarning : accentColor),
                  ),
                ),
              ),
              if (subtitle != null || trendText != null) ...[
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (subtitle != null)
                      Expanded(
                        child: Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.darkTextMuted,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    if (trendText != null) ...[
                      const SizedBox(width: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (trendIcon != null)
                            Icon(trendIcon, size: 10, color: trendColor ?? AppTheme.primaryEmerald),
                          const SizedBox(width: 2),
                          Text(
                            trendText!,
                            style: TextStyle(
                              color: trendColor ?? AppTheme.primaryEmerald,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSparkline(List<double> values, Color lineColor) {
    final recent = values.length > 15 ? values.sublist(values.length - 15) : values;
    double minV = recent.reduce((a, b) => a < b ? a : b);
    double maxV = recent.reduce((a, b) => a > b ? a : b);
    if ((maxV - minV).abs() < 0.5) {
      minV -= 1.0;
      maxV += 1.0;
    } else {
      final pad = (maxV - minV) * 0.15;
      minV -= pad;
      maxV += pad;
    }

    final spots = List.generate(
      recent.length,
      (i) => FlSpot(i.toDouble(), recent[i]),
    );

    return LineChart(
      LineChartData(
        minY: minV,
        maxY: maxV,
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.35,
            color: lineColor,
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  lineColor.withValues(alpha: 0.25),
                  lineColor.withValues(alpha: 0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
