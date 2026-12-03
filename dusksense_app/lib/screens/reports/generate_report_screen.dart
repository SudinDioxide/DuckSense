import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/coop_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/pdf_report_service.dart';
import '../../theme/app_theme.dart';

class GenerateReportScreen extends StatefulWidget {
  const GenerateReportScreen({super.key});

  @override
  State<GenerateReportScreen> createState() => _GenerateReportScreenState();
}

class _GenerateReportScreenState extends State<GenerateReportScreen> {
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  String _activePreset = 'Last 30 Days';

  bool _includeSummary = true;
  bool _includeSales = true;
  bool _includeHarvests = true;
  bool _includeFeed = true;
  bool _includeAlerts = false;

  final TextEditingController _titleController =
      TextEditingController(text: 'Coop Alpha Operations & Sales Audit Report');
  bool _isExporting = false;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _applyPreset(String preset) {
    final now = DateTime.now();
    setState(() {
      _activePreset = preset;
      _endDate = DateTime(now.year, now.month, now.day, 23, 59, 59);
      if (preset == 'Today') {
        _startDate = DateTime(now.year, now.month, now.day);
      } else if (preset == 'Last 7 Days') {
        _startDate = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 7));
      } else if (preset == 'Last 30 Days') {
        _startDate = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 30));
      } else if (preset == 'This Month') {
        _startDate = DateTime(now.year, now.month, 1);
      } else if (preset == 'All Time') {
        _startDate = DateTime(2025, 1, 1);
      }
    });
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime(2030, 12, 31),
    );
    if (picked == null) return;
    setState(() {
      _activePreset = 'Custom';
      if (isStart) {
        _startDate = DateTime(picked.year, picked.month, picked.day);
        if (_startDate.isAfter(_endDate)) {
          _endDate = DateTime(picked.year, picked.month, picked.day, 23, 59, 59);
        }
      } else {
        _endDate = DateTime(picked.year, picked.month, picked.day, 23, 59, 59);
        if (_endDate.isBefore(_startDate)) {
          _startDate = DateTime(picked.year, picked.month, picked.day);
        }
      }
    });
  }

  bool _inPeriod(DateTime dt) {
    final start = DateTime(_startDate.year, _startDate.month, _startDate.day);
    final end = DateTime(_endDate.year, _endDate.month, _endDate.day, 23, 59, 59);
    return !dt.isBefore(start) && !dt.isAfter(end);
  }

  Future<void> _exportReport(
    InventoryProvider inv,
    CoopProvider coop,
    AuthProvider auth,
  ) async {
    if (!_includeSummary && !_includeSales && !_includeHarvests && !_includeFeed && !_includeAlerts) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one report section to include.'),
          backgroundColor: AppTheme.dangerRose,
        ),
      );
      return;
    }

    setState(() => _isExporting = true);
    try {
      final userName = auth.currentUser?.displayName ?? 'Farm Manager';
      await PdfReportService.generateAndPrintAuditReport(
        inventory: inv,
        generatedBy: '$userName (${auth.currentUser?.roleDisplayName ?? "Farm Manager"})',
        reportTitle: _titleController.text.trim().isEmpty
            ? 'Coop Alpha Operations & Sales Audit Report'
            : _titleController.text.trim(),
        startDate: _startDate,
        endDate: _endDate,
        includeSummary: _includeSummary,
        includeSales: _includeSales,
        includeHarvests: _includeHarvests,
        includeFeed: _includeFeed,
        includeAlerts: _includeAlerts,
        alerts: coop.alerts,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Custom PDF report generated successfully.'),
          backgroundColor: AppTheme.primaryEmerald,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to generate PDF: $e'),
          backgroundColor: AppTheme.dangerRose,
        ),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inv = context.watch<InventoryProvider>();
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
                  'Only Farm Managers can generate and export financial & operations reports.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.darkTextMuted, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final dateFmt = DateFormat('dd MMM yyyy');
    final currencyFmt = NumberFormat.currency(locale: 'en_MY', symbol: 'RM ');

    final filteredHarvests = inv.eggCollections.where((e) => _inPeriod(e.date)).toList();
    final filteredSales = inv.commercialSales.where((e) => _inPeriod(e.date)).toList();
    final filteredAlerts = coop.alerts.where((e) => _inPeriod(e.timestamp)).toList();

    final periodEggs = filteredHarvests.fold<int>(0, (s, e) => s + e.totalEggs);
    final periodRevenue = filteredSales.fold<double>(0.0, (s, e) => s + e.totalAmount);

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero Header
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
                        colors: [AppTheme.purpleInfaq, Color(0xFF6366F1)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Icon(Icons.picture_as_pdf_rounded, color: Colors.white, size: 22),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Custom Report Generator',
                          style: TextStyle(
                            color: AppTheme.darkTextPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Filter by period and customize sections based on your audit or operational needs',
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

            // 1. Period Filter Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.darkCardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '1. Filter Report Period',
                    style: TextStyle(color: AppTheme.darkTextPrimary, fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['Today', 'Last 7 Days', 'Last 30 Days', 'This Month', 'All Time'].map((preset) {
                      final selected = _activePreset == preset;
                      return ChoiceChip(
                        label: Text(preset),
                        selected: selected,
                        selectedColor: AppTheme.primaryTeal,
                        backgroundColor: AppTheme.darkBg,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : AppTheme.darkTextSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                        onSelected: (_) => _applyPreset(preset),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      _buildDateButton(
                        label: 'Start Date',
                        dateText: dateFmt.format(_startDate),
                        onTap: () => _pickDate(isStart: true),
                      ),
                      _buildDateButton(
                        label: 'End Date',
                        dateText: dateFmt.format(_endDate),
                        onTap: () => _pickDate(isStart: false),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. Customize Report Sections Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.darkCardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '2. Customize Report Content',
                    style: TextStyle(color: AppTheme.darkTextPrimary, fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _titleController,
                    style: const TextStyle(color: AppTheme.darkTextPrimary, fontSize: 13),
                    decoration: const InputDecoration(
                      labelText: 'Report Title',
                      labelStyle: TextStyle(color: AppTheme.darkTextMuted, fontSize: 12),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: AppTheme.darkCardBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: AppTheme.primaryTeal),
                      ),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Executive Summary & Stock Balance', style: TextStyle(color: AppTheme.darkTextPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                    subtitle: const Text('KPI totals for eggs harvested, revenue, and stock balance', style: TextStyle(color: AppTheme.darkTextMuted, fontSize: 11)),
                    value: _includeSummary,
                    activeThumbColor: AppTheme.primaryTeal,
                    onChanged: (v) => setState(() => _includeSummary = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Commercial Sales Ledger', style: TextStyle(color: AppTheme.darkTextPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                    subtitle: Text('${filteredSales.length} sales records (${currencyFmt.format(periodRevenue)}) in selected period', style: const TextStyle(color: AppTheme.darkTextMuted, fontSize: 11)),
                    value: _includeSales,
                    activeThumbColor: AppTheme.primaryEmerald,
                    onChanged: (v) => setState(() => _includeSales = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Daily Egg Harvest Logs', style: TextStyle(color: AppTheme.darkTextPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                    subtitle: Text('${filteredHarvests.length} harvest logs ($periodEggs eggs) in selected period', style: const TextStyle(color: AppTheme.darkTextMuted, fontSize: 11)),
                    value: _includeHarvests,
                    activeThumbColor: AppTheme.accentAmber,
                    onChanged: (v) => setState(() => _includeHarvests = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Feed Silo & Depletion Forecast', style: TextStyle(color: AppTheme.darkTextPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                    subtitle: Text('Current stock: ${inv.currentFeedStockKg.toStringAsFixed(0)} kg (~${inv.daysFeedRemaining} days left)', style: const TextStyle(color: AppTheme.darkTextMuted, fontSize: 11)),
                    value: _includeFeed,
                    activeThumbColor: AppTheme.duckYellow,
                    onChanged: (v) => setState(() => _includeFeed = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('System Alerts & Hazard Logs', style: TextStyle(color: AppTheme.darkTextPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                    subtitle: Text('${filteredAlerts.length} alert entries in selected period', style: const TextStyle(color: AppTheme.darkTextMuted, fontSize: 11)),
                    value: _includeAlerts,
                    activeThumbColor: AppTheme.dangerRose,
                    onChanged: (v) => setState(() => _includeAlerts = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. Preview Summary & Generate Button
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primaryTeal.withValues(alpha: 0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Period Summary: ${dateFmt.format(_startDate)} - ${dateFmt.format(_endDate)}',
                    style: const TextStyle(color: AppTheme.primaryTeal, fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 20,
                    runSpacing: 8,
                    children: [
                      Text('Harvest Records: ${filteredHarvests.length} ($periodEggs eggs)', style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12)),
                      Text('Sales Records: ${filteredSales.length} (${currencyFmt.format(periodRevenue)})', style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12)),
                      Text('Alerts: ${filteredAlerts.length}', style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: _isExporting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.picture_as_pdf_rounded, size: 18),
                      label: Text(
                        _isExporting ? 'Generating PDF...' : 'Generate & Export PDF Report',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.purpleInfaq,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _isExporting ? null : () => _exportReport(inv, coop, auth),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateButton({
    required String label,
    required String dateText,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.darkBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.darkCardBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.calendar_today_rounded, size: 15, color: AppTheme.primaryTeal),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: AppTheme.darkTextMuted, fontSize: 10)),
                Text(dateText, style: const TextStyle(color: AppTheme.darkTextPrimary, fontSize: 12.5, fontWeight: FontWeight.w700)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
