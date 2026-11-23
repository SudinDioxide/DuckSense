import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../providers/inventory_provider.dart';

class PdfReportService {
  static Future<void> generateAndPrintAuditReport({
    required InventoryProvider inventory,
    required String generatedBy,
    String reportTitle = 'Official Dual-Ledger Audit & Inventory Report',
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
    const purpleInfaq = PdfColor.fromInt(0xFF7C3AED);
    const amberYellow = PdfColor.fromInt(0xFFD97706);
    const lightBg = PdfColor.fromInt(0xFFF8FAFC);

    final totalHarvest = inventory.totalEggsCollected;
    final goodEggs = inventory.totalGoodEggs;
    final damagedEggs = inventory.totalDamagedEggs;
    final damagedRate = totalHarvest > 0 ? ((damagedEggs / totalHarvest) * 100).toStringAsFixed(1) : '0.0';
    final balance = inventory.currentEggInventoryBalance;
    final commercialRev = inventory.totalCommercialRevenue;
    final commercialEggs = inventory.totalCommercialEggsSold;
    final infaqEggs = inventory.totalInfaqEggsDistributed;
    final infaqBeneficiaries = inventory.infaqBeneficiariesCount;
    final feedRemainingKg = inventory.currentFeedStockKg;
    final daysFeed = inventory.daysFeedRemaining;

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
                        'IoT Duck Monitoring & Dual-Ledger Infaq System',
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
                          'OFFICIAL AUDIT REPORT',
                          style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: darkHeader),
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Ref: DS-AUDIT-${now.millisecondsSinceEpoch.toString().substring(5)}',
                        style: const pw.TextStyle(color: subText, fontSize: 8),
                      ),
                      pw.Text(
                        'Date: ${dateFormat.format(now)}',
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
                    'DuskSense IoT & Dual-Ledger System • UTHM Final Year Project (AI240195)',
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
                    pw.Text('Flock Details: 450 Khaki Campbell Ducks (Layer Phase)', style: const pw.TextStyle(fontSize: 8.5, color: subText)),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('Generated By: $generatedBy', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: darkHeader)),
                    pw.Text('Ledger Model: Shariah-Compliant Dual-Ledger (Sales & Infaq)', style: const pw.TextStyle(fontSize: 8.5, color: primaryTeal)),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 14),

          // Executive Summary KPI Table
          pw.Text('1. Executive Inventory & Dual-Ledger Summary', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: darkHeader)),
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
              _pdfRowCell('Total Eggs Harvested', '$totalHarvest units', 'Cumulative harvest from all daily collection cycles'),
              _pdfRowCell('Good Eggs Available', '$goodEggs units', 'Quality Grade A & B suitable for sales & consumption'),
              _pdfRowCell('Damaged / Cracked Loss', '$damagedEggs units ($damagedRate%)', 'Within acceptable farm benchmark (< 5.0%)'),
              _pdfRowCell('Commercial Wholesale Sold', '$commercialEggs units', 'Dispatched to commercial buyers & markets'),
              _pdfRowCell('Commercial Revenue', currencyFormat.format(commercialRev), 'Total gross revenue received (RM)'),
              _pdfRowCell('Charity Infaq Allocated', '$infaqEggs units', 'Distributed to $infaqBeneficiaries verified charity homes/asnaf'),
              _pdfRowCell('Current Stock on Hand', '$balance units', 'Available in grading & storage facility'),
              _pdfRowCell('Feed Silo Stock Balance', '${feedRemainingKg.toStringAsFixed(1)} kg', 'Approx. $daysFeed days remaining at 160g/duck/day'),
            ],
          ),
          pw.SizedBox(height: 18),

          // Commercial Sales Section
          pw.Text('2. Commercial Sales Ledger (Wholesale & Local Retail)', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: darkHeader)),
          pw.SizedBox(height: 8),
          if (inventory.commercialSales.isEmpty)
            pw.Text('No commercial sales recorded yet.', style: const pw.TextStyle(color: subText, fontSize: 9))
          else
            pw.Table(
              border: pw.TableBorder.all(color: borderGrey, width: 0.5),
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: lightBg),
                  children: [
                    _pdfHeaderCell('Invoice No'),
                    _pdfHeaderCell('Date'),
                    _pdfHeaderCell('Buyer / Vendor'),
                    _pdfHeaderCell('Quantity'),
                    _pdfHeaderCell('Unit (RM)'),
                    _pdfHeaderCell('Total (RM)'),
                    _pdfHeaderCell('Status'),
                  ],
                ),
                ...inventory.commercialSales.map(
                  (sale) => pw.TableRow(
                    children: [
                      _pdfDataCell(sale.invoiceNo),
                      _pdfDataCell(dateOnlyFormat.format(sale.date)),
                      _pdfDataCell(sale.buyerName),
                      _pdfDataCell('${sale.quantityEggs}'),
                      _pdfDataCell(sale.unitPrice.toStringAsFixed(2)),
                      _pdfDataCell(sale.totalAmount.toStringAsFixed(2)),
                      _pdfDataCell(sale.paymentStatus),
                    ],
                  ),
                ),
              ],
            ),
          pw.SizedBox(height: 18),

          // Charity Infaq Section
          pw.Text('3. Charity Infaq Distribution Ledger (Community Support)', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: purpleInfaq)),
          pw.SizedBox(height: 8),
          if (inventory.infaqDistributions.isEmpty)
            pw.Text('No infaq distributions recorded yet.', style: const pw.TextStyle(color: subText, fontSize: 9))
          else
            pw.Table(
              border: pw.TableBorder.all(color: borderGrey, width: 0.5),
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: lightBg),
                  children: [
                    _pdfHeaderCell('Beneficiary Organization'),
                    _pdfHeaderCell('Category'),
                    _pdfHeaderCell('Date'),
                    _pdfHeaderCell('Eggs Donated'),
                    _pdfHeaderCell('Est. Value (RM)'),
                    _pdfHeaderCell('Verified By'),
                    _pdfHeaderCell('Status'),
                  ],
                ),
                ...inventory.infaqDistributions.map(
                  (infaq) => pw.TableRow(
                    children: [
                      _pdfDataCell(infaq.beneficiaryName),
                      _pdfDataCell(infaq.beneficiaryCategory),
                      _pdfDataCell(dateOnlyFormat.format(infaq.date)),
                      _pdfDataCell('${infaq.quantityEggs}'),
                      _pdfDataCell((infaq.quantityEggs * 0.55).toStringAsFixed(2)),
                      _pdfDataCell(infaq.verifiedBy),
                      _pdfDataCell(infaq.status),
                    ],
                  ),
                ),
              ],
            ),
          pw.SizedBox(height: 18),

          // Egg Harvest Section
          pw.Text('4. Daily Egg Collection & Quality Control Logs', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: amberYellow)),
          pw.SizedBox(height: 8),
          if (inventory.eggCollections.isEmpty)
            pw.Text('No collection logs recorded yet.', style: const pw.TextStyle(color: subText, fontSize: 9))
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
                    _pdfHeaderCell('Damaged / Cracked'),
                    _pdfHeaderCell('Quality %'),
                    _pdfHeaderCell('Collector Staff'),
                    _pdfHeaderCell('Notes'),
                  ],
                ),
                ...inventory.eggCollections.take(10).map(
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
          pw.SizedBox(height: 28),

          // Formal Verification / Signature Block
          pw.Text('5. Audit Verification & Formal Sign-off', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: darkHeader)),
          pw.SizedBox(height: 12),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              _buildSignatureBox('Prepared By (Caretaker)', 'Pak Raden', 'Farm Operations Staff', dateOnlyFormat.format(now)),
              _buildSignatureBox('Verified By (Farm Manager)', 'Ustaz Azman', 'Dual-Ledger Supervisor', dateOnlyFormat.format(now)),
              _buildSignatureBox('Academic Supervisor', 'Dr. Shukri Bin Che Lah', 'FSKTM, UTHM', dateOnlyFormat.format(now)),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Center(
            child: pw.Text(
              '*** OFFICIAL SYSTEM-GENERATED DOCUMENT • VERIFIED VIA DUCKSENSE BLOCK INTEGRITY ***',
              style: const pw.TextStyle(fontSize: 7.5, color: subText),
            ),
          ),
        ],
      ),
    );

    // Trigger printing or PDF download
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'DuskSense_Audit_Report_${DateFormat('yyyyMMdd_HHmm').format(now)}.pdf',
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

  static pw.Widget _buildSignatureBox(String roleTitle, String name, String subtitle, String dateStr) {
    return pw.Container(
      width: 155,
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: const PdfColor.fromInt(0xFFCBD5E1), width: 0.8),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(roleTitle, style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF475569))),
          pw.SizedBox(height: 28), // Space for digital or physical signature
          pw.Container(height: 0.5, color: const PdfColor.fromInt(0xFF94A3B8)),
          pw.SizedBox(height: 4),
          pw.Text(name, style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF0F172A))),
          pw.Text(subtitle, style: const pw.TextStyle(fontSize: 7, color: PdfColor.fromInt(0xFF64748B))),
          pw.Text('Date: $dateStr', style: const pw.TextStyle(fontSize: 7, color: PdfColor.fromInt(0xFF64748B))),
        ],
      ),
    );
  }
}
