import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/coop_provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/sensor_gauge_card.dart';
import '../../widgets/line_chart_widget.dart';
import '../../widgets/live_camera_widget.dart';
import '../../widgets/fan_control_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final coop = context.watch<CoopProvider>();
    final auth = context.watch<AuthProvider>();
    final telemetry = coop.currentTelemetry;

    final ammoniaProgress = (telemetry.ammoniaPpm / 35.0).clamp(0.0, 1.0);
    final tempProgress = ((telemetry.temperatureC - 20.0) / 20.0).clamp(0.0, 1.0);
    final humProgress = (telemetry.humidityRh / 100.0).clamp(0.0, 1.0);
    final predatorProgress = telemetry.predatorConfidence.clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Page Header Hero Card (Unified Theme)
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
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 780;
                  final titleSection = Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppTheme.duckYellow, AppTheme.duckYellowDark],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.duckYellow.withValues(alpha: 0.35),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(Icons.dashboard_rounded, color: Colors.black87, size: 22),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                const Text(
                                  'Coop Alpha Monitoring',
                                  style: TextStyle(
                                    color: AppTheme.darkTextPrimary,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppTheme.duckYellow.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppTheme.duckYellow.withValues(alpha: 0.4)),
                                  ),
                                  child: Text(
                                    auth.currentUser?.roleDisplayName ?? 'Staff',
                                    style: const TextStyle(
                                      color: AppTheme.duckYellow,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              '450 Khaki Campbell Flock • Edge AI & IoT Environmental Telemetry',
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

                  final actions = Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryEmerald.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.primaryEmerald.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppTheme.primaryEmerald,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'IoT Core Online',
                              style: TextStyle(color: AppTheme.primaryEmerald, fontSize: 11, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF161E2E),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF26334D)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.sync_rounded, color: AppTheme.duckYellow, size: 14),
                            const SizedBox(width: 5),
                            Text(
                              'Sync ${telemetry.timestamp.hour.toString().padLeft(2, '0')}:${telemetry.timestamp.minute.toString().padLeft(2, '0')}',
                              style: const TextStyle(color: AppTheme.darkTextMuted, fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );

                  if (isWide) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        titleSection,
                        actions,
                      ],
                    );
                  } else {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        titleSection,
                        const SizedBox(height: 12),
                        actions,
                      ],
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: 18),

            // Live Alert Banner if hazard present
            if (telemetry.hasHazard)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.dangerRose.withValues(alpha: 0.25),
                      AppTheme.dangerRose.withValues(alpha: 0.12),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.dangerRose.withValues(alpha: 0.8), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.dangerRose.withValues(alpha: 0.25),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.dangerRose,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.warning_rounded, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            telemetry.predatorDetected
                                ? 'PREDATOR THREAT DETECTED'
                                : 'CRITICAL COOP HAZARD',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            telemetry.predatorDetected
                                ? 'TinyML acoustic model detected predator vocalization (${(telemetry.predatorConfidence * 100).toStringAsFixed(0)}% match). Siren sounding!'
                                : 'Ammonia (${telemetry.ammoniaPpm} PPM) or Temp (${telemetry.temperatureC}°C) exceeded limit. Fan running at 100%.',
                            style: const TextStyle(
                              color: Color(0xFFFECDD3),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Compact Edge AI Quick Simulator Chips
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF161E2E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF26334D)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.tune_rounded, size: 14, color: AppTheme.duckYellow),
                      SizedBox(width: 6),
                      Text(
                        'Demo Quick Triggers:',
                        style: TextStyle(
                          color: AppTheme.duckYellow,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () => coop.triggerTestPredator(),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppTheme.purpleInfaq.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppTheme.purpleInfaq.withValues(alpha: 0.5)),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.warning_amber_rounded, size: 13, color: AppTheme.purpleInfaq),
                                SizedBox(width: 5),
                                Text(
                                  'Predator (94%)',
                                  style: TextStyle(fontSize: 11, color: AppTheme.purpleInfaq, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () => coop.triggerTestHazard(),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppTheme.dangerRose.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppTheme.dangerRose.withValues(alpha: 0.5)),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.air_rounded, size: 13, color: AppTheme.dangerRose),
                                SizedBox(width: 5),
                                Text(
                                  'Ammonia (27 PPM)',
                                  style: TextStyle(fontSize: 11, color: AppTheme.dangerRose, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () {
                            coop.toggleManualOverride(false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Coop restored to nominal baseline.'),
                                duration: Duration(seconds: 2),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryEmerald.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppTheme.primaryEmerald.withValues(alpha: 0.5)),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_circle_outline_rounded, size: 13, color: AppTheme.primaryEmerald),
                                SizedBox(width: 5),
                                Text(
                                  'Normal',
                                  style: TextStyle(fontSize: 11, color: AppTheme.primaryEmerald, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 4 Realtime Telemetry Metric Cards Grid
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 700;
                return GridView.count(
                  crossAxisCount: isWide ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: isWide ? 1.5 : 1.35,
                  children: [
                    SensorGaugeCard(
                      title: 'Ammonia (MQ-137)',
                      value: telemetry.ammoniaPpm.toStringAsFixed(1),
                      unit: 'PPM',
                      icon: Icons.grain_rounded,
                      accentColor: AppTheme.accentAmber,
                      statusText: telemetry.isAmmoniaHazard
                          ? 'HAZARD'
                          : (telemetry.isAmmoniaWarning ? 'WARNING' : 'SAFE'),
                      isHazard: telemetry.isAmmoniaHazard,
                      isWarning: telemetry.isAmmoniaWarning,
                      subtitle: 'Ideal: <20.0 PPM',
                      progress: ammoniaProgress,
                    ),
                    SensorGaugeCard(
                      title: 'Temperature (DHT22)',
                      value: telemetry.temperatureC.toStringAsFixed(1),
                      unit: '°C',
                      icon: Icons.thermostat_rounded,
                      accentColor: AppTheme.dangerRose,
                      statusText: telemetry.isTempHazard
                          ? 'CRITICAL'
                          : (telemetry.isTempWarning ? 'WARM' : 'OPTIMAL'),
                      isHazard: telemetry.isTempHazard,
                      isWarning: telemetry.isTempWarning,
                      subtitle: 'Ideal: 20 - 30 °C',
                      progress: tempProgress,
                    ),
                    SensorGaugeCard(
                      title: 'Humidity (DHT22)',
                      value: telemetry.humidityRh.toStringAsFixed(1),
                      unit: '% RH',
                      icon: Icons.water_drop_rounded,
                      accentColor: AppTheme.infoSky,
                      statusText: telemetry.humidityRh > 80 ? 'HIGH' : 'NORMAL',
                      isWarning: telemetry.humidityRh > 80,
                      subtitle: 'Target: 60 - 75%',
                      progress: humProgress,
                    ),
                    SensorGaugeCard(
                      title: 'Predator AI (INMP441)',
                      value: '${(telemetry.predatorConfidence * 100).toStringAsFixed(0)}%',
                      unit: 'CONF',
                      icon: Icons.graphic_eq_rounded,
                      accentColor: AppTheme.purpleInfaq,
                      statusText: telemetry.predatorDetected ? 'THREAT' : 'CLEAR',
                      isHazard: telemetry.predatorDetected,
                      subtitle: 'TinyML 16kHz DMA',
                      progress: predatorProgress,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 14),

            // Actuator Relay & Ventilation Control Card
            const FanControlCard(),
            const SizedBox(height: 14),

            // Charts & Camera Stream Grid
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
                            ),
                            const SizedBox(height: 14),
                            RealtimeLineChartWidget(
                              history: coop.telemetryHistory,
                              showAmmonia: false,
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
                } else {
                  return Column(
                    children: [
                      const LiveCameraWidget(),
                      const SizedBox(height: 14),
                      RealtimeLineChartWidget(
                        history: coop.telemetryHistory,
                        showAmmonia: true,
                      ),
                      const SizedBox(height: 14),
                      RealtimeLineChartWidget(
                        history: coop.telemetryHistory,
                        showAmmonia: false,
                      ),
                    ],
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
