import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../data/models/models.dart';

// ============================================================
// IQBAL TRADERS — پرنٹنگ سروس
// تھرمل رسید + A4 رپورٹ
// ============================================================

class PrintService {
  // ============================================================
  // فروخت رسید — تھرمل (58mm / 80mm)
  // ============================================================
  static Future<void> printSaleReceipt({
    required Sale sale,
    required Customer customer,
    required List<StockItem> stockItems,
    required String shopName,
  }) async {
    final doc = pw.Document();

    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat(
        58 * PdfPageFormat.mm,
        double.infinity,
        marginAll: 4 * PdfPageFormat.mm,
      ),
      build: (pw.Context ctx) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            // ہیڈر
            pw.Text(shopName,
                style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 2),
            pw.Text('فروخت رسید',
                style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
            pw.Divider(thickness: 1),

            // تاریخ اور نمبر
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('تاریخ: ${sale.date}', style: const pw.TextStyle(fontSize: 8)),
                pw.Text('رسید #${sale.id}', style: const pw.TextStyle(fontSize: 8)),
              ],
            ),
            pw.Text('کسٹمر: ${customer.name}',
                style: const pw.TextStyle(fontSize: 9)),
            pw.Divider(thickness: 0.5),

            // آئٹمز
            pw.Table(
              columnWidths: {
                0: const pw.FlexColumnWidth(3),
                1: const pw.FlexColumnWidth(1.5),
                2: const pw.FlexColumnWidth(1.5),
                3: const pw.FlexColumnWidth(2),
              },
              children: [
                // ہیڈر رو
                pw.TableRow(children: [
                  pw.Text('آئٹم', style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold)),
                  pw.Text('مقدار', style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold)),
                  pw.Text('ریٹ', style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold)),
                  pw.Text('کل', style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.right),
                ]),
                // آئٹم رو
                ...sale.items.map((item) {
                  final stockItem = stockItems.firstWhere((i, orElse: () => _empty()) => i.id == item.itemId, orElse: () => StockItem(id: 0, name: '?', category: '', purchaseRate: 0, quantity: 0, alertLimit: 0, purchaseHistory: [], createdAt: ''),
                  );
                  return pw.TableRow(children: [
                    pw.Text(stockItem.name, style: const pw.TextStyle(fontSize: 8)),
                    pw.Text('${item.qty}${stockItem.unit}', style: const pw.TextStyle(fontSize: 8)),
                    pw.Text(item.rate.toStringAsFixed(0), style: const pw.TextStyle(fontSize: 8)),
                    pw.Text(item.total.toStringAsFixed(0), style: const pw.TextStyle(fontSize: 8), textAlign: pw.TextAlign.right),
                  ]);
                }),
              ],
            ),
            pw.Divider(thickness: 0.5),

            // ٹوٹل
            if (sale.discount > 0)
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                pw.Text('ڈسکاؤنٹ:', style: const pw.TextStyle(fontSize: 8)),
                pw.Text('-Rs. ${sale.discount.toStringAsFixed(2)}', style: const pw.TextStyle(fontSize: 8)),
              ]),
            if (sale.fee > 0)
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                pw.Text('اضافی:', style: const pw.TextStyle(fontSize: 8)),
                pw.Text('+Rs. ${sale.fee.toStringAsFixed(2)}', style: const pw.TextStyle(fontSize: 8)),
              ]),
            pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
              pw.Text('کل:', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
              pw.Text('Rs. ${sale.total.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
            ]),
            pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
              pw.Text('نقد:', style: const pw.TextStyle(fontSize: 8)),
              pw.Text('Rs. ${sale.cashReceived.toStringAsFixed(2)}', style: const pw.TextStyle(fontSize: 8)),
            ]),
            if (sale.creditAmount > 0)
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                pw.Text('بقایا:', style: const pw.TextStyle(fontSize: 8)),
                pw.Text('Rs. ${sale.creditAmount.toStringAsFixed(2)}', style: const pw.TextStyle(fontSize: 8)),
              ]),
            pw.Divider(thickness: 1),

            // فوٹر
            if (sale.note != null && sale.note!.isNotEmpty)
              pw.Text('نوٹ: ${sale.note}', style: const pw.TextStyle(fontSize: 7)),
            pw.SizedBox(height: 4),
            pw.Text('شکریہ! دوبارہ تشریف لائیں',
                style: const pw.TextStyle(fontSize: 8),
                textAlign: pw.TextAlign.center),
            pw.SizedBox(height: 8),
          ],
        );
      },
    ));

    await Printing.layoutPdf(
      onLayout: (_) => doc.save(),
      name: 'Sale_Receipt_${sale.id}',
    );
  }

  // ============================================================
  // A4 رپورٹ پرنٹ
  // ============================================================
  static Future<void> printA4Report({
    required String title,
    required String shopName,
    required String dateRange,
    required List<Map<String, String>> rows,
    required Map<String, String> summary,
  }) async {
    final doc = pw.Document();

    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(20),
      header: (pw.Context ctx) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(shopName,
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.Text(title,
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.Text('مدت: $dateRange',
              style: const pw.TextStyle(fontSize: 10)),
          pw.Divider(thickness: 1.5),
        ],
      ),
      footer: (pw.Context ctx) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('IQBAL TRADERS — خودکار رپورٹ',
              style: const pw.TextStyle(fontSize: 8)),
          pw.Text('صفحہ ${ctx.pageNumber} / ${ctx.pagesCount}',
              style: const pw.TextStyle(fontSize: 8)),
        ],
      ),
      build: (pw.Context ctx) => [
        // سمری باکسز
        if (summary.isNotEmpty) ...[
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
            ),
            child: pw.Wrap(
              spacing: 20,
              runSpacing: 10,
              children: summary.entries.map((e) => pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(e.key, style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                  pw.Text(e.value, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                ],
              )).toList(),
            ),
          ),
          pw.SizedBox(height: 12),
        ],

        // ڈیٹا ٹیبل
        if (rows.isNotEmpty) ...[
          pw.TableHelper.fromTextArray(
            headers: rows.first.keys.toList(),
            data: rows.map((r) => r.values.toList()).toList(),
            headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
            cellStyle: const pw.TextStyle(fontSize: 8),
            cellAlignment: pw.Alignment.centerRight,
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            columnWidths: const {0: pw.FlexColumnWidth(2)},
          ),
        ],
      ],
    ));

    await Printing.layoutPdf(
      onLayout: (_) => doc.save(),
      name: title,
    );
  }

  // ============================================================
  // کسٹمر بیان پرنٹ (Account Statement)
  // ============================================================
  static Future<void> printCustomerStatement({
    required Customer customer,
    required String shopName,
  }) async {
    final doc = pw.Document();

    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(20),
      header: (pw.Context ctx) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(shopName,
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.Text('کسٹمر کھاتہ — ${customer.name}',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
          if (customer.phone.isNotEmpty)
            pw.Text('📞 ${customer.phone}', style: const pw.TextStyle(fontSize: 9)),
          pw.Divider(thickness: 1),
        ],
      ),
      build: (pw.Context ctx) => [
        // موجودہ بیلنس
        pw.Container(
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(),
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('موجودہ بیلنس:',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
              pw.Text('Rs. ${customer.balance.toStringAsFixed(2)}',
                  style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 14,
                      color: customer.balance > 0 ? PdfColors.red : PdfColors.green)),
            ],
          ),
        ),
        pw.SizedBox(height: 12),

        // لین دین تاریخچہ
        pw.Text('لین دین تاریخچہ',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
        pw.SizedBox(height: 6),
        pw.TableHelper.fromTextArray(
          headers: ['تاریخ', 'قسم', 'رقم', 'نوٹ'],
          data: customer.transactions.map((t) => [
            t.date,
            t.type,
            'Rs. ${t.amount.abs().toStringAsFixed(2)}',
            t.note ?? '',
          ]).toList(),
          headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
          cellStyle: const pw.TextStyle(fontSize: 8),
          border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
        ),
      ],
    ));

    await Printing.layoutPdf(
      onLayout: (_) => doc.save(),
      name: 'Customer_${customer.name}',
    );
  }

  // ============================================================
  // سپلائر بیان
  // ============================================================
  static Future<void> printSupplierStatement({
    required Supplier supplier,
    required String shopName,
  }) async {
    final doc = pw.Document();

    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(20),
      header: (pw.Context ctx) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(shopName,
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.Text('سپلائر کھاتہ — ${supplier.name}',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
          pw.Divider(thickness: 1),
        ],
      ),
      build: (pw.Context ctx) => [
        pw.Container(
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(border: pw.Border.all()),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('موجودہ بیلنس:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
              pw.Text('Rs. ${supplier.balance.toStringAsFixed(2)}',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14,
                      color: supplier.balance > 0 ? PdfColors.red : PdfColors.green)),
            ],
          ),
        ),
        pw.SizedBox(height: 12),
        pw.TableHelper.fromTextArray(
          headers: ['تاریخ', 'قسم', 'رقم', 'نوٹ'],
          data: supplier.transactions.map((t) => [
            t.date, t.type,
            'Rs. ${t.amount.abs().toStringAsFixed(2)}',
            t.note ?? '',
          ]).toList(),
          headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
          cellStyle: const pw.TextStyle(fontSize: 8),
          border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
        ),
      ],
    ));

    await Printing.layoutPdf(
      onLayout: (_) => doc.save(),
      name: 'Supplier_${supplier.name}',
    );
  }

  // ============================================================
  // اسٹاک رپورٹ A4
  // ============================================================
  static Future<void> printStockReport({
    required List<StockItem> items,
    required String shopName,
  }) async {
    final doc = pw.Document();
    final totalValue = items.fold(0.0, (s, i) => s + (i.quantity * i.purchaseRate));

    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(20),
      header: (pw.Context ctx) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(shopName,
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.Text('اسٹاک رپورٹ — ${DateTime.now().toIso8601String().split('T')[0]}',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
          pw.Divider(thickness: 1),
        ],
      ),
      build: (pw.Context ctx) => [
        pw.Container(
          padding: const pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(border: pw.Border.all()),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('کل آئٹمز: ${items.length}',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text('کل مالیت: Rs. ${totalValue.toStringAsFixed(2)}',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ],
          ),
        ),
        pw.SizedBox(height: 10),
        pw.TableHelper.fromTextArray(
          headers: ['آئٹم', 'کیٹیگری', 'مقدار', 'یونٹ', 'WAC ریٹ', 'مالیت', 'الرٹ'],
          data: items.map((i) => [
            i.name,
            i.category,
            i.quantity.toStringAsFixed(2),
            i.unit,
            'Rs. ${i.purchaseRate.toStringAsFixed(2)}',
            'Rs. ${(i.quantity * i.purchaseRate).toStringAsFixed(0)}',
            i.isLowStock ? '⚠️ کم' : '✅',
          ]).toList(),
          headerStyle: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
          cellStyle: const pw.TextStyle(fontSize: 8),
          border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
        ),
      ],
    ));

    await Printing.layoutPdf(
      onLayout: (_) => doc.save(),
      name: 'Stock_Report',
    );
  }
}
