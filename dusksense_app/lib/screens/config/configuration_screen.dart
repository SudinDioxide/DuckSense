import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/coop_provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';

class ConfigurationScreen extends StatefulWidget {
  const ConfigurationScreen({super.key});

  @override
  State<ConfigurationScreen> createState() => _ConfigurationScreenState();
}

class _ConfigurationScreenState extends State<ConfigurationScreen> {
  late double _ammoniaWarn;
  late double _ammoniaHazard;
  late double _tempWarn;
  late double _tempHazard;
  bool _initialized = false;
  bool _isSaving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final coop = context.read<CoopProvider>();
      _ammoniaWarn = coop.ammoniaWarnThreshold;
      _ammoniaHazard = coop.ammoniaHazardThreshold;
      _tempWarn = coop.tempWarnThreshold;
      _tempHazard = coop.tempHazardThreshold;
      _initialized = true;
    }
  }

  Future<void> _saveConfig(CoopProvider coop) async {
    setState(() => _isSaving = true);
    try {
      await coop.updateAutomationThresholds(
        ammoniaWarn: double.parse(_ammoniaWarn.toStringAsFixed(1)),
        ammoniaHazard: double.parse(_ammoniaHazard.toStringAsFixed(1)),
        tempWarn: double.parse(_tempWarn.toStringAsFixed(1)),
        tempHazard: double.parse(_tempHazard.toStringAsFixed(1)),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fan automation thresholds saved and synced.'),
          backgroundColor: AppTheme.primaryEmerald,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _resetDefaults(CoopProvider coop) async {
    setState(() {
      _ammoniaWarn = 20.0;
      _ammoniaHazard = 25.0;
      _tempWarn = 32.0;
      _tempHazard = 35.0;
    });
    await coop.resetDefaultThresholds();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Configuration reset to factory defaults (20 PPM / 32 °C).'),
        backgroundColor: AppTheme.primaryTeal,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final coop = context.watch<CoopProvider>();
    final auth = context.watch<AuthProvider>();

    if (!auth.isFarmManager) {
      return const Scaffold(
        backgroundColor: AppTheme.darkBg,
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline_rounded, size: 52, color: AppTheme.dangerRose),
                SizedBox(height: 12),
                Text(
                  'Farm Manager Authorization Required',
                  style: TextStyle(color: AppTheme.darkTextPrimary, fontSize: 17, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 6),
                Text(
                  'Only Farm Managers can modify automated ventilation and hazard thresholds.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.darkTextMuted, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final telemetry = coop.currentTelemetry;
    final wouldFanTurnOn = telemetry.ammoniaPpm > _ammoniaWarn || telemetry.temperatureC > _tempWarn;

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Hero Card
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
              child: Row(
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
                    ),
                    child: const Center(
                      child: Icon(Icons.tune_rounded, color: Colors.black87, size: 22),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fan Automation Configuration',
                          style: TextStyle(
                            color: AppTheme.darkTextPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Configure Ammonia (MQ-137) and Temperature (DHT22) auto-ventilation triggers',
                          style: TextStyle(color: AppTheme.darkTextSecondary, fontSize: 11),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Live Automation Preview Strip
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: wouldFanTurnOn
                      ? AppTheme.primaryEmerald.withValues(alpha: 0.5)
                      : AppTheme.darkCardBorder,
                ),
              ),
              child: Wrap(
                spacing: 16,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        wouldFanTurnOn ? Icons.air_rounded : Icons.check_circle_outline_rounded,
                        color: wouldFanTurnOn ? AppTheme.primaryEmerald : AppTheme.infoSky,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        wouldFanTurnOn
                            ? 'With current readings (${telemetry.ammoniaPpm} PPM / ${telemetry.temperatureC}°C), Auto Fan will be ON'
                            : 'With current readings (${telemetry.ammoniaPpm} PPM / ${telemetry.temperatureC}°C), Auto Fan will be OFF',
                        style: const TextStyle(
                          color: AppTheme.darkTextPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Ammonia Configuration Card
            _buildThresholdCard(
              title: 'Ammonia (NH3) Fan Automation',
              subtitle: 'MQ-137 Gas Sensor Thresholds (PPM)',
              icon: Icons.grain_rounded,
              color: AppTheme.accentAmber,
              warnLabel: 'Fan Auto-ON Trigger (Warning)',
              warnValue: _ammoniaWarn,
              warnUnit: 'PPM',
              warnMin: 10.0,
              warnMax: 35.0,
              onWarnChanged: (val) {
                setState(() {
                  _ammoniaWarn = val;
                  if (_ammoniaHazard < _ammoniaWarn + 2.0) {
                    _ammoniaHazard = (_ammoniaWarn + 2.0).clamp(15.0, 45.0);
                  }
                });
              },
              hazardLabel: 'Critical Hazard Alert Threshold',
              hazardValue: _ammoniaHazard,
              hazardUnit: 'PPM',
              hazardMin: 15.0,
              hazardMax: 45.0,
              onHazardChanged: (val) {
                setState(() {
                  _ammoniaHazard = val;
                  if (_ammoniaWarn > _ammoniaHazard - 2.0) {
                    _ammoniaWarn = (_ammoniaHazard - 2.0).clamp(10.0, 35.0);
                  }
                });
              },
            ),
            const SizedBox(height: 16),

            // Temperature Configuration Card
            _buildThresholdCard(
              title: 'Temperature Fan Automation',
              subtitle: 'DHT22 Thermal Sensor Thresholds (°C)',
              icon: Icons.thermostat_rounded,
              color: AppTheme.dangerRose,
              warnLabel: 'Fan Auto-ON Trigger (Warm)',
              warnValue: _tempWarn,
              warnUnit: '°C',
              warnMin: 24.0,
              warnMax: 38.0,
              onWarnChanged: (val) {
                setState(() {
                  _tempWarn = val;
                  if (_tempHazard < _tempWarn + 1.5) {
                    _tempHazard = (_tempWarn + 1.5).clamp(28.0, 42.0);
                  }
                });
              },
              hazardLabel: 'Critical Heat Alert Threshold',
              hazardValue: _tempHazard,
              hazardUnit: '°C',
              hazardMin: 28.0,
              hazardMax: 42.0,
              onHazardChanged: (val) {
                setState(() {
                  _tempHazard = val;
                  if (_tempWarn > _tempHazard - 1.5) {
                    _tempWarn = (_tempHazard - 1.5).clamp(24.0, 38.0);
                  }
                });
              },
            ),
            const SizedBox(height: 20),

            // Save & Reset Actions
            Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.end,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.restore_rounded, size: 16),
                  label: const Text('Reset Defaults'),
                  onPressed: _isSaving ? null : () => _resetDefaults(coop),
                ),
                ElevatedButton.icon(
                  icon: _isSaving
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                        )
                      : const Icon(Icons.save_rounded, size: 16),
                  label: Text(_isSaving ? 'Saving...' : 'Save Configuration'),
                  onPressed: _isSaving ? null : () => _saveConfig(coop),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThresholdCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String warnLabel,
    required double warnValue,
    required String warnUnit,
    required double warnMin,
    required double warnMax,
    required ValueChanged<double> onWarnChanged,
    required String hazardLabel,
    required double hazardValue,
    required String hazardUnit,
    required double hazardMin,
    required double hazardMax,
    required ValueChanged<double> onHazardChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.darkCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(color: AppTheme.darkTextPrimary, fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppTheme.darkCardBorder),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(warnLabel, style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12.5, fontWeight: FontWeight.w600)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${warnValue.toStringAsFixed(1)} $warnUnit',
                  style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13),
                ),
              ),
            ],
          ),
          Slider(
            value: warnValue.clamp(warnMin, warnMax),
            min: warnMin,
            max: warnMax,
            divisions: ((warnMax - warnMin) * 2).round(),
            activeColor: color,
            inactiveColor: AppTheme.darkCardBorder,
            onChanged: onWarnChanged,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(hazardLabel, style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12.5, fontWeight: FontWeight.w600)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.dangerRose.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${hazardValue.toStringAsFixed(1)} $hazardUnit',
                  style: const TextStyle(color: AppTheme.dangerRose, fontWeight: FontWeight.w800, fontSize: 13),
                ),
              ),
            ],
          ),
          Slider(
            value: hazardValue.clamp(hazardMin, hazardMax),
            min: hazardMin,
            max: hazardMax,
            divisions: ((hazardMax - hazardMin) * 2).round(),
            activeColor: AppTheme.dangerRose,
            inactiveColor: AppTheme.darkCardBorder,
            onChanged: onHazardChanged,
          ),
        ],
      ),
    );
  }
}
