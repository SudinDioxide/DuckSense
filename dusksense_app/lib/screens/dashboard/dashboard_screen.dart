import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/coop_provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/sensor_gauge_card.dart';
import '../../widgets/line_chart_widget.dart';
import '../../widgets/live_camera_widget.dart';
import '../../widgets/fan_control_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _demoTriggersExpanded = false;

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
                            const Text(
                              'Coop Alpha Monitoring',
                              style: TextStyle(
                                color: AppTheme.darkTextPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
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
                                const Text(
                                  '450 Flock • Edge AI & IoT Telemetry',
                                  style: TextStyle(
                                    color: AppTheme.darkTextSecondary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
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
            if (coop.hasAnyHazardFor(telemetry))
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
                                : 'Ammonia (${telemetry.ammoniaPpm} PPM) or Temp (${telemetry.temperatureC}°C) exceeded limit. Exhaust fan turned ON.',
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

            // Collapsible Viva Simulation & Demo Controls
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF161E2E),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _demoTriggersExpanded
                      ? AppTheme.duckYellow.withValues(alpha: 0.5)
                      : const Color(0xFF26334D),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => setState(() => _demoTriggersExpanded = !_demoTriggersExpanded),
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: AppTheme.duckYellow.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.science_rounded, size: 14, color: AppTheme.duckYellow),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Viva Simulation & Demo Controls',
                                  style: TextStyle(
                                    color: AppTheme.duckYellow,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Inject Edge AI audio predator spikes or ammonia threshold breaches',
                                  style: TextStyle(
                                    color: AppTheme.darkTextMuted,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: _demoTriggersExpanded
                                  ? AppTheme.duckYellow.withValues(alpha: 0.2)
                                  : const Color(0xFF1E283C),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _demoTriggersExpanded
                                    ? AppTheme.duckYellow.withValues(alpha: 0.4)
                                    : const Color(0xFF26334D),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _demoTriggersExpanded ? 'Close' : 'Simulate',
                                  style: TextStyle(
                                    color: _demoTriggersExpanded ? AppTheme.duckYellow : AppTheme.darkTextSecondary,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                Icon(
                                  _demoTriggersExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                                  size: 14,
                                  color: _demoTriggersExpanded ? AppTheme.duckYellow : AppTheme.darkTextSecondary,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_demoTriggersExpanded) ...[
                    const Divider(height: 1, color: Color(0xFF26334D)),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () => coop.triggerTestPredator(),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppTheme.purpleInfaq.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppTheme.purpleInfaq.withValues(alpha: 0.5)),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.warning_amber_rounded, size: 14, color: AppTheme.purpleInfaq),
                                    SizedBox(width: 6),
                                    Text(
                                      'Test Predator Siren (94%)',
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
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppTheme.dangerRose.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppTheme.dangerRose.withValues(alpha: 0.5)),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.air_rounded, size: 14, color: AppTheme.dangerRose),
                                    SizedBox(width: 6),
                                    Text(
                                      'Test Ammonia Spike (27 PPM)',
                                      style: TextStyle(fontSize: 11, color: AppTheme.dangerRose, fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: () {
                                coop.resetSimulation();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Coop telemetry and actuators restored to nominal safe baseline.'),
                                    duration: Duration(seconds: 2),
                                    backgroundColor: AppTheme.primaryEmerald,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryEmerald.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppTheme.primaryEmerald.withValues(alpha: 0.5)),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.check_circle_outline_rounded, size: 14, color: AppTheme.primaryEmerald),
                                    SizedBox(width: 6),
                                    Text(
                                      'Reset to Normal',
                                      style: TextStyle(fontSize: 11, color: AppTheme.primaryEmerald, fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // 4 Realtime Telemetry Metric Cards Grid with Integrated Sparklines
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 700;
                final isAmmoniaHazard = coop.isAmmoniaHazardFor(telemetry);
                final isAmmoniaWarn = coop.isAmmoniaWarningFor(telemetry);
                final isTempHazard = coop.isTempHazardFor(telemetry);
                final isTempWarn = coop.isTempWarningFor(telemetry);

                final ammoniaHistory = coop.telemetryHistory.map((e) => e.ammoniaPpm).toList();
                final tempHistory = coop.telemetryHistory.map((e) => e.temperatureC).toList();
                final humHistory = coop.telemetryHistory.map((e) => e.humidityRh).toList();
                final predHistory = coop.telemetryHistory.map((e) => e.predatorConfidence * 100.0).toList();

                return GridView.count(
                  crossAxisCount: isWide ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: isWide ? 1.42 : 1.24,
                  children: [
                    SensorGaugeCard(
                      title: 'Ammonia (MQ-137)',
                      value: telemetry.ammoniaPpm.toStringAsFixed(1),
                      unit: 'PPM',
                      icon: Icons.grain_rounded,
                      accentColor: AppTheme.accentAmber,
                      statusText: isAmmoniaHazard
                          ? 'HAZARD'
                          : (isAmmoniaWarn ? 'WARNING' : 'SAFE'),
                      isHazard: isAmmoniaHazard,
                      isWarning: isAmmoniaWarn,
                      subtitle: 'Ideal: <${coop.ammoniaWarnThreshold.toStringAsFixed(1)} PPM',
                      progress: ammoniaProgress,
                      trendText: isAmmoniaHazard ? 'Spike' : 'Steady',
                      trendIcon: isAmmoniaHazard ? Icons.trending_up_rounded : Icons.trending_flat_rounded,
                      trendColor: isAmmoniaHazard ? AppTheme.dangerRose : AppTheme.primaryEmerald,
                      historyValues: ammoniaHistory,
                    ),
                    SensorGaugeCard(
                      title: 'Temperature (DHT22)',
                      value: telemetry.temperatureC.toStringAsFixed(1),
                      unit: '°C',
                      icon: Icons.thermostat_rounded,
                      accentColor: AppTheme.dangerRose,
                      statusText: isTempHazard
                          ? 'CRITICAL'
                          : (isTempWarn ? 'WARM' : 'OPTIMAL'),
                      isHazard: isTempHazard,
                      isWarning: isTempWarn,
                      subtitle: 'Ideal: 20 - ${coop.tempWarnThreshold.toStringAsFixed(0)} °C',
                      progress: tempProgress,
                      trendText: isTempHazard ? 'Rising' : 'Steady',
                      trendIcon: isTempHazard ? Icons.trending_up_rounded : Icons.trending_flat_rounded,
                      trendColor: isTempHazard ? AppTheme.dangerRose : AppTheme.primaryEmerald,
                      historyValues: tempHistory,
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
                      trendText: telemetry.humidityRh > 80 ? 'High' : 'Optimal',
                      trendIcon: telemetry.humidityRh > 80 ? Icons.trending_up_rounded : Icons.check_circle_outline_rounded,
                      trendColor: telemetry.humidityRh > 80 ? AppTheme.accentAmber : AppTheme.infoSky,
                      historyValues: humHistory,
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
                      trendText: telemetry.predatorDetected ? 'Alert' : 'Quiet',
                      trendIcon: telemetry.predatorDetected ? Icons.warning_rounded : Icons.verified_rounded,
                      trendColor: telemetry.predatorDetected ? AppTheme.dangerRose : AppTheme.primaryEmerald,
                      historyValues: predHistory,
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
                } else {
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
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
