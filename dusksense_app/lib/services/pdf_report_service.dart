import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/alert_model.dart';
import '../models/inventory_model.dart';
import '../providers/inventory_provider.dart';

class PdfReportService {
  static Future<void> generateAndPrintInvoice({
    required CommercialSale sale,
  }) async {
    final pdf = pw.Document();
    final dateOnlyFormat = DateFormat('dd MMM yyyy');
    final currencyFormat = NumberFormat.currency(locale: 'en_MY', symbol: 'RM ');

    const primaryTeal = PdfColor.fromInt(0xFF0D9488);
    const darkHeader = PdfColor.fromInt(0xFF0F172A);
    const subText = PdfColor.fromInt(0xFF475569);
    const borderGrey = PdfColor.fromInt(0xFFCBD5E1);
    const lightBg = PdfColor.fromInt(0xFFF8FAFC);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'DUCKSENSE SMART DUCK COOP',
                        style: pw.TextStyle(color: primaryTeal, fontSize: 18, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text('Commercial Wholesale & Egg Sales', style: const pw.TextStyle(color: darkHeader, fontSize: 11)),
                      pw.Text('Coop Alpha • Field Station 1', style: const pw.TextStyle(color: subText, fontSize: 9)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: pw.BoxDecoration(
                          color: lightBg,
                          border: pw.Border.all(color: primaryTeal),
                          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                        ),
                        child: pw.Text('OFFICIAL INVOICE', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: primaryTeal)),
                      ),
                      pw.SizedBox(height: 6),
                      pw.Text('Invoice No: ${sale.invoiceNo}', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: darkHeader)),
                      pw.Text('Sale Date: ${dateOnlyFormat.format(sale.date)}', style: const pw.TextStyle(fontSize: 9, color: subText)),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 16),
              pw.Divider(color: primaryTeal, thickness: 1.5),
              pw.SizedBox(height: 16),
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: lightBg,
                  border: pw.Border.all(color: borderGrey),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('BILLED TO:', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: subText)),
                        pw.SizedBox(height: 3),
                        pw.Text(sale.buyerName, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: darkHeader)),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('PAYMENT STATUS:', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: subText)),
                        pw.SizedBox(height: 3),
                        pw.Text(sale.paymentStatus, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: primaryTeal)),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Table(
                border: pw.TableBorder.all(color: borderGrey, width: 0.6),
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: lightBg),
                    children: [
                      _pdfHeaderCell('Description'),
                      _pdfHeaderCell('Quantity (Eggs)'),
                      _pdfHeaderCell('Unit Price (RM)'),
                      _pdfHeaderCell('Total Amount (RM)'),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      _pdfDataCell('Fresh Khaki Campbell Duck Eggs (Grade A/B)'),
                      _pdfDataCell('${sale.quantityEggs}'),
                      _pdfDataCell(sale.unitPrice.toStringAsFixed(2)),
                      _pdfDataCell(sale.totalAmount.toStringAsFixed(2)),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 16),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: pw.BoxDecoration(
                    color: lightBg,
                    border: pw.Border.all(color: primaryTeal),
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                  ),
                  child: pw.Text(
                    'TOTAL: ${currencyFormat.format(sale.totalAmount)}',
                    style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: primaryTeal),
                  ),
                ),
              ),
              pw.Spacer(),
              pw.Divider(color: borderGrey, thickness: 0.5),
              pw.SizedBox(height: 6),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Recorded By: ${sale.recordedBy}', style: const pw.TextStyle(fontSize: 8.5, color: subText)),
                  pw.Text('Thank you for your business • DuskSense Farm', style: const pw.TextStyle(fontSize: 8.5, color: subText)),
                ],
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Invoice_${sale.invoiceNo}.pdf',
    );
  }

  static Future<void> generateAndPrintAuditReport({
    required InventoryProvider inventory,
    required String generatedBy,
    String reportTitle = 'Official Farm Inventory & Sales Report',
    DateTime? startDate,
    DateTime? endDate,
    bool includeSummary = true,
    bool includeSales = true,
    bool includeHarvests = true,
    bool includeFeed = true,
    bool includeAlerts = false,
    List<SystemAlert> alerts = const [],
  }) async {
    final pdf = pw.Document();

    final now = DateTime.now();
    final dateFormat = DateFormat('dd MMM yyyy, HH:mm');
    final dateOnlyFormat = DateFormat('dd MMM yyyy');
    final currencyFormat = NumberFormat.currency(locale: 'en_MY', symbol: 'RM ');

    // Color definitions
    const primaryTeal = PdfColor.fromInt(0xFF0D9488);
    const darkHeader = PdfColor.fromInt(0xFF0F172A);
    const subText = PdfColor.fromInt(0xFF475569);
    const borderGrey = PdfColor.fromInt(0xFFCBD5E1);
    const amberYellow = PdfColor.fromInt(0xFFD97706);
    const lightBg = PdfColor.fromInt(0xFFF8FAFC);

    bool inRange(DateTime dt) {
      if (startDate == null && endDate == null) return true;
      final start = startDate != null
          ? DateTime(startDate.year, startDate.month, startDate.day)
          : DateTime(2000, 1, 1);
      final end = endDate != null
          ? DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59)
          : DateTime(2100, 12, 31);
      return !dt.isBefore(start) && !dt.isAfter(end);
    }

    final filteredHarvests = inventory.eggCollections.where((c) => inRange(c.date)).toList();
    final filteredSales = inventory.commercialSales.where((s) => inRange(s.date)).toList();
    final filteredAlerts = alerts.where((a) => inRange(a.timestamp)).toList();

    final totalHarvest = filteredHarvests.fold<int>(0, (sum, item) => sum + item.totalEggs);
    final goodEggs = filteredHarvests.fold<int>(0, (sum, item) => sum + item.goodEggs);
    final damagedEggs = filteredHarvests.fold<int>(0, (sum, item) => sum + item.damagedEggs);
    final damagedRate = totalHarvest > 0 ? ((damagedEggs / totalHarvest) * 100).toStringAsFixed(1) : '0.0';
    final commercialRev = filteredSales.fold<double>(0.0, (sum, item) => sum + item.totalAmount);
    final commercialEggs = filteredSales.fold<int>(0, (sum, item) => sum + item.quantityEggs);
    final balance = goodEggs - commercialEggs;
    final feedRemainingKg = inventory.currentFeedStockKg;
    final daysFeed = inventory.daysFeedRemaining;

    final periodLabel = (startDate != null && endDate != null)
        ? '${dateOnlyFormat.format(startDate)} - ${dateOnlyFormat.format(endDate)}'
        : 'All Recorded Dates';

    int sectionNum = 1;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'DUCKSENSE SMART DUCK COOP',
                        style: pw.TextStyle(
                          color: primaryTeal,
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      pw.Text(
                        reportTitle,
                        style: const pw.TextStyle(color: darkHeader, fontSize: 11),
                      ),
                      pw.Text(
                        'Faculty of Computer Science & Information Technology (FSKTM), UTHM',
                        style: const pw.TextStyle(color: subText, fontSize: 9),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: pw.BoxDecoration(
                          color: lightBg,
                          border: pw.Border.all(color: borderGrey),
                          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                        ),
                        child: pw.Text(
                          'OFFICIAL REPORT',
                          style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: darkHeader),
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Ref: DS-RPT-${now.millisecondsSinceEpoch.toString().substring(5)}',
                        style: const pw.TextStyle(color: subText, fontSize: 8),
                      ),
                      pw.Text(
                        'Generated: ${dateFormat.format(now)}',
                        style: const pw.TextStyle(color: subText, fontSize: 8),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Divider(color: primaryTeal, thickness: 1.5),
              pw.SizedBox(height: 10),
            ],
          );
        },
        footer: (pw.Context context) {
          return pw.Column(
            children: [
              pw.Divider(color: borderGrey, thickness: 0.5),
              pw.SizedBox(height: 4),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'DuskSense IoT & Farm Management System • UTHM Final Year Project (AI240195)',
                    style: const pw.TextStyle(color: subText, fontSize: 8),
                  ),
                  pw.Text(
                    'Page ${context.pageNumber} of ${context.pagesCount}',
                    style: const pw.TextStyle(color: subText, fontSize: 8),
                  ),
                ],
              ),
            ],
          );
        },
        build: (pw.Context context) => [
          // Project & Scope Meta Box
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: lightBg,
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
              border: pw.Border.all(color: borderGrey),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Farm Location: Coop Alpha (Field Station 1)', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: darkHeader)),
                    pw.Text('Flock Details: ${inventory.currentDuckCount} Live Khaki Campbell Ducks (${inventory.totalDeadDucks} mortality)', style: const pw.TextStyle(fontSize: 8.5, color: subText)),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('Generated By: $generatedBy', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: darkHeader)),
                    pw.Text('Report Period: $periodLabel', style: const pw.TextStyle(fontSize: 8.5, color: primaryTeal)),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 14),

          if (includeSummary) ...[
            pw.Text('${sectionNum++}. Executive Inventory & Sales Summary', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: darkHeader)),
            pw.SizedBox(height: 8),
            pw.Table(
              border: pw.TableBorder.all(color: borderGrey, width: 0.5),
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: lightBg),
                  children: [
                    _pdfHeaderCell('Category / Metric'),
                    _pdfHeaderCell('Quantity / Value'),
                    _pdfHeaderCell('Operational Context / Status'),
                  ],
                ),
                _pdfRowCell('Live Duck Count', '${inventory.currentDuckCount} ducks', '${inventory.totalDeadDucks} mortality recorded'),
                _pdfRowCell('Total Eggs Harvested', '$totalHarvest units', 'Cumulative harvest within selected period'),
                _pdfRowCell('Good Eggs Available', '$goodEggs units', 'Quality Grade A & B suitable for sales'),
                _pdfRowCell('Damaged / Cracked Loss', '$damagedEggs units ($damagedRate%)', 'Within acceptable farm benchmark (< 5.0%)'),
                _pdfRowCell('Commercial Wholesale Sold', '$commercialEggs units', 'Dispatched to commercial buyers & markets'),
                _pdfRowCell('Commercial Revenue', currencyFormat.format(commercialRev), 'Total gross revenue received (RM)'),
                _pdfRowCell('Period Stock Balance', '$balance units', 'Good eggs minus commercial sales in period'),
              ],
            ),
            pw.SizedBox(height: 18),
          ],

          if (includeSales) ...[
            pw.Text('${sectionNum++}. Commercial Sales Ledger (Wholesale & Retail)', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: darkHeader)),
            pw.SizedBox(height: 8),
            if (filteredSales.isEmpty)
              pw.Text('No commercial sales recorded in the selected period.', style: const pw.TextStyle(color: subText, fontSize: 9))
            else
              pw.Table(
                border: pw.TableBorder.all(color: borderGrey, width: 0.5),
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: lightBg),
                    children: [
                      _pdfHeaderCell('Invoice No'),
                      _pdfHeaderCell('Date'),
                      _pdfHeaderCell('Period'),
                      _pdfHeaderCell('Buyer / Vendor'),
                      _pdfHeaderCell('Qty'),
                      _pdfHeaderCell('Total (RM)'),
                      _pdfHeaderCell('Status'),
                    ],
                  ),
                  ...filteredSales.map(
                    (sale) => pw.TableRow(
                      children: [
                        _pdfDataCell(sale.invoiceNo),
                        _pdfDataCell(dateOnlyFormat.format(sale.date)),
                        _pdfDataCell(sale.period ?? '-'),
                        _pdfDataCell(sale.buyerName),
                        _pdfDataCell('${sale.quantityEggs}'),
                        _pdfDataCell(sale.totalAmount.toStringAsFixed(2)),
                        _pdfDataCell(sale.paymentStatus),
                      ],
                    ),
                  ),
                ],
              ),
            pw.SizedBox(height: 18),
          ],

          if (includeHarvests) ...[
            pw.Text('${sectionNum++}. Daily Egg Harvest & Quality Control Logs', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: amberYellow)),
            pw.SizedBox(height: 8),
            if (filteredHarvests.isEmpty)
              pw.Text('No harvest logs recorded in the selected period.', style: const pw.TextStyle(color: subText, fontSize: 9))
            else
              pw.Table(
                border: pw.TableBorder.all(color: borderGrey, width: 0.5),
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: lightBg),
                    children: [
                      _pdfHeaderCell('Date'),
                      _pdfHeaderCell('Total Collected'),
                      _pdfHeaderCell('Good Grade A/B'),
                      _pdfHeaderCell('Damaged'),
                      _pdfHeaderCell('Quality %'),
                      _pdfHeaderCell('Recorded By'),
                      _pdfHeaderCell('Notes'),
                    ],
                  ),
                  ...filteredHarvests.map(
                    (col) {
                      final qRate = col.totalEggs > 0 ? ((col.goodEggs / col.totalEggs) * 100).toStringAsFixed(1) : '100.0';
                      return pw.TableRow(
                        children: [
                          _pdfDataCell(dateOnlyFormat.format(col.date)),
                          _pdfDataCell('${col.totalEggs}'),
                          _pdfDataCell('${col.goodEggs}'),
                          _pdfDataCell('${col.damagedEggs}'),
                          _pdfDataCell('$qRate%'),
                          _pdfDataCell(col.loggedBy),
                          _pdfDataCell(col.notes ?? '-'),
                        ],
                      );
                    },
                  ),
                ],
              ),
            pw.SizedBox(height: 18),
          ],

          if (includeFeed) ...[
            pw.Text('${sectionNum++}. Feed Silo & Nutrition Reserve', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: primaryTeal)),
            pw.SizedBox(height: 8),
            pw.Table(
              border: pw.TableBorder.all(color: borderGrey, width: 0.5),
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: lightBg),
                  children: [
                    _pdfHeaderCell('Parameter'),
                    _pdfHeaderCell('Current Value'),
                    _pdfHeaderCell('Notes'),
                  ],
                ),
                _pdfRowCell('Current Silo Stock', '${feedRemainingKg.toStringAsFixed(1)} kg', 'Capacity: 500 kg'),
                _pdfRowCell('Daily Flock Consumption', '72.0 kg/day', '450 Khaki Campbell Ducks x 160g/day'),
                _pdfRowCell('Estimated Days Remaining', '$daysFeed days', 'Depletion by ${dateOnlyFormat.format(inventory.estimatedFeedDepletionDate)}'),
              ],
            ),
            pw.SizedBox(height: 18),
          ],

          if (includeAlerts) ...[
            pw.Text('${sectionNum++}. Environmental & Acoustic Alert Logs', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: darkHeader)),
            pw.SizedBox(height: 8),
            if (filteredAlerts.isEmpty)
              pw.Text('No system alerts recorded in the selected period.', style: const pw.TextStyle(color: subText, fontSize: 9))
            else
              pw.Table(
                border: pw.TableBorder.all(color: borderGrey, width: 0.5),
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: lightBg),
                    children: [
                      _pdfHeaderCell('Date'),
                      _pdfHeaderCell('Severity'),
                      _pdfHeaderCell('Title'),
                      _pdfHeaderCell('Status'),
                    ],
                  ),
                  ...filteredAlerts.map(
                    (a) => pw.TableRow(
                      children: [
                        _pdfDataCell(dateFormat.format(a.timestamp)),
                        _pdfDataCell(a.severity.name.toUpperCase()),
                        _pdfDataCell(a.title),
                        _pdfDataCell(a.acknowledged ? 'ACK (${a.acknowledgedBy ?? "Staff"})' : 'PENDING'),
                      ],
                    ),
                  ),
                ],
              ),
            pw.SizedBox(height: 18),
          ],

          // Formal Verification / Signature Block
          pw.Text('${sectionNum++}. Audit Verification & Formal Sign-off', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: darkHeader)),
          pw.SizedBox(height: 12),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              _buildSignatureBox('Prepared By (Caretaker)', 'Pak Raden', 'Farm Operations Staff', dateOnlyFormat.format(now), width: 235),
              _buildSignatureBox('Verified By (Farm Manager)', 'Ustaz Azman', 'Farm Operations Director', dateOnlyFormat.format(now), width: 235),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Center(
            child: pw.Text(
              '*** OFFICIAL SYSTEM-GENERATED DOCUMENT | VERIFIED VIA DUCKSENSE ***',
              style: const pw.TextStyle(fontSize: 7.5, color: subText),
            ),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'DuskSense_Report_${DateFormat('yyyyMMdd_HHmm').format(now)}.pdf',
    );
  }

  static pw.Widget _pdfHeaderCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF0F172A)),
      ),
    );
  }

  static pw.Widget _pdfDataCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4.5),
      child: pw.Text(
        text,
        style: const pw.TextStyle(fontSize: 8, color: PdfColor.fromInt(0xFF334155)),
      ),
    );
  }

  static pw.TableRow _pdfRowCell(String category, String value, String contextDesc) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4.5),
          child: pw.Text(category, style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF0F172A))),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4.5),
          child: pw.Text(value, style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF0D9488))),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4.5),
          child: pw.Text(contextDesc, style: const pw.TextStyle(fontSize: 8, color: PdfColor.fromInt(0xFF64748B))),
        ),
      ],
    );
  }

  static pw.Widget _buildSignatureBox(String roleTitle, String name, String subtitle, String dateStr, {double width = 235}) {
    return pw.Container(
      width: width,
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: const PdfColor.fromInt(0xFFCBD5E1), width: 0.8),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(roleTitle, style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF475569))),
          pw.SizedBox(height: 28),
          pw.Container(height: 0.5, color: const PdfColor.fromInt(0xFF94A3B8)),
          pw.SizedBox(height: 4),
          pw.Text(name, style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF0F172A))),
          pw.Text(subtitle, style: const pw.TextStyle(fontSize: 7, color: const PdfColor.fromInt(0xFF64748B))),
          pw.Text('Date: $dateStr', style: const pw.TextStyle(fontSize: 7, color: const PdfColor.fromInt(0xFF64748B))),
        ],
      ),
    );
  }
}
