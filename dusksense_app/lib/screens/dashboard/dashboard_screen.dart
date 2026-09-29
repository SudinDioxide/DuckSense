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

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Welcome & Quick Coop Switcher
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back, ${auth.currentUser?.displayName ?? "User"}',
                      style: const TextStyle(
                        color: AppTheme.darkTextPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const Row(
                      children: [
                        Icon(Icons.circle, size: 8, color: AppTheme.primaryEmerald),
                        SizedBox(width: 6),
                        Text(
                          'Coop Alpha • 450 Ducks • Node 1 Online',
                          style: TextStyle(
                            color: AppTheme.darkTextSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppTheme.darkCard,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.darkCardBorder),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.hub_outlined, color: AppTheme.primaryTeal, size: 15),
                      SizedBox(width: 6),
                      Text(
                        'Node 1 v2.4 (TinyML)',
                        style: TextStyle(
                          color: AppTheme.darkTextMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Live Alert Banner if hazard present
            if (telemetry.hasHazard)
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.dangerRose.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.dangerRose.withOpacity(0.6)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.dangerRose,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.warning_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            telemetry.predatorDetected
                                ? 'PREDATOR ACOUSTIC THREAT DETECTED'
                                : 'CRITICAL ENVIRONMENTAL HAZARD IN COOP ALPHA',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            telemetry.predatorDetected
                                ? 'TinyML audio classifier recognized predator signature. Siren energized.'
                                : 'Ammonia (${telemetry.ammoniaPpm} PPM) or Temp (${telemetry.temperatureC}°C) exceeded safety limit. Automated fan running at 100%.',
                            style: const TextStyle(
                              color: Color(0xFFFECDD3),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // 4 Key Realtime Telemetry Metric Cards Grid
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 700;
                final crossAxisCount = isWide ? 4 : 2;
                return GridView.count(
                  crossAxisCount: crossAxisCount,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: isWide ? 1.6 : 1.35,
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
                    ),
                    SensorGaugeCard(
                      title: 'Temperature (DHT22)',
                      value: telemetry.temperatureC.toStringAsFixed(1),
                      unit: '°C',
                      icon: Icons.thermostat_rounded,
                      accentColor: AppTheme.dangerRose,
                      statusText: telemetry.isTempHazard
                          ? 'CRITICAL'
                          : (telemetry.isTempWarning ? 'WARM' : 'NORMAL'),
                      isHazard: telemetry.isTempHazard,
                      isWarning: telemetry.isTempWarning,
                      subtitle: 'Ideal: 20 - 30 °C',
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
                    ),
                    SensorGaugeCard(
                      title: 'Predator Audio (TinyML)',
                      value: '${(telemetry.predatorConfidence * 100).toStringAsFixed(0)}%',
                      unit: 'CONF',
                      icon: Icons.graphic_eq_rounded,
                      accentColor: AppTheme.purpleInfaq,
                      statusText: telemetry.predatorDetected ? 'THREAT' : 'CLEAR',
                      isHazard: telemetry.predatorDetected,
                      subtitle: 'INMP441 I2S DMA',
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),

            // Actuator Relay & Ventilation Control Card
            const FanControlCard(),
            const SizedBox(height: 20),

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
                            const SizedBox(height: 16),
                            RealtimeLineChartWidget(
                              history: coop.telemetryHistory,
                              showAmmonia: false,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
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
                      const SizedBox(height: 16),
                      RealtimeLineChartWidget(
                        history: coop.telemetryHistory,
                        showAmmonia: true,
                      ),
                      const SizedBox(height: 16),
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
