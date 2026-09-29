import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/coop_provider.dart';
import '../theme/app_theme.dart';

class FanControlCard extends StatelessWidget {
  const FanControlCard({super.key});

  @override
  Widget build(BuildContext context) {
    final coop = context.watch<CoopProvider>();
    final actuator = coop.currentActuator;
    final isFanOn = actuator.exhaustFan;
    final isManual = actuator.manualOverride;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isFanOn ? AppTheme.primaryTeal.withValues(alpha: 0.5) : AppTheme.darkCardBorder,
          width: isFanOn ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isFanOn ? AppTheme.primaryTeal.withValues(alpha: 0.2) : AppTheme.darkCardBorder,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.air_rounded,
                      color: isFanOn ? AppTheme.primaryTeal : AppTheme.darkTextMuted,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Dual-Mode Ventilation (5V Relay)',
                        style: TextStyle(
                          color: AppTheme.darkTextPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        isManual ? 'Mode: Remote Manual Override' : 'Mode: Autonomous Smart Logic',
                        style: TextStyle(
                          color: isManual ? AppTheme.accentAmber : AppTheme.primaryEmerald,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isFanOn ? AppTheme.primaryEmerald.withValues(alpha: 0.15) : AppTheme.darkBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isFanOn ? AppTheme.primaryEmerald.withValues(alpha: 0.4) : AppTheme.darkCardBorder,
                  ),
                ),
                child: Text(
                  isFanOn ? 'FAN RUNNING (${actuator.fanSpeed}%)' : 'FAN IDLE (0%)',
                  style: TextStyle(
                    color: isFanOn ? AppTheme.primaryEmerald : AppTheme.darkTextMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: AppTheme.darkCardBorder, height: 1),
          const SizedBox(height: 14),

          // Control Switches Responsive Layout
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 500;
              final items = [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.darkBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Manual Override',
                              style: TextStyle(
                                color: AppTheme.darkTextPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              isManual ? 'Auto logic bypassed' : 'Autonomous sensors active',
                              style: const TextStyle(
                                color: AppTheme.darkTextMuted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: isManual,
                        activeThumbColor: AppTheme.accentAmber,
                        onChanged: (val) {
                          coop.toggleManualOverride(val);
                        },
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.darkBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Fan Relay Power',
                              style: TextStyle(
                                color: AppTheme.darkTextPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              !isManual ? 'Lock (Enable Override)' : (isFanOn ? 'Relay Energized' : 'Relay Open'),
                              style: TextStyle(
                                color: isManual ? AppTheme.darkTextSecondary : AppTheme.darkTextMuted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: isFanOn,
                        activeThumbColor: AppTheme.primaryTeal,
                        onChanged: isManual
                            ? (val) {
                                coop.setExhaustFanManual(val);
                              }
                            : null,
                      ),
                    ],
                  ),
                ),
              ];

              if (isNarrow) {
                return Column(
                  children: [
                    items[0],
                    const SizedBox(height: 10),
                    items[1],
                  ],
                );
              } else {
                return Row(
                  children: [
                    Expanded(child: items[0]),
                    const SizedBox(width: 12),
                    Expanded(child: items[1]),
                  ],
                );
              }
            },
          ),

          const SizedBox(height: 14),

          // Simulation Actions Wrap
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.darkBg.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.darkCardBorder.withValues(alpha: 0.5)),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.science_outlined, color: AppTheme.accentAmber, size: 16),
                    SizedBox(width: 6),
                    Text(
                      'Simulation Tests:',
                      style: TextStyle(
                        color: AppTheme.darkTextSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.warning_amber_rounded, size: 14, color: AppTheme.accentAmber),
                      label: const Text('Simulate NH3 Spike', style: TextStyle(fontSize: 11, color: AppTheme.accentAmber)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.accentAmber),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      ),
                      onPressed: () {
                        coop.triggerTestHazard();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('⚠️ Hazard Ammonia spike injected: Automated fan triggered!'),
                            backgroundColor: AppTheme.accentAmber,
                          ),
                        );
                      },
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.volume_up_rounded, size: 14, color: AppTheme.dangerRose),
                      label: const Text('Simulate Predator AI', style: TextStyle(fontSize: 11, color: AppTheme.dangerRose)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.dangerRose),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      ),
                      onPressed: () {
                        coop.triggerTestPredator();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('🚨 Edge AI Predator anomaly triggered: Siren activated!'),
                            backgroundColor: AppTheme.dangerRose,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
