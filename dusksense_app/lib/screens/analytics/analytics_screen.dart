import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/coop_provider.dart';
import '../../theme/app_theme.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inv = context.watch<InventoryProvider>();
    final coop = context.watch<CoopProvider>();

    final dailyFeedConsumption = (coop.flockSize * 0.160).toStringAsFixed(1);
    final daysRemaining = inv.daysFeedRemaining;
    final depletionDateStr = DateFormat('dd MMMM yyyy').format(inv.estimatedFeedDepletionDate);

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Predictive Analytics & Coop Insights',
                      style: TextStyle(
                        color: AppTheme.darkTextPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      'AI Forecasting: Feed Depletion, Ambient Stress Index & Laying Rates',
                      style: TextStyle(
                        color: AppTheme.darkTextSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add_shopping_cart_rounded, size: 16),
                  label: const Text('Restock Feed (100kg)'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryTeal),
                  onPressed: () {
                    inv.restockFeed(100.0);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Feed inventory updated: +100kg added to silo'),
                        backgroundColor: AppTheme.primaryTeal,
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Feed Stock & Depletion Forecast Card
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF1E293B),
                    AppTheme.darkCard,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.primaryTeal.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryTeal.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.inventory_rounded, color: AppTheme.primaryTeal, size: 24),
                          ),
                          const SizedBox(width: 14),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Predictive Feed Depletion Engine',
                                style: TextStyle(
                                  color: AppTheme.darkTextPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Triggered by Cloud Cron Job • Based on 450 Layer Ducks (160g/duck/day)',
                                style: TextStyle(color: AppTheme.darkTextMuted, fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: daysRemaining <= 3 ? AppTheme.dangerRose.withOpacity(0.2) : AppTheme.primaryEmerald.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: daysRemaining <= 3 ? AppTheme.dangerRose : AppTheme.primaryEmerald,
                          ),
                        ),
                        child: Text(
                          daysRemaining <= 3 ? 'CRITICAL RESTOCK NEEDED' : 'STOCK ADEQUATE',
                          style: TextStyle(
                            color: daysRemaining <= 3 ? AppTheme.dangerRose : AppTheme.primaryEmerald,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(color: AppTheme.darkCardBorder),
                  const SizedBox(height: 16),

                  // 3 Metric columns
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildForecastColumn(
                        label: 'Current Silo Stock',
                        value: '${inv.currentFeedStockKg.toStringAsFixed(0)} kg',
                        color: AppTheme.darkTextPrimary,
                      ),
                      _buildForecastColumn(
                        label: 'Daily Flock Burn Rate',
                        value: '$dailyFeedConsumption kg / day',
                        color: AppTheme.accentAmber,
                      ),
                      _buildForecastColumn(
                        label: 'Days Remaining',
                        value: '$daysRemaining Days',
                        color: daysRemaining <= 3 ? AppTheme.dangerRose : AppTheme.primaryEmerald,
                      ),
                      _buildForecastColumn(
                        label: 'Projected Depletion Date',
                        value: depletionDateStr,
                        color: AppTheme.infoSky,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Correlation Analysis & Biological Health Insights
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.darkCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.darkCardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.insights_rounded, color: AppTheme.accentAmber, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Ammonia vs. Egg Laying Rate Correlation',
                              style: TextStyle(
                                color: AppTheme.darkTextPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Poultry science models indicate prolonged ammonia (>20 PPM) causes respiratory mucosal irritation, reducing feed conversion and lowering daily laying yield by 8-15%.',
                          style: TextStyle(color: AppTheme.darkTextSecondary, fontSize: 13, height: 1.4),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.darkBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Current Coop Laying Efficiency:', style: TextStyle(color: AppTheme.darkTextMuted, fontSize: 12)),
                              Text('86.6% (Optimal)', style: TextStyle(color: AppTheme.primaryEmerald, fontWeight: FontWeight.w700, fontSize: 13)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.darkCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.darkCardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.security_rounded, color: AppTheme.purpleInfaq, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Edge AI Predator Risk Score',
                              style: TextStyle(
                                color: AppTheme.darkTextPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'INMP441 I2S microphone samples audio at 16kHz continuously. Edge Impulse TinyML neural network inference operates on-device without cloud latency to scare away predators immediately.',
                          style: TextStyle(color: AppTheme.darkTextSecondary, fontSize: 13, height: 1.4),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.darkBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Audio Classification Latency:', style: TextStyle(color: AppTheme.darkTextMuted, fontSize: 12)),
                              Text('14 ms (Edge DMA)', style: TextStyle(color: AppTheme.primaryEmerald, fontWeight: FontWeight.w700, fontSize: 13)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForecastColumn({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.darkTextMuted, fontSize: 11)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
