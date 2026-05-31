import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/models/models.dart';

// ============================================================
// IQBAL TRADERS — Excel Export Service
// تمام رپورٹس Excel میں برآمد
// ============================================================

class ExcelExportService {
  // ============================================================
  // فروخت رپورٹ
  // ============================================================
  static Future<String> exportSalesReport({
    required List<Sale> sales,
    required List<Customer> customers,
    required List<StockItem> stockItems,
    required String shopName,
    required String dateRange,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['فروخت رپورٹ'];

    // ہیڈر اسٹائل
    final headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#667eea'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
    );

    // ہیڈر رو
    final headers = ['رسید #', 'تاریخ', 'کسٹمر', 'آئٹمز', 'سب ٹوٹل', 'ڈسکاؤنٹ', 'اضافی', 'کل', 'نقد', 'بقایا', 'نوٹ'];
    for (int i = 0; i < headers.length; i++) {
      final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
      cell.value = TextCellValue(headers[i]);
      cell.cellStyle = headerStyle;
    }

    // ڈیٹا رو
    double totalAmount = 0, totalCash = 0, totalCredit = 0;
    for (int r = 0; r < sales.length; r++) {
      final sale = sales[r];
      final customer = customers.firstWhere(
        (c) => c.id == sale.customerId,
        orElse: () => Customer(id: 0, name: '-', phone: '', address: '', balance: 0, transactions: [], createdAt: ''),
      );
      final itemDesc = sale.items.map((si) {
        final item = stockItems.firstWhere((i) => i.id == si.itemId, orElse: () => StockItem(id: 0, name: '?', category: '', purchaseRate: 0, quantity: 0, alertLimit: 0, purchaseHistory: [], createdAt: ''),
        );
        return '${item.name} ×${si.qty}${item.unit}@${si.rate.toStringAsFixed(2)}';
      }).join(' | ');

      final subTotal = sale.items.fold(0.0, (s, i) => s + i.total);
      final rowData = [
        sale.id.toString(),
        sale.date,
        customer.name,
        itemDesc,
        subTotal.toStringAsFixed(2),
        sale.discount.toStringAsFixed(2),
        sale.fee.toStringAsFixed(2),
        sale.total.toStringAsFixed(2),
        sale.cashReceived.toStringAsFixed(2),
        sale.creditAmount.toStringAsFixed(2),
        sale.note ?? '',
      ];

      totalAmount += sale.total;
      totalCash += sale.cashReceived;
      totalCredit += sale.creditAmount;

      for (int c = 0; c < rowData.length; c++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1));
        cell.value = TextCellValue(rowData[c]);
        if (r % 2 == 0) {
          cell.cellStyle = CellStyle(backgroundColorHex: ExcelColor.fromHexString('#F8F9FA'));
        }
      }
    }

    // ٹوٹل رو
    final totalRow = sales.length + 1;
    final totalStyle = CellStyle(bold: true, backgroundColorHex: ExcelColor.fromHexString('#E8F5E9'));
    final totals = ['', '', 'مجموعہ', '', '', '', '', totalAmount.toStringAsFixed(2), totalCash.toStringAsFixed(2), totalCredit.toStringAsFixed(2), ''];
    for (int c = 0; c < totals.length; c++) {
      final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: totalRow));
      cell.value = TextCellValue(totals[c]);
      cell.cellStyle = totalStyle;
    }

    // فائل محفوظ
    return await _saveExcel(excel, 'Sales_Report_${DateTime.now().millisecondsSinceEpoch}');
  }

  // ============================================================
  // خریداری رپورٹ
  // ============================================================
  static Future<String> exportPurchaseReport({
    required List<Purchase> purchases,
    required List<Supplier> suppliers,
    required List<StockItem> stockItems,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['خریداری رپورٹ'];

    final headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#fd7e14'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
    );

    final headers = ['#', 'تاریخ', 'سپلائر', 'آئٹمز', 'کل', 'ڈسکاؤنٹ', 'ادا', 'بقایا', 'نوٹ'];
    for (int i = 0; i < headers.length; i++) {
      final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
      cell.value = TextCellValue(headers[i]);
      cell.cellStyle = headerStyle;
    }

    for (int r = 0; r < purchases.length; r++) {
      final p = purchases[r];
      final supplier = suppliers.firstWhere(
        (s) => s.id == p.supplierId,
        orElse: () => Supplier(id: 0, name: '-', phone: '', address: '', balance: 0, transactions: [], createdAt: ''),
      );
      final itemDesc = p.items.map((pi) {
        final item = stockItems.firstWhere(
          (i) => i.id == pi.itemId,
          orElse: () => StockItem(id: 0, name: '?', category: '', purchaseRate: 0, quantity: 0, alertLimit: 0, purchaseHistory: [], createdAt: ''),
        );
        return '${item.name} ×${pi.qty}${item.unit}@${pi.rate.toStringAsFixed(2)}';
      }).join(' | ');

      final rowData = [
        p.id.toString(), p.date, supplier.name, itemDesc,
        p.total.toStringAsFixed(2), p.discount.toStringAsFixed(2),
        p.cashPaid.toStringAsFixed(2), p.creditAmount.toStringAsFixed(2), p.note ?? '',
      ];

      for (int c = 0; c < rowData.length; c++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1));
        cell.value = TextCellValue(rowData[c]);
      }
    }

    return await _saveExcel(excel, 'Purchases_Report_${DateTime.now().millisecondsSinceEpoch}');
  }

  // ============================================================
  // اخراجات رپورٹ
  // ============================================================
  static Future<String> exportExpensesReport({
    required List<Expense> expenses,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['اخراجات'];

    final headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#dc3545'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
    );

    final headers = ['#', 'تاریخ', 'کیٹیگری', 'رقم', 'نوٹ'];
    for (int i = 0; i < headers.length; i++) {
      final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
      cell.value = TextCellValue(headers[i]);
      cell.cellStyle = headerStyle;
    }

    // کیٹیگری وار خلاصہ شیٹ
    final summarySheet = excel['کیٹیگری خلاصہ'];
    final Map<String, double> catTotals = {};
    for (final e in expenses) {
      catTotals[e.category] = (catTotals[e.category] ?? 0) + e.amount;
    }

    int sr = 0;
    for (final entry in catTotals.entries.toList()..sort((a, b) => b.value.compareTo(a.value))) {
      summarySheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: sr)).value = TextCellValue(entry.key);
      summarySheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: sr)).value = TextCellValue(entry.value.toStringAsFixed(2));
      sr++;
    }

    double total = 0;
    for (int r = 0; r < expenses.length; r++) {
      final e = expenses[r];
      total += e.amount;
      final rowData = [(r + 1).toString(), e.date, e.category, e.amount.toStringAsFixed(2), e.note ?? ''];
      for (int c = 0; c < rowData.length; c++) {
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1)).value = TextCellValue(rowData[c]);
      }
    }

    // ٹوٹل
    final t = expenses.length + 1;
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: t)).value = TextCellValue('مجموعہ');
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: t)).value = TextCellValue(total.toStringAsFixed(2));

    return await _saveExcel(excel, 'Expenses_Report_${DateTime.now().millisecondsSinceEpoch}');
  }

  // ============================================================
  // اسٹاک رپورٹ
  // ============================================================
  static Future<String> exportStockReport({
    required List<StockItem> stockItems,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['اسٹاک'];

    final headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#17a2b8'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
    );

    final headers = ['#', 'آئٹم', 'کیٹیگری', 'مقدار', 'یونٹ', 'WAC ریٹ', 'مالیت', 'الرٹ حد', 'حالت'];
    for (int i = 0; i < headers.length; i++) {
      final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
      cell.value = TextCellValue(headers[i]);
      cell.cellStyle = headerStyle;
    }

    double totalValue = 0;
    for (int r = 0; r < stockItems.length; r++) {
      final item = stockItems[r];
      final value = item.quantity * item.purchaseRate;
      totalValue += value;

      final rowData = [
        (r + 1).toString(), item.name, item.category,
        item.quantity.toStringAsFixed(2), item.unit,
        item.purchaseRate.toStringAsFixed(2), value.toStringAsFixed(2),
        item.alertLimit.toStringAsFixed(2),
        item.isLowStock ? 'کم اسٹاک ⚠️' : 'ٹھیک ✅',
      ];

      for (int c = 0; c < rowData.length; c++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1));
        cell.value = TextCellValue(rowData[c]);
        if (item.isLowStock) {
          cell.cellStyle = CellStyle(backgroundColorHex: ExcelColor.fromHexString('#FFF3CD'));
        }
      }
    }

    // ٹوٹل
    final t = stockItems.length + 1;
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: t)).value = TextCellValue('مجموعہ مالیت');
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: t)).value = TextCellValue(totalValue.toStringAsFixed(2));

    return await _saveExcel(excel, 'Stock_Report_${DateTime.now().millisecondsSinceEpoch}');
  }

  // ============================================================
  // کسٹمرز رپورٹ
  // ============================================================
  static Future<String> exportCustomersReport({
    required List<Customer> customers,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['کسٹمرز'];

    final headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#667eea'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
    );

    final headers = ['#', 'نام', 'فون', 'پتہ', 'بیلنس', 'حالت'];
    for (int i = 0; i < headers.length; i++) {
      final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
      cell.value = TextCellValue(headers[i]);
      cell.cellStyle = headerStyle;
    }

    for (int r = 0; r < customers.length; r++) {
      final c = customers[r];
      final rowData = [
        (r + 1).toString(), c.name, c.phone, c.address,
        c.balance.toStringAsFixed(2),
        c.balance > 0 ? 'واجب الادا' : c.balance < 0 ? 'اضافی' : 'برابر',
      ];
      for (int col = 0; col < rowData.length; col++) {
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: r + 1)).value = TextCellValue(rowData[col]);
      }
    }

    return await _saveExcel(excel, 'Customers_Report_${DateTime.now().millisecondsSinceEpoch}');
  }

  // ============================================================
  // مکمل رپورٹ (تمام شیٹس)
  // ============================================================
  static Future<String> exportCompleteReport({
    required List<Sale> sales,
    required List<Purchase> purchases,
    required List<Expense> expenses,
    required List<Customer> customers,
    required List<Supplier> suppliers,
    required List<StockItem> stockItems,
    required double cashInHand,
    required double netProfit,
    required String shopName,
  }) async {
    final excel = Excel.createExcel();

    // خلاصہ شیٹ
    final summary = excel['خلاصہ'];
    final headerStyle = CellStyle(bold: true, backgroundColorHex: ExcelColor.fromHexString('#343a40'), fontColorHex: ExcelColor.fromHexString('#FFFFFF'));

    summary.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0)).value = TextCellValue(shopName);
    summary.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0)).cellStyle = CellStyle(bold: true, fontSize: 14);
    summary.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 1)).value = TextCellValue('رپورٹ تاریخ: ${DateTime.now().toIso8601String().split('T')[0]}');

    final summaryData = [
      ['کل فروخت', sales.fold(0.0, (s, x) => s + x.total).toStringAsFixed(2)],
      ['کل خریداری', purchases.fold(0.0, (s, x) => s + x.total).toStringAsFixed(2)],
      ['کل اخراجات', expenses.fold(0.0, (s, x) => s + x.amount).toStringAsFixed(2)],
      ['کیش ان ہینڈ', cashInHand.toStringAsFixed(2)],
      ['خالص منافع', netProfit.toStringAsFixed(2)],
      ['کسٹمر واجبات', customers.fold(0.0, (s, c) => s + (c.balance > 0 ? c.balance : 0)).toStringAsFixed(2)],
      ['سپلائر واجبات', suppliers.fold(0.0, (s, x) => s + (x.balance > 0 ? x.balance : 0)).toStringAsFixed(2)],
      ['اسٹاک مالیت', stockItems.fold(0.0, (s, i) => s + (i.quantity * i.purchaseRate)).toStringAsFixed(2)],
    ];

    for (int r = 0; r < summaryData.length; r++) {
      summary.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: r + 3)).value = TextCellValue(summaryData[r][0]);
      summary.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: r + 3)).value = TextCellValue('Rs. ${summaryData[r][1]}');
    }

    // فروخت شیٹ
    _addSalesSheet(excel, sales, customers, stockItems);

    // خریداری شیٹ
    _addPurchasesSheet(excel, purchases, suppliers, stockItems);

    // اخراجات شیٹ
    _addExpensesSheet(excel, expenses);

    // اسٹاک شیٹ
    _addStockSheet(excel, stockItems);

    return await _saveExcel(excel, 'Complete_Report_${DateTime.now().millisecondsSinceEpoch}');
  }

  static void _addSalesSheet(Excel excel, List<Sale> sales, List<Customer> customers, List<StockItem> stockItems) {
    final sheet = excel['فروخت'];
    final headers = ['تاریخ', 'کسٹمر', 'کل', 'نقد', 'بقایا'];
    for (int i = 0; i < headers.length; i++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0)).value = TextCellValue(headers[i]);
    }
    for (int r = 0; r < sales.length; r++) {
      final s = sales[r];
      final c = customers.firstWhere((x) => x.id == s.customerId, orElse: () => Customer(id: 0, name: '-', phone: '', address: '', balance: 0, transactions: [], createdAt: ''));
      final row = [s.date, c.name, s.total.toStringAsFixed(2), s.cashReceived.toStringAsFixed(2), s.creditAmount.toStringAsFixed(2)];
      for (int col = 0; col < row.length; col++) {
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: r + 1)).value = TextCellValue(row[col]);
      }
    }
  }

  static void _addPurchasesSheet(Excel excel, List<Purchase> purchases, List<Supplier> suppliers, List<StockItem> stockItems) {
    final sheet = excel['خریداری'];
    final headers = ['تاریخ', 'سپلائر', 'کل', 'ادا', 'بقایا'];
    for (int i = 0; i < headers.length; i++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0)).value = TextCellValue(headers[i]);
    }
    for (int r = 0; r < purchases.length; r++) {
      final p = purchases[r];
      final s = suppliers.firstWhere((x) => x.id == p.supplierId, orElse: () => Supplier(id: 0, name: '-', phone: '', address: '', balance: 0, transactions: [], createdAt: ''));
      final row = [p.date, s.name, p.total.toStringAsFixed(2), p.cashPaid.toStringAsFixed(2), p.creditAmount.toStringAsFixed(2)];
      for (int col = 0; col < row.length; col++) {
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: r + 1)).value = TextCellValue(row[col]);
      }
    }
  }

  static void _addExpensesSheet(Excel excel, List<Expense> expenses) {
    final sheet = excel['اخراجات'];
    final headers = ['تاریخ', 'کیٹیگری', 'رقم', 'نوٹ'];
    for (int i = 0; i < headers.length; i++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0)).value = TextCellValue(headers[i]);
    }
    for (int r = 0; r < expenses.length; r++) {
      final e = expenses[r];
      final row = [e.date, e.category, e.amount.toStringAsFixed(2), e.note ?? ''];
      for (int col = 0; col < row.length; col++) {
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: r + 1)).value = TextCellValue(row[col]);
      }
    }
  }

  static void _addStockSheet(Excel excel, List<StockItem> stockItems) {
    final sheet = excel['اسٹاک'];
    final headers = ['آئٹم', 'کیٹیگری', 'مقدار', 'یونٹ', 'WAC ریٹ', 'مالیت'];
    for (int i = 0; i < headers.length; i++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0)).value = TextCellValue(headers[i]);
    }
    for (int r = 0; r < stockItems.length; r++) {
      final i = stockItems[r];
      final row = [i.name, i.category, i.quantity.toStringAsFixed(2), i.unit, i.purchaseRate.toStringAsFixed(2), (i.quantity * i.purchaseRate).toStringAsFixed(2)];
      for (int col = 0; col < row.length; col++) {
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: r + 1)).value = TextCellValue(row[col]);
      }
    }
  }

  // ============================================================
  // فائل محفوظ اور شیئر
  // ============================================================
  static Future<String> _saveExcel(Excel excel, String filename) async {
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/$filename.xlsx';
    final file = File(path);
    final bytes = excel.save();
    if (bytes != null) {
      await file.writeAsBytes(bytes);
    }
    return path;
  }

  static Future<void> shareFile(String path, {String? message}) async {
    await Share.shareXFiles(
      [XFile(path)],
      text: message ?? 'IQBAL TRADERS رپورٹ',
    );
  }
}
