import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final currencyFormat = NumberFormat.currency(locale: 'en_MY', symbol: 'RM ');

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inv = context.watch<InventoryProvider>();
    final auth = context.watch<AuthProvider>();
    final isManager = auth.isFarmManager;

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Bar with Actions
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Dual-Ledger Inventory & Infaq',
                      style: TextStyle(
                        color: AppTheme.darkTextPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      'Commercial Sales vs. NGO Charity Infaq (${auth.currentUser?.roleDisplayName ?? "User"})',
                      style: const TextStyle(
                        color: AppTheme.darkTextSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add_task_rounded, size: 15),
                      label: const Text('Log Daily Harvest', style: TextStyle(fontSize: 12)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryEmerald,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      onPressed: () => _showLogCollectionDialog(context, inv, auth),
                    ),
                    if (isManager)
                      ElevatedButton.icon(
                        icon: const Icon(Icons.point_of_sale_rounded, size: 15),
                        label: const Text('Record Sale', style: TextStyle(fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryTeal,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        onPressed: () => _showRecordSaleDialog(context, inv, auth),
                      ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.volunteer_activism_rounded, size: 15),
                      label: const Text('Distribute Infaq', style: TextStyle(fontSize: 12)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.purpleInfaq,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      onPressed: () => _showRecordInfaqDialog(context, inv, auth),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 4 Summary Metrics Cards
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 700;
                return GridView.count(
                  crossAxisCount: isWide ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: isWide ? 1.5 : 1.25,
                  children: [
                    _buildSummaryCard(
                      title: 'Total Eggs Harvested',
                      value: '${inv.totalEggsCollected}',
                      subtitle: 'Good: ${inv.totalGoodEggs} | Loss: ${inv.totalDamagedEggs}',
                      icon: Icons.egg_rounded,
                      color: AppTheme.accentAmber,
                    ),
                    _buildSummaryCard(
                      title: 'Commercial Revenue',
                      value: currencyFormat.format(inv.totalCommercialRevenue),
                      subtitle: '${inv.totalCommercialEggsSold} eggs sold wholesale',
                      icon: Icons.payments_rounded,
                      color: AppTheme.primaryEmerald,
                    ),
                    _buildSummaryCard(
                      title: 'Infaq Distributed',
                      value: '${inv.totalInfaqEggsDistributed} Eggs',
                      subtitle: 'To ${inv.infaqBeneficiariesCount} Charity Beneficiaries',
                      icon: Icons.volunteer_activism_rounded,
                      color: AppTheme.purpleInfaq,
                    ),
                    _buildSummaryCard(
                      title: 'Coop Stock Balance',
                      value: '${inv.currentEggInventoryBalance} Eggs',
                      subtitle: 'Ready in grading facility',
                      icon: Icons.inventory_2_rounded,
                      color: AppTheme.infoSky,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),

            // Tab Bar for Dual Ledger
            Container(
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.darkCardBorder),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorColor: AppTheme.primaryTeal,
                indicatorWeight: 3,
                labelColor: AppTheme.darkTextPrimary,
                unselectedLabelColor: AppTheme.darkTextMuted,
                labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                tabs: const [
                  Tab(icon: Icon(Icons.volunteer_activism_rounded, size: 18), text: 'Charity Infaq Ledger'),
                  Tab(icon: Icon(Icons.storefront_rounded, size: 18), text: 'Commercial Sales Ledger'),
                  Tab(icon: Icon(Icons.history_rounded, size: 18), text: 'Daily Egg Collection Logs'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Tab View Contents
            SizedBox(
              height: 480,
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab 1: Infaq Ledger
                  _buildInfaqLedgerTab(inv),
                  // Tab 2: Commercial Sales Ledger
                  _buildCommercialSalesTab(inv, isManager),
                  // Tab 3: Daily Egg Collection Logs
                  _buildDailyHarvestTab(inv),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.darkCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppTheme.darkTextSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: AppTheme.darkTextPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfaqLedgerTab(InventoryProvider inv) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.darkCardBorder),
      ),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: inv.infaqDistributions.length,
        separatorBuilder: (_, __) => const Divider(color: AppTheme.darkCardBorder, height: 1),
        itemBuilder: (context, index) {
          final item = inv.infaqDistributions[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.purpleInfaq.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.favorite_rounded, color: AppTheme.purpleInfaq, size: 22),
            ),
            title: Row(
              children: [
                Text(
                  item.beneficiaryName,
                  style: const TextStyle(
                    color: AppTheme.darkTextPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.purpleInfaq.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    item.beneficiaryCategory,
                    style: const TextStyle(color: AppTheme.purpleInfaq, fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${DateFormat('dd MMM yyyy').format(item.date)} • Verified by: ${item.verifiedBy}\nNote: ${item.notes ?? "Direct infaq distribution"}',
                style: const TextStyle(color: AppTheme.darkTextMuted, fontSize: 12),
              ),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${item.quantityEggs} Eggs',
                  style: const TextStyle(
                    color: AppTheme.purpleInfaq,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const Text(
                  'DELIVERED (FREE)',
                  style: TextStyle(
                    color: AppTheme.primaryEmerald,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCommercialSalesTab(InventoryProvider inv, bool isManager) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.darkCardBorder),
      ),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: inv.commercialSales.length,
        separatorBuilder: (_, __) => const Divider(color: AppTheme.darkCardBorder, height: 1),
        itemBuilder: (context, index) {
          final item = inv.commercialSales[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.primaryEmerald.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.receipt_long_rounded, color: AppTheme.primaryEmerald, size: 22),
            ),
            title: Row(
              children: [
                Text(
                  item.buyerName,
                  style: const TextStyle(
                    color: AppTheme.darkTextPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.darkBg,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    item.invoiceNo,
                    style: const TextStyle(color: AppTheme.darkTextMuted, fontSize: 10, fontFamily: 'monospace'),
                  ),
                ),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${DateFormat('dd MMM yyyy').format(item.date)} • ${item.quantityEggs} eggs @ RM ${item.unitPrice.toStringAsFixed(2)}/unit\nRecorded by: ${item.recordedBy}',
                style: const TextStyle(color: AppTheme.darkTextMuted, fontSize: 12),
              ),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  currencyFormat.format(item.totalAmount),
                  style: const TextStyle(
                    color: AppTheme.primaryEmerald,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryEmerald.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    item.paymentStatus,
                    style: const TextStyle(
                      color: AppTheme.primaryEmerald,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDailyHarvestTab(InventoryProvider inv) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.darkCardBorder),
      ),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: inv.eggCollections.length,
        separatorBuilder: (_, __) => const Divider(color: AppTheme.darkCardBorder, height: 1),
        itemBuilder: (context, index) {
          final item = inv.eggCollections[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.accentAmber.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.egg_alt_rounded, color: AppTheme.accentAmber, size: 22),
            ),
            title: Text(
              '${DateFormat('EEEE, dd MMM yyyy').format(item.date)}',
              style: const TextStyle(
                color: AppTheme.darkTextPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Logged by: ${item.loggedBy}\nNotes: ${item.notes ?? "Regular morning nest inspection"}',
                style: const TextStyle(color: AppTheme.darkTextMuted, fontSize: 12),
              ),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${item.totalEggs} Collected',
                  style: const TextStyle(
                    color: AppTheme.darkTextPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                Text(
                  '${item.goodEggs} Good • ${item.damagedEggs} Broken',
                  style: const TextStyle(
                    color: AppTheme.accentAmber,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showLogCollectionDialog(BuildContext context, InventoryProvider inv, AuthProvider auth) {
    final goodCtrl = TextEditingController(text: '390');
    final damagedCtrl = TextEditingController(text: '8');
    final notesCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.darkCard,
        title: const Text('Log Daily Coop Egg Collection', style: TextStyle(color: AppTheme.darkTextPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: goodCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppTheme.darkTextPrimary),
              decoration: const InputDecoration(labelText: 'Good / Marketable Eggs'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: damagedCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppTheme.darkTextPrimary),
              decoration: const InputDecoration(labelText: 'Damaged / Cracked Eggs'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesCtrl,
              style: const TextStyle(color: AppTheme.darkTextPrimary),
              decoration: const InputDecoration(labelText: 'Inspection Notes (Optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final good = int.tryParse(goodCtrl.text) ?? 0;
              final damaged = int.tryParse(damagedCtrl.text) ?? 0;
              inv.logDailyCollection(
                goodEggs: good,
                damagedEggs: damaged,
                loggedBy: auth.currentUser?.displayName ?? 'Caretaker',
                notes: notesCtrl.text.isEmpty ? null : notesCtrl.text,
              );
              Navigator.pop(ctx);
            },
            child: const Text('Save Record'),
          ),
        ],
      ),
    );
  }

  void _showRecordSaleDialog(BuildContext context, InventoryProvider inv, AuthProvider auth) {
    final buyerCtrl = TextEditingController(text: 'Koperasi Pasar Sentral');
    final qtyCtrl = TextEditingController(text: '500');
    final priceCtrl = TextEditingController(text: '0.55');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.darkCard,
        title: const Text('Record Commercial Wholesale Sale', style: TextStyle(color: AppTheme.darkTextPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: buyerCtrl,
              style: const TextStyle(color: AppTheme.darkTextPrimary),
              decoration: const InputDecoration(labelText: 'Buyer / Retail Partner Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppTheme.darkTextPrimary),
              decoration: const InputDecoration(labelText: 'Quantity (Eggs)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(color: AppTheme.darkTextPrimary),
              decoration: const InputDecoration(labelText: 'Unit Price (RM / egg)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final qty = int.tryParse(qtyCtrl.text) ?? 0;
              final price = double.tryParse(priceCtrl.text) ?? 0.50;
              inv.recordCommercialSale(
                buyerName: buyerCtrl.text,
                quantityEggs: qty,
                unitPrice: price,
                recordedBy: auth.currentUser?.displayName ?? 'Farm Manager',
              );
              Navigator.pop(ctx);
            },
            child: const Text('Record Sale'),
          ),
        ],
      ),
    );
  }

  void _showRecordInfaqDialog(BuildContext context, InventoryProvider inv, AuthProvider auth) {
    final benCtrl = TextEditingController(text: 'Madrasah Tahfiz Al-Hidayah');
    final catCtrl = TextEditingController(text: 'Tahfiz School');
    final qtyCtrl = TextEditingController(text: '200');
    final notesCtrl = TextEditingController(text: 'Infaq for student nutritional breakfast.');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.darkCard,
        title: const Text('Distribute Charity Infaq', style: TextStyle(color: AppTheme.darkTextPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: benCtrl,
              style: const TextStyle(color: AppTheme.darkTextPrimary),
              decoration: const InputDecoration(labelText: 'Beneficiary / Orphanage Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: catCtrl,
              style: const TextStyle(color: AppTheme.darkTextPrimary),
              decoration: const InputDecoration(labelText: 'Category (Orphanage, B40, School)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppTheme.darkTextPrimary),
              decoration: const InputDecoration(labelText: 'Quantity (Eggs)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesCtrl,
              style: const TextStyle(color: AppTheme.darkTextPrimary),
              decoration: const InputDecoration(labelText: 'Notes / Distribution Purpose'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.purpleInfaq),
            onPressed: () {
              final qty = int.tryParse(qtyCtrl.text) ?? 0;
              inv.recordInfaqDistribution(
                beneficiaryName: benCtrl.text,
                beneficiaryCategory: catCtrl.text,
                quantityEggs: qty,
                verifiedBy: auth.currentUser?.displayName ?? 'Caretaker',
                notes: notesCtrl.text,
              );
              Navigator.pop(ctx);
            },
            child: const Text('Approve Infaq'),
          ),
        ],
      ),
    );
  }
}
