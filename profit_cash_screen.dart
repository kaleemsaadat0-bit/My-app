import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/business_provider.dart';
import '../../../app/theme.dart';
import '../../../widgets/common_widgets.dart';
import '../../../data/models/models.dart';

// ============================================================
// منافع تجزیہ اسکرین
// ============================================================

class ProfitScreen extends StatefulWidget {
  const ProfitScreen({super.key});
  @override
  State<ProfitScreen> createState() => _ProfitScreenState();
}

class _ProfitScreenState extends State<ProfitScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BusinessProvider>(builder: (context, bp, _) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('📈 منافع تجزیہ'),
          backgroundColor: AppTheme.success,
          bottom: TabBar(
            controller: _tabs,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            tabs: const [
              Tab(text: 'مجموعی'),
              Tab(text: 'ماہانہ'),
              Tab(text: 'آئٹم وار'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabs,
          children: [
            _buildOverallTab(bp),
            _buildMonthlyTab(bp),
            _buildItemWiseTab(bp),
          ],
        ),
      );
    });
  }

  // ====== مجموعی ٹیب ======
  Widget _buildOverallTab(BusinessProvider bp) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          // خالص منافع بڑا باکس
          GradientSummaryBox(
            title: '📈 کل خالص منافع',
            amount: 'Rs. ${bp.netProfit.toStringAsFixed(2)}',
            icon: Icons.trending_up,
            colors: bp.netProfit >= 0
                ? [AppTheme.success, const Color(0xFF20c997)]
                : [AppTheme.danger, const Color(0xFFe74c3c)],
            subtitle: bp.netProfit >= 0 ? 'فائدے میں ہیں ✅' : 'نقصان میں ہیں ❌',
          ),
          const SizedBox(height: 14),

          // منافع تجزیہ بریک ڈاؤن
          _profitCard(
            '📊 منافع حساب',
            [
              _row('مجموعی منافع (فروخت)', bp.totalGrossProfit, AppTheme.success),
              _divider(),
              _row('اخراجات', -bp.totalExpenses, AppTheme.danger),
              _row('وزن نقصان', -bp.totalAdjustmentLoss, AppTheme.danger),
              _row('وزن فائدہ', bp.totalAdjustmentGain, AppTheme.success),
              _row('کسٹمر ڈسکاؤنٹ', -bp.totalCustomerDiscount, AppTheme.warning),
              _row('سپلائر ڈسکاؤنٹ', bp.totalSupplierDiscount, AppTheme.success),
              _row('کسٹمر ٹیکس', bp.totalCustomerTax, AppTheme.info),
              _divider(),
              _row('خالص منافع', bp.netProfit, bp.netProfit >= 0 ? AppTheme.success : AppTheme.danger, bold: true, large: true),
            ],
          ),
          const SizedBox(height: 14),

          // آج کا منافع
          _profitCard(
            '📅 آج کا تجزیہ',
            [
              _row('آج فروخت', bp.todaySalesTotal, AppTheme.primary),
              _row('آج منافع (مجموعی)', bp.todayGrossProfit, AppTheme.success),
              _row('آج اخراجات', -bp.todayExpTotal, AppTheme.danger),
              _row('آج کسٹمر ڈسکاؤنٹ', -0.0, AppTheme.warning),
              _row('آج سپلائر ڈسکاؤنٹ', 0.0, AppTheme.success),
              _row('آج کسٹمر ٹیکس', 0.0, AppTheme.info),
              _divider(),
              _row('آج خالص منافع',
                bp.todayGrossProfit - bp.todayExpTotal - 0.0 + 0.0 + 0.0,
                AppTheme.success, bold: true),
            ],
          ),
          const SizedBox(height: 14),

          // مجموعی اعداد
          _profitCard(
            '📦 کاروباری خلاصہ',
            [
              _row('کل فروخت (مالیت)', bp.sales.fold(0.0, (s, x) => s + x.total), AppTheme.success),
              _row('کل خریداری (مالیت)', bp.purchases.fold(0.0, (s, x) => s + x.total), AppTheme.warning),
              _row('کسٹمر واجبات', bp.totalReceivables, AppTheme.danger),
              _row('سپلائر واجبات', bp.totalPayables, AppTheme.danger),
              _row('اسٹاک مالیت', bp.totalStockValue, AppTheme.info),
              _row('کیش ان ہینڈ', bp.cashInHand, AppTheme.primary),
            ],
          ),
        ],
      ),
    );
  }

  // ====== ماہانہ ٹیب ======
  Widget _buildMonthlyTab(BusinessProvider bp) {
    final months = [
      'جنوری', 'فروری', 'مارچ', 'اپریل', 'مئی', 'جون',
      'جولائی', 'اگست', 'ستمبر', 'اکتوبر', 'نومبر', 'دسمبر'
    ];

    return Column(
      children: [
        // سال انتخاب
        Container(
          padding: const EdgeInsets.all(10),
          color: AppTheme.success,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => setState(() => _selectedYear--),
              ),
              Text('$_selectedYear',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              IconButton(
                icon: const Icon(Icons.arrow_forward, color: Colors.white),
                onPressed: () => setState(() => _selectedYear++),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: 12,
            itemBuilder: (ctx, i) {
              final month = i + 1;
              final profit = bp.getMonthlyProfit(month, _selectedYear);

              // اس ماہ کی فروخت اور اخراجات
              double sales = 0, expenses = 0;
              for (final s in bp.sales) {
                final d = DateTime.tryParse(s.date);
                if (d != null && d.month == month && d.year == _selectedYear) sales += s.total;
              }
              for (final e in bp.expenses) {
                final d = DateTime.tryParse(e.date);
                if (d != null && d.month == month && d.year == _selectedYear) expenses += e.amount;
              }

              final isCurrentMonth = month == DateTime.now().month && _selectedYear == DateTime.now().year;

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                color: isCurrentMonth ? AppTheme.primary.withOpacity(0.05) : null,
                child: Container(
                  decoration: isCurrentMonth
                      ? BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.primary.withOpacity(0.4), width: 2),
                        )
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 70,
                          child: Text(months[i],
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isCurrentMonth ? AppTheme.primary : null)),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              // بار گراف
                              if (sales > 0 || expenses > 0) ...[
                                _miniBar('فروخت', sales,
                                    bp.sales.fold(0.0, (s, x) => s + x.total),
                                    AppTheme.success),
                                const SizedBox(height: 3),
                                _miniBar('اخراجات', expenses,
                                    bp.totalExpenses.clamp(1, double.infinity),
                                    AppTheme.danger),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('Rs. ${sales.toStringAsFixed(0)}',
                                style: const TextStyle(fontSize: 11, color: AppTheme.success)),
                            Text(
                              profit >= 0
                                  ? '+Rs. ${profit.toStringAsFixed(0)}'
                                  : '-Rs. ${profit.abs().toStringAsFixed(0)}',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: profit >= 0 ? AppTheme.success : AppTheme.danger,
                                  fontSize: 13),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _miniBar(String label, double value, double max, Color color) {
    final pct = max > 0 ? (value / max).clamp(0.0, 1.0) : 0.0;
    return Row(
      children: [
        SizedBox(width: 40, child: Text(label, style: const TextStyle(fontSize: 9))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: color.withOpacity(0.15),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
        ),
      ],
    );
  }

  // ====== آئٹم وار ٹیب ======
  Widget _buildItemWiseTab(BusinessProvider bp) {
    final items = bp.stockItems.map((item) {
      final profit = bp.calcItemProfit(item.id);
      double totalQtySold = 0;
      double totalRevenue = 0;
      for (final sale in bp.sales) {
        for (final si in sale.items.where((i) => i.itemId == item.id)) {
          totalQtySold += si.qty;
          totalRevenue += si.total;
        }
      }
      return _ItemProfitData(
        item: item,
        profit: profit,
        qtySold: totalQtySold,
        revenue: totalRevenue,
      );
    }).toList()
      ..sort((a, b) => b.profit.compareTo(a.profit));

    if (items.isEmpty) {
      return const EmptyState(message: 'کوئی آئٹم نہیں', icon: Icons.inventory_2_outlined);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      itemBuilder: (ctx, i) {
        final d = items[i];
        final maxProfit = items.first.profit.abs().clamp(1.0, double.infinity);

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(d.item.name,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text(
                          'فروخت: ${d.qtySold.toStringAsFixed(1)} ${d.item.unit} | آمدنی: Rs. ${d.revenue.toStringAsFixed(0)}',
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                        ),
                        Text(
                          'اسٹاک: ${d.item.quantity} ${d.item.unit} | WAC: Rs. ${d.item.purchaseRate.toStringAsFixed(2)}',
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                        ),
                      ]),
                    ),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text(
                        '${d.profit >= 0 ? '+' : ''}Rs. ${d.profit.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: d.profit >= 0 ? AppTheme.success : AppTheme.danger,
                          fontSize: 16,
                        ),
                      ),
                      StatusBadge(
                        label: d.profit >= 0 ? '✅ فائدہ' : '❌ نقصان',
                        color: d.profit >= 0 ? AppTheme.success : AppTheme.danger,
                      ),
                    ]),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (d.profit.abs() / maxProfit).clamp(0.0, 1.0),
                    backgroundColor: (d.profit >= 0 ? AppTheme.success : AppTheme.danger).withOpacity(0.15),
                    valueColor: AlwaysStoppedAnimation<Color>(
                        d.profit >= 0 ? AppTheme.success : AppTheme.danger),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _profitCard(String title, List<Widget> rows) {
    return Card(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: AppTheme.success,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
            ),
            child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          ),
          Padding(padding: const EdgeInsets.all(12), child: Column(children: rows)),
        ],
      ),
    );
  }

  Widget _row(String label, double value, Color color, {bool bold = false, bool large = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13)),
          Text(
            'Rs. ${value.toStringAsFixed(2)}',
            style: TextStyle(
              color: color,
              fontWeight: bold ? FontWeight.w900 : FontWeight.bold,
              fontSize: large ? 16 : 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => const Divider(height: 12);
}

class _ItemProfitData {
  final StockItem item;
  final double profit;
  final double qtySold;
  final double revenue;
  _ItemProfitData({required this.item, required this.profit, required this.qtySold, required this.revenue});
}

// ============================================================
// کیش ان/آؤٹ اسکرین
// ============================================================

class CashInOutScreen extends StatefulWidget {
  const CashInOutScreen({super.key});
  @override
  State<CashInOutScreen> createState() => _CashInOutScreenState();
}

class _CashInOutScreenState extends State<CashInOutScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BusinessProvider>(builder: (context, bp, _) {
      final entries = bp.cashInOutList;
      final history = bp.cashLedger;

      final totalIn = entries.where((e) => e.amount > 0).fold(0.0, (s, e) => s + e.amount);
      final totalOut = entries.where((e) => e.amount < 0).fold(0.0, (s, e) => s + e.amount.abs());

      return Scaffold(
        appBar: AppBar(
          title: const Text('💰 کیش ان/آؤٹ'),
          backgroundColor: AppTheme.primary,
          bottom: TabBar(
            controller: _tabs,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            tabs: const [
              Tab(text: '💵 انٹریاں'),
              Tab(text: '📜 کیش تاریخچہ'),
            ],
          ),
        ),
        body: Column(
          children: [
            // سمری
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              color: AppTheme.primary,
              child: Row(
                children: [
                  Expanded(child: _chip('کیش ان ہینڈ', 'Rs. ${bp.cashInHand.toStringAsFixed(0)}',
                      Colors.white, large: true)),
                  Expanded(child: _chip('کل ان', 'Rs. ${totalIn.toStringAsFixed(0)}', Colors.green.shade200)),
                  Expanded(child: _chip('کل آؤٹ', 'Rs. ${totalOut.toStringAsFixed(0)}', Colors.red.shade200)),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  // ====== انٹریاں ======
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _showDialog(context, bp, true),
                                icon: const Icon(Icons.add),
                                label: const Text('💵 کیش ان'),
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.success, foregroundColor: Colors.white),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _showDialog(context, bp, false),
                                icon: const Icon(Icons.remove),
                                label: const Text('💸 کیش آؤٹ'),
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.danger, foregroundColor: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: entries.isEmpty
                            ? const EmptyState(message: 'کوئی انٹری نہیں', icon: Icons.account_balance_wallet_outlined)
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                itemCount: entries.length,
                                itemBuilder: (ctx, i) {
                                  final e = entries[i];
                                  final isIn = e.amount > 0;
                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor: (isIn ? AppTheme.success : AppTheme.danger).withOpacity(0.1),
                                        child: Icon(isIn ? Icons.arrow_downward : Icons.arrow_upward,
                                            color: isIn ? AppTheme.success : AppTheme.danger),
                                      ),
                                      title: Text(e.type, style: const TextStyle(fontWeight: FontWeight.bold)),
                                      subtitle: Text('${e.date}${e.note != null && e.note!.isNotEmpty ? " | ${e.note}" : ""}',
                                          style: const TextStyle(fontSize: 11)),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            '${isIn ? '+' : '-'}Rs. ${e.amount.abs().toStringAsFixed(2)}',
                                            style: TextStyle(
                                                color: isIn ? AppTheme.success : AppTheme.danger,
                                                fontWeight: FontWeight.bold),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete, size: 16, color: AppTheme.danger),
                                            onPressed: () => _deleteEntry(context, bp, e),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),

                  // ====== کیش تاریخچہ ======
                  history.isEmpty
                      ? const EmptyState(message: 'کوئی تاریخچہ نہیں', icon: Icons.history)
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: history.length,
                          itemBuilder: (ctx, i) {
                            final h = history[i];
                            final isPositive = h.amount >= 0;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 4),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: isPositive
                                    ? AppTheme.success.withOpacity(0.04)
                                    : AppTheme.danger.withOpacity(0.04),
                                borderRadius: BorderRadius.circular(8),
                                border: Border(
                                  right: BorderSide(
                                      color: isPositive ? AppTheme.success : AppTheme.danger, width: 3),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      Text(h.type, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                      Text('${h.date}${h.note != null && h.note!.isNotEmpty ? " | ${h.note}" : ""}',
                                          style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
                                    ]),
                                  ),
                                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                    Text(
                                      '${isPositive ? '+' : ''}Rs. ${h.amount.toStringAsFixed(2)}',
                                      style: TextStyle(
                                          color: isPositive ? AppTheme.success : AppTheme.danger,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12),
                                    ),
                                    Text('بیلنس: Rs. ${h.balance.toStringAsFixed(2)}',
                                        style: const TextStyle(fontSize: 10, color: Colors.grey)),
                                  ]),
                                ],
                              ),
            );
                          },
                        ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _chip(String label, String value, Color color, {bool large = false}) => Column(
    children: [
      Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: large ? 16 : 13)),
      Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10)),
    ],
  );

  void _showDialog(BuildContext context, BusinessProvider bp, bool isCashIn) {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: DateTime.now().toIso8601String().split('T')[0]);
    final key = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(isCashIn ? '💵 کیش ان' : '💸 کیش آؤٹ',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold,
                      color: isCashIn ? AppTheme.success : AppTheme.danger)),
              const SizedBox(height: 16),
              AppFormField(
                label: '💰 رقم',
                controller: amountCtrl,
                required: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) => (v == null || v.isEmpty || (double.tryParse(v) ?? 0) <= 0) ? 'درست رقم درج کریں' : null,
              ),
              const SizedBox(height: 12),
              DatePickerField(label: '📅 تاریخ', controller: dateCtrl),
              const SizedBox(height: 12),
              AppFormField(label: '📝 نوٹ', controller: noteCtrl, hint: 'وجہ یا تفصیل'),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!key.currentState!.validate()) return;
                    final amount = double.parse(amountCtrl.text);
                    if (isCashIn) {
                      await bp.addCashIn(amount, dateCtrl.text, noteCtrl.text);
                    } else {
                      await bp.addCashOut(amount, dateCtrl.text, noteCtrl.text);
                    }
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) showSnackBar(context,
                        '✅ Rs. ${amount.toStringAsFixed(2)} ${isCashIn ? 'ان' : 'آؤٹ'} محفوظ!');
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: isCashIn ? AppTheme.success : AppTheme.danger,
                      foregroundColor: Colors.white),
                  child: const Text('💾 محفوظ'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteEntry(BuildContext context, BusinessProvider bp, CashInOutEntry e) async {
    final ok = await showConfirmDialog(context, '🗑️ انٹری حذف کریں؟',
        '${e.type} — Rs. ${e.amount.abs().toStringAsFixed(2)}');
    if (ok) {
      await bp.deleteCashEntry(e.id);
      if (mounted) showSnackBar(context, '✅ حذف!');
    }
  }
}
