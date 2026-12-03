import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/coop_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/line_chart_widget.dart';
import '../../widgets/live_camera_widget.dart';
import '../camera/live_video_screen.dart';

class MonitoringScreen extends StatelessWidget {
  const MonitoringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final coop = context.watch<CoopProvider>();
    final telemetry = coop.currentTelemetry;
    final actuator = coop.currentActuator;

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero Header Card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E283C), Color(0xFF141A27)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF26334D)),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 720;
                  final titleSection = Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppTheme.primaryTeal, Color(0xFF0F766E)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Icon(Icons.monitor_heart_rounded, color: Colors.white, size: 22),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Live Coop Monitoring & Vision',
                              style: TextStyle(
                                color: AppTheme.darkTextPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Real-Time ESP32-CAM Stream & Continuous Sensor Telemetry Curves',
                              style: TextStyle(
                                color: AppTheme.darkTextSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  );

                  final actions = ElevatedButton.icon(
                    icon: const Icon(Icons.fullscreen_rounded, size: 16),
                    label: const Text('Full Screen Camera', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryTeal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LiveVideoScreen()),
                      );
                    },
                  );

                  if (isWide) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: titleSection),
                        const SizedBox(width: 12),
                        actions,
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      titleSection,
                      const SizedBox(height: 12),
                      actions,
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Live Automation & Threshold Status Strip
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.darkCardBorder),
              ),
              child: Wrap(
                spacing: 16,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _buildStatusPill(
                    icon: Icons.air_rounded,
                    label: 'Exhaust Fan',
                    value: actuator.exhaustFan ? 'ON' : 'OFF',
                    color: actuator.exhaustFan ? AppTheme.primaryEmerald : AppTheme.darkTextMuted,
                  ),
                  _buildStatusPill(
                    icon: Icons.grain_rounded,
                    label: 'NH3 Auto Trigger',
                    value: '${coop.ammoniaWarnThreshold.toStringAsFixed(1)} PPM',
                    color: AppTheme.accentAmber,
                  ),
                  _buildStatusPill(
                    icon: Icons.thermostat_rounded,
                    label: 'Temp Auto Trigger',
                    value: '${coop.tempWarnThreshold.toStringAsFixed(1)} °C',
                    color: AppTheme.dangerRose,
                  ),
                  _buildStatusPill(
                    icon: Icons.graphic_eq_rounded,
                    label: 'Predator AI',
                    value: telemetry.predatorDetected ? 'THREAT' : 'CLEAR',
                    color: telemetry.predatorDetected ? AppTheme.dangerRose : AppTheme.primaryEmerald,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Live Camera & Detailed Telemetry Graphs
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 900;
                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 6,
                        child: Column(
                          children: [
                            RealtimeLineChartWidget(
                              history: coop.telemetryHistory,
                              showAmmonia: true,
                              warnThreshold: coop.ammoniaWarnThreshold,
                              hazardThreshold: coop.ammoniaHazardThreshold,
                            ),
                            const SizedBox(height: 14),
                            RealtimeLineChartWidget(
                              history: coop.telemetryHistory,
                              showAmmonia: false,
                              warnThreshold: coop.tempWarnThreshold,
                              hazardThreshold: coop.tempHazardThreshold,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        flex: 5,
                        child: LiveCameraWidget(),
                      ),
                    ],
                  );
                }
                return Column(
                  children: [
                    const LiveCameraWidget(),
                    const SizedBox(height: 14),
                    RealtimeLineChartWidget(
                      history: coop.telemetryHistory,
                      showAmmonia: true,
                      warnThreshold: coop.ammoniaWarnThreshold,
                      hazardThreshold: coop.ammoniaHazardThreshold,
                    ),
                    const SizedBox(height: 14),
                    RealtimeLineChartWidget(
                      history: coop.telemetryHistory,
                      showAmmonia: false,
                      warnThreshold: coop.tempWarnThreshold,
                      hazardThreshold: coop.tempHazardThreshold,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusPill({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 15, color: color),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: AppTheme.darkTextMuted, fontSize: 10)),
            Text(value, style: TextStyle(color: color, fontSize: 12.5, fontWeight: FontWeight.w800)),
          ],
        ),
      ],
    );
  }
}
