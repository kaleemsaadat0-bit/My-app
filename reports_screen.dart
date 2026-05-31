import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/business_provider.dart';
import '../../../app/theme.dart';
import '../../../widgets/common_widgets.dart';
import '../../../data/models/models.dart';

// ============================================================
// رپورٹس اسکرین — تاریخ کے مطابق مکمل رپورٹ
// ============================================================

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  // تاریخ فلٹر
  String _fromDate = '';
  String _toDate = '';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    // آج کی تاریخ ڈیفالٹ
    final today = DateTime.now().toIso8601String().split('T')[0];
    _fromDate = today;
    _toDate = today;
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: DateTimeRange(
        start: DateTime.tryParse(_fromDate) ?? DateTime.now(),
        end: DateTime.tryParse(_toDate) ?? DateTime.now(),
      ),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (range != null) {
      setState(() {
        _fromDate = range.start.toIso8601String().split('T')[0];
        _toDate = range.end.toIso8601String().split('T')[0];
      });
    }
  }

  void _setPreset(String preset) {
    final now = DateTime.now();
    setState(() {
      switch (preset) {
        case 'آج':
          _fromDate = _toDate = now.toIso8601String().split('T')[0];
          break;
        case 'کل':
          final y = now.subtract(const Duration(days: 1));
          _fromDate = _toDate = y.toIso8601String().split('T')[0];
          break;
        case 'اس ہفتے':
          final start = now.subtract(Duration(days: now.weekday - 1));
          _fromDate = start.toIso8601String().split('T')[0];
          _toDate = now.toIso8601String().split('T')[0];
          break;
        case 'اس مہینے':
          _fromDate = DateTime(now.year, now.month, 1).toIso8601String().split('T')[0];
          _toDate = now.toIso8601String().split('T')[0];
          break;
        case 'اس سال':
          _fromDate = DateTime(now.year, 1, 1).toIso8601String().split('T')[0];
          _toDate = now.toIso8601String().split('T')[0];
          break;
        case 'تمام':
          _fromDate = '2000-01-01';
          _toDate = '2099-12-31';
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BusinessProvider>(builder: (context, bp, _) {
      final sales = bp.getSalesByDateRange(_fromDate, _toDate);
      final purchases = bp.getPurchasesByDateRange(_fromDate, _toDate);
      final expenses = bp.getExpensesByDateRange(_fromDate, _toDate);

      final totalSales = sales.fold(0.0, (s, x) => s + x.total);
      final totalPurchases = purchases.fold(0.0, (s, x) => s + x.total);
      final totalExpenses = expenses.fold(0.0, (s, x) => s + x.amount);
      final totalCashIn = sales.fold(0.0, (s, x) => s + x.cashReceived);
      final totalCashOut = purchases.fold(0.0, (s, x) => s + x.cashPaid) + totalExpenses;

      double grossProfit = 0;
      for (final sale in sales) {
        for (final item in sale.items) {
          final cost = item.costRate > 0
              ? item.costRate
              : bp.getWac(item.itemId);
          grossProfit += item.total - (cost * item.qty);
        }
      }
      final netProfit = grossProfit - totalExpenses;

      return Scaffold(
        appBar: AppBar(
          title: const Text('📊 رپورٹس'),
          backgroundColor: AppTheme.purple,
          actions: [
            IconButton(
              icon: const Icon(Icons.date_range),
              onPressed: _pickDateRange,
              tooltip: 'تاریخ منتخب کریں',
            ),
          ],
          bottom: TabBar(
            controller: _tabs,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            isScrollable: true,
            tabs: const [
              Tab(text: '📋 خلاصہ'),
              Tab(text: '🛒 فروخت'),
              Tab(text: '📦 خریداری'),
              Tab(text: '💸 اخراجات'),
            ],
          ),
        ),
        body: Column(
          children: [
            // تاریخ فلٹر بار
            Container(
              padding: const EdgeInsets.all(10),
              color: AppTheme.purple.withOpacity(0.9),
              child: Column(
                children: [
                  // پری سیٹ بٹن
                  SizedBox(
                    height: 34,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: ['آج', 'کل', 'اس ہفتے', 'اس مہینے', 'اس سال', 'تمام']
                          .map((p) => GestureDetector(
                                onTap: () => _setPreset(p),
                                child: Container(
                                  margin: const EdgeInsets.only(right: 6),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.white30),
                                  ),
                                  child: Text(p,
                                      style: const TextStyle(color: Colors.white, fontSize: 12)),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: _pickDateRange,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.date_range, size: 16, color: AppTheme.purple),
                          const SizedBox(width: 6),
                          Text(
                            '$_fromDate  ←  $_toDate',
                            style: const TextStyle(
                                color: AppTheme.purple, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  // ====== خلاصہ ======
                  _buildSummaryTab(
                    sales: sales, purchases: purchases, expenses: expenses,
                    totalSales: totalSales, totalPurchases: totalPurchases,
                    totalExpenses: totalExpenses, totalCashIn: totalCashIn,
                    totalCashOut: totalCashOut, grossProfit: grossProfit,
                    netProfit: netProfit, bp: bp,
                  ),

                  // ====== فروخت ======
                  _buildSalesTab(sales, bp),

                  // ====== خریداری ======
                  _buildPurchasesTab(purchases, bp),

                  // ====== اخراجات ======
                  _buildExpensesTab(expenses),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  // ====== خلاصہ ٹیب ======
  Widget _buildSummaryTab({
    required List<Sale> sales,
    required List<Purchase> purchases,
    required List<Expense> expenses,
    required double totalSales,
    required double totalPurchases,
    required double totalExpenses,
    required double totalCashIn,
    required double totalCashOut,
    required double grossProfit,
    required double netProfit,
    required BusinessProvider bp,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          // مین سمری گرڈ
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.4,
            children: [
              SummaryCard(
                title: '🛒 کل فروخت',
                amount: 'Rs. ${totalSales.toStringAsFixed(0)}',
                icon: Icons.shopping_cart,
                color: AppTheme.success,
                bgColor: AppTheme.success.withOpacity(0.08),
                subtitle: '${sales.length} ٹرانزیکشن',
              ),
              SummaryCard(
                title: '📦 کل خریداری',
                amount: 'Rs. ${totalPurchases.toStringAsFixed(0)}',
                icon: Icons.inventory_2,
                color: AppTheme.warning,
                bgColor: AppTheme.warning.withOpacity(0.08),
                subtitle: '${purchases.length} ٹرانزیکشن',
              ),
              SummaryCard(
                title: '💸 کل اخراجات',
                amount: 'Rs. ${totalExpenses.toStringAsFixed(0)}',
                icon: Icons.money_off,
                color: AppTheme.danger,
                bgColor: AppTheme.danger.withOpacity(0.08),
                subtitle: '${expenses.length} اندراج',
              ),
              SummaryCard(
                title: '📈 خالص منافع',
                amount: 'Rs. ${netProfit.toStringAsFixed(0)}',
                icon: Icons.trending_up,
                color: netProfit >= 0 ? AppTheme.success : AppTheme.danger,
                bgColor: (netProfit >= 0 ? AppTheme.success : AppTheme.danger).withOpacity(0.08),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // کیش فلو
          _reportSection(
            '💰 کیش فلو',
            AppTheme.primary,
            [
              _reportRow('کل نقد وصول', 'Rs. ${totalCashIn.toStringAsFixed(2)}', AppTheme.success),
              _reportRow('کل نقد ادائیگی', 'Rs. ${totalCashOut.toStringAsFixed(2)}', AppTheme.danger),
              _reportRow('خالص کیش فلو',
                  'Rs. ${(totalCashIn - totalCashOut).toStringAsFixed(2)}',
                  (totalCashIn - totalCashOut) >= 0 ? AppTheme.success : AppTheme.danger,
                  bold: true),
            ],
          ),
          const SizedBox(height: 12),

          // منافع تجزیہ
          _reportSection(
            '📈 منافع تجزیہ',
            AppTheme.success,
            [
              _reportRow('مجموعی منافع', 'Rs. ${grossProfit.toStringAsFixed(2)}', AppTheme.success),
              _reportRow('اخراجات', '- Rs. ${totalExpenses.toStringAsFixed(2)}', AppTheme.danger),
              const Divider(),
              _reportRow('خالص منافع', 'Rs. ${netProfit.toStringAsFixed(2)}',
                  netProfit >= 0 ? AppTheme.success : AppTheme.danger, bold: true),
            ],
          ),
          const SizedBox(height: 12),

          // کیٹیگری اخراجات
          if (expenses.isNotEmpty) ...[
            _buildExpenseCategorySummary(expenses),
            const SizedBox(height: 12),
          ],

          // آئٹم فروخت خلاصہ
          _buildItemSalesSummary(sales, bp),
        ],
      ),
    );
  }

  Widget _buildExpenseCategorySummary(List<Expense> expenses) {
    final Map<String, double> cats = {};
    for (final e in expenses) {
      cats[e.category] = (cats[e.category] ?? 0) + e.amount;
    }
    final sorted = cats.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return _reportSection(
      '📂 اخراجات بلحاظ کیٹیگری',
      AppTheme.danger,
      sorted.map((e) => _reportRow(e.key, 'Rs. ${e.value.toStringAsFixed(0)}', AppTheme.danger)).toList(),
    );
  }

  Widget _buildItemSalesSummary(List<Sale> sales, BusinessProvider bp) {
    final Map<int, double> itemQty = {};
    final Map<int, double> itemRevenue = {};
    final Map<int, double> itemProfit = {};

    for (final sale in sales) {
      for (final si in sale.items) {
        itemQty[si.itemId] = (itemQty[si.itemId] ?? 0) + si.qty;
        itemRevenue[si.itemId] = (itemRevenue[si.itemId] ?? 0) + si.total;
        final cost = si.costRate > 0 ? si.costRate : bp.getWac(si.itemId);
        itemProfit[si.itemId] = (itemProfit[si.itemId] ?? 0) + (si.total - cost * si.qty);
      }
    }

    if (itemRevenue.isEmpty) return const SizedBox();

    final sorted = itemRevenue.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: AppTheme.info,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
            ),
            child: const Row(
              children: [
                Icon(Icons.bar_chart, color: Colors.white),
                SizedBox(width: 8),
                Text('📦 آئٹم وار فروخت', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
              ],
            ),
          ),
          ...sorted.take(10).map((entry) {
            final item = bp.getStock(entry.key);
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppTheme.cardBorder.withOpacity(0.4)))),
              child: Row(
                children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(item?.name ?? '?', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      Text('${itemQty[entry.key]?.toStringAsFixed(1)} ${item?.unit ?? ''}',
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                    ]),
                  ),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text('Rs. ${entry.value.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.info, fontSize: 13)),
                    Text('منافع: Rs. ${(itemProfit[entry.key] ?? 0).toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 10, color: AppTheme.success)),
                  ]),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ====== فروخت ٹیب ======
  Widget _buildSalesTab(List<Sale> sales, BusinessProvider bp) {
    if (sales.isEmpty) {
      return const EmptyState(message: 'اس مدت میں کوئی فروخت نہیں', icon: Icons.shopping_cart_outlined);
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: sales.length,
      itemBuilder: (ctx, i) {
        final sale = sales[i];
        final customer = bp.getCust(sale.customerId);
        final itemDesc = sale.items.map((si) {
          final item = bp.getStock(si.itemId);
          return '${item?.name ?? '?'} ×${si.qty}${item?.unit ?? ''}@${si.rate.toStringAsFixed(0)}';
        }).join('، ');
        double saleProfit = 0;
        for (final si in sale.items) {
          final cost = si.costRate > 0 ? si.costRate : bp.getWac(si.itemId);
          saleProfit += si.total - (cost * si.qty);
        }
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(customer?.name ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(sale.date, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                  Text(itemDesc, style: const TextStyle(fontSize: 11)),
                ])),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('Rs. ${sale.total.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.success, fontSize: 15)),
                  if (sale.creditAmount > 0)
                    Text('بقایا: ${sale.creditAmount.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 10, color: AppTheme.danger)),
                  Text('منافع: Rs. ${saleProfit.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 10, color: AppTheme.success)),
                ]),
              ]),
            ]),
          ),
        );
      },
    );
  }

  // ====== خریداری ٹیب ======
  Widget _buildPurchasesTab(List<Purchase> purchases, BusinessProvider bp) {
    if (purchases.isEmpty) {
      return const EmptyState(message: 'اس مدت میں کوئی خریداری نہیں', icon: Icons.inventory_2_outlined);
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: purchases.length,
      itemBuilder: (ctx, i) {
        final p = purchases[i];
        final supplier = bp.getSupp(p.supplierId);
        final itemDesc = p.items.map((pi) {
          final item = bp.getStock(pi.itemId);
          return '${item?.name ?? '?'} ×${pi.qty}${item?.unit ?? ''}@${pi.rate.toStringAsFixed(0)}';
        }).join('، ');
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(supplier?.name ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(p.date, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                Text(itemDesc, style: const TextStyle(fontSize: 11)),
              ])),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('Rs. ${p.total.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.warning, fontSize: 15)),
                if (p.creditAmount > 0)
                  Text('بقایا: ${p.creditAmount.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 10, color: AppTheme.danger)),
                Text('ادا: ${p.cashPaid.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 10, color: AppTheme.success)),
              ]),
            ]),
          ),
        );
      },
    );
  }

  // ====== اخراجات ٹیب ======
  Widget _buildExpensesTab(List<Expense> expenses) {
    if (expenses.isEmpty) {
      return const EmptyState(message: 'اس مدت میں کوئی خرچہ نہیں', icon: Icons.money_off_outlined);
    }
    final total = expenses.fold(0.0, (s, e) => s + e.amount);
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.danger.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.danger.withOpacity(0.3)),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('کل اخراجات:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            Text('Rs. ${total.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.danger, fontSize: 18)),
          ]),
        ),
        ...expenses.map((e) => Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.danger.withOpacity(0.1),
              child: const Icon(Icons.receipt_long, color: AppTheme.danger, size: 18),
            ),
            title: Text(e.category, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${e.date}${e.note != null && e.note!.isNotEmpty ? " | ${e.note}" : ""}',
                style: const TextStyle(fontSize: 11)),
            trailing: Text('Rs. ${e.amount.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.danger)),
          ),
        )),
      ],
    );
  }

  // ====== ہیلپرز ======
  Widget _reportSection(String title, Color color, List<Widget> rows) {
    return Card(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
            ),
            child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: rows),
          ),
        ],
      ),
    );
  }

  Widget _reportRow(String label, String value, Color color, {bool bold = false}) {
    if (label == '__divider__') return const Divider();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13)),
          Text(value,
              style: TextStyle(
                  color: color,
                  fontWeight: bold ? FontWeight.w900 : FontWeight.bold,
                  fontSize: bold ? 15 : 13)),
        ],
      ),
    );
  }
}
