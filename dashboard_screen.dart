import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/business_provider.dart';
import '../../../app/theme.dart';
import '../../../widgets/common_widgets.dart';
import '../../../data/models/models.dart';

// ============================================================
// ڈیش بورڈ اسکرین — مکمل سمری اور آج کی ٹرانزیکشنز
// ============================================================

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _today() => DateTime.now().toIso8601String().split('T')[0];
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Consumer<BusinessProvider>(
      builder: (context, bp, _) {
        return Scaffold(
          backgroundColor: AppTheme.lightBg,
          body: bp.isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppTheme.primary))
              : RefreshIndicator(
                  onRefresh: () => bp.reload(),
                  child: CustomScrollView(
                    slivers: [
                      // AppBar
                      SliverAppBar(
                        expandedHeight: 160,
                        floating: false,
                        pinned: true,
                        flexibleSpace: FlexibleSpaceBar(
                          background: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.primary,
                                  AppTheme.primaryDark
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: SafeArea(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      bp.shopName,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '📅 ${DateTime.now().toString().split(' ')[0]}',
                                      style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        actions: [
                          IconButton(
                            icon: const Icon(Icons.undo, color: Colors.white),
                            tooltip: 'Undo',
                            onPressed: () async {
                              final ok = await bp.undo();
                              if (mounted) {
                                showSnackBar(context,
                                    ok ? '✅ Undo کامیاب!' : '❌ Undo نہیں ہو سکا',
                                    isError: !ok);
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.settings,
                                color: Colors.white),
                            onPressed: () =>
                                Navigator.pushNamed(context, '/settings'),
                          ),
                        ],
                      ),

                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              // کیش ان ہینڈ بڑا باکس
                              GradientSummaryBox(
                                title: '💰 کیش ان ہینڈ',
                                amount:
                                    'Rs. ${bp.cashInHand.toStringAsFixed(2)}',
                                icon: Icons.account_balance_wallet,
                                colors: const [
                                  AppTheme.primary,
                                  AppTheme.primaryDark
                                ],
                                subtitle:
                                    'آج وصولی: Rs. ${bp.todayCashReceived.toStringAsFixed(2)} | آج ادائیگی: Rs. ${bp.todayCashPaid.toStringAsFixed(2)}',
                              ),
                              const SizedBox(height: 12),

                              // سمری گرڈ — 2 کالم
                              GridView.count(
                                shrinkWrap: true,
                                physics:
                                    const NeverScrollableScrollPhysics(),
                                crossAxisCount: 2,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                                childAspectRatio: 1.3,
                                children: [
                                  SummaryCard(
                                    title: '📈 کل خالص منافع',
                                    amount:
                                        'Rs. ${bp.netProfit.toStringAsFixed(2)}',
                                    icon: Icons.trending_up,
                                    color: bp.netProfit >= 0
                                        ? AppTheme.success
                                        : AppTheme.danger,
                                    bgColor: bp.netProfit >= 0
                                        ? AppTheme.success.withOpacity(0.08)
                                        : AppTheme.danger.withOpacity(0.08),
                                    onTap: () => Navigator.pushNamed(
                                        context, '/profit'),
                                  ),
                                  SummaryCard(
                                    title: '📦 اسٹاک مالیت',
                                    amount:
                                        'Rs. ${bp.totalStockValue.toStringAsFixed(2)}',
                                    icon: Icons.inventory_2,
                                    color: AppTheme.info,
                                    bgColor:
                                        AppTheme.info.withOpacity(0.08),
                                    subtitle:
                                        '⚠️ کم اسٹاک: ${bp.lowStockCount}',
                                    onTap: () => Navigator.pushNamed(
                                        context, '/stock'),
                                  ),
                                  SummaryCard(
                                    title: '👥 کسٹمر واجبات',
                                    amount:
                                        'Rs. ${bp.totalReceivables.toStringAsFixed(2)}',
                                    icon: Icons.people,
                                    color: AppTheme.danger,
                                    bgColor:
                                        AppTheme.danger.withOpacity(0.08),
                                    onTap: () => Navigator.pushNamed(
                                        context, '/customers'),
                                  ),
                                  SummaryCard(
                                    title: '🚚 سپلائر واجبات',
                                    amount:
                                        'Rs. ${bp.totalPayables.toStringAsFixed(2)}',
                                    icon: Icons.local_shipping,
                                    color: AppTheme.warning,
                                    bgColor:
                                        AppTheme.warning.withOpacity(0.08),
                                    onTap: () => Navigator.pushNamed(
                                        context, '/suppliers'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              // آج کی سمری
                              _buildTodaySummary(bp),
                              const SizedBox(height: 12),

                              // آج کی ٹرانزیکشنز
                              _buildTodayTransactions(bp),
                              const SizedBox(height: 12),

                              // اسٹاک لسٹ
                              _buildStockSummary(bp),
                              const SizedBox(height: 80),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

          // فلوٹنگ ایکشن بٹن — فوری فروخت
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.pushNamed(context, '/transactions'),
            backgroundColor: AppTheme.success,
            icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
            label: const Text(
              'نئی فروخت',
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }

  // آج کی سمری بار
  Widget _buildTodaySummary(BusinessProvider bp) {
    final adj = ({'loss':0.0,'gain':0.0});
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.success, Color(0xFF20c997)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📅 آج کی سمری',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16),
          ),
          const SizedBox(height: 10),
          _todayRow('🛒 فروخت', bp.todaySalesTotal),
          _todayRow('📦 خریداری', bp.todayPurchTotal, negative: true),
          _todayRow('📈 آج منافع', bp.todayGrossProfit),
          _todayRow('💸 اخراجات', bp.todayExpTotal, negative: true),
          _todayRow('🏷️ کسٹمر ڈسکاؤنٹ', 0.0,
              negative: true),
          _todayRow('🏷️ سپلائر ڈسکاؤنٹ', 0.0),
          _todayRow('🧾 کسٹمر ٹیکس', 0.0),
          if (adj['loss']! > 0)
            _todayRow('⚖️ وزن نقصان', adj['loss']!, negative: true),
          if (adj['gain']! > 0) _todayRow('⚖️ وزن فائدہ', adj['gain']!),
        ],
      ),
    );
  }

  Widget _todayRow(String label, double amount, {bool negative = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style:
                  const TextStyle(color: Colors.white70, fontSize: 13)),
          Text(
            '${negative ? '-' : '+'}Rs. ${amount.toStringAsFixed(2)}',
            style: TextStyle(
              color: negative
                  ? Colors.red.shade200
                  : Colors.greenAccent.shade100,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // آج کی ٹرانزیکشنز
  Widget _buildTodayTransactions(BusinessProvider bp) {
    final todaySales = bp.todaySales;
    final todayPurchases = bp.todayPurchases;
    final todayExpenses = bp.todayExpTotalList;
    final todayCash = bp.todayCashList;

    if (todaySales.isEmpty &&
        todayPurchases.isEmpty &&
        todayExpenses.isEmpty &&
        todayCash.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: const Center(
          child: Text(
            '📭 آج کوئی ٹرانزیکشن نہیں',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFF17a2b8),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.receipt_long, color: Colors.white),
                SizedBox(width: 8),
                Text(
                  '🕐 آج کی ٹرانزیکشنز',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15),
                ),
              ],
            ),
          ),

          // فروخت
          if (todaySales.isNotEmpty)
            _transactionSection(
              '🛒 فروخت (${todaySales.length})',
              todaySales.map((s) {
                final c = bp.getCust(s.customerId);
                final itemNames = s.items.map((i) {
                  final item = bp.getStock(i.itemId);
                  return '${item?.name ?? '?'} ${i.qty}${item?.unit ?? ''}';
                }).join(', ');
                return _txRow(
                  '${c?.name ?? '-'} | $itemNames',
                  'Rs. ${s.total.toStringAsFixed(2)}',
                  'نقد: ${s.cashReceived.toStringAsFixed(2)} | بقایا: ${s.creditAmount.toStringAsFixed(2)}',
                  AppTheme.success,
                );
              }).toList(),
            ),

          // خریداری
          if (todayPurchases.isNotEmpty)
            _transactionSection(
              '📦 خریداری (${todayPurchases.length})',
              todayPurchases.map((p) {
                final s = bp.getSupp(p.supplierId);
                final itemNames = p.items.map((i) {
                  final item = bp.getStock(i.itemId);
                  return '${item?.name ?? '?'} ${i.qty}${item?.unit ?? ''}';
                }).join(', ');
                return _txRow(
                  '${s?.name ?? '-'} | $itemNames',
                  'Rs. ${p.total.toStringAsFixed(2)}',
                  'نقد: ${p.cashPaid.toStringAsFixed(2)} | بقایا: ${p.creditAmount.toStringAsFixed(2)}',
                  AppTheme.warning,
                );
              }).toList(),
            ),

          // اخراجات
          if (todayExpenses.isNotEmpty)
            _transactionSection(
              '💸 اخراجات (${todayExpenses.length})',
              todayExpenses.map((e) => _txRow(
                    e.category,
                    'Rs. ${e.amount.toStringAsFixed(2)}',
                    e.note ?? '',
                    AppTheme.danger,
                  )).toList(),
            ),

          // کیش ان/آؤٹ
          if (todayCash.isNotEmpty)
            _transactionSection(
              '💰 کیش ان/آؤٹ (${todayCash.length})',
              todayCash.map((c) => _txRow(
                    c.type,
                    '${c.amount >= 0 ? '+' : ''}Rs. ${c.amount.toStringAsFixed(2)}',
                    c.note ?? '',
                    c.amount >= 0 ? AppTheme.success : AppTheme.danger,
                  )).toList(),
            ),
        ],
      ),
    );
  }

  Widget _transactionSection(String title, List<Widget> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          color: AppTheme.lightBg,
          child: Text(
            title,
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ),
        ...rows,
      ],
    );
  }

  Widget _txRow(
      String title, String amount, String subtitle, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppTheme.cardBorder.withOpacity(0.4)),
          right: BorderSide(color: color, width: 3),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13)),
                if (subtitle.isNotEmpty)
                  Text(subtitle,
                      style: TextStyle(
                          fontSize: 11, color: Colors.grey.shade500)),
              ],
            ),
          ),
          Text(
            amount,
            style: TextStyle(
                color: color,
                fontWeight: FontWeight.w900,
                fontSize: 13),
          ),
        ],
      ),
    );
  }

  // اسٹاک سمری
  Widget _buildStockSummary(BusinessProvider bp) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => Navigator.pushNamed(context, '/stock'),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: AppTheme.info,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.inventory_2, color: Colors.white),
                  const SizedBox(width: 8),
                  const Text(
                    '📦 اسٹاک حالت',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15),
                  ),
                  const Spacer(),
                  Text(
                    '${bp.stockItems.length} آئٹمز',
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          ...bp.stockItems.take(5).map((item) {
            final profit = bp.calcItemProfit(item.id);
            return Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: item.isLowStock
                    ? AppTheme.danger.withOpacity(0.04)
                    : null,
                border: Border(
                  bottom: BorderSide(
                      color: AppTheme.cardBorder.withOpacity(0.4)),
                  right: BorderSide(
                      color: item.isLowStock
                          ? AppTheme.danger
                          : AppTheme.info,
                      width: 3),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14),
                            ),
                            if (item.isLowStock) ...[
                              const SizedBox(width: 6),
                              const StatusBadge(
                                  label: '⚠️ کم اسٹاک',
                                  color: AppTheme.danger),
                            ],
                          ],
                        ),
                        Text(
                          '${item.quantity} ${item.unit} | ریٹ: Rs. ${item.purchaseRate.toStringAsFixed(2)}',
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Rs. ${(item.quantity * item.purchaseRate).toStringAsFixed(0)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: AppTheme.info,
                            fontSize: 13),
                      ),
                      Text(
                        'منافع: Rs. ${profit.toStringAsFixed(0)}',
                        style: const TextStyle(
                            fontSize: 10, color: AppTheme.success),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          if (bp.stockItems.length > 5)
            TextButton(
              onPressed: () =>
                  Navigator.pushNamed(context, '/stock'),
              child: Text(
                'مزید ${bp.stockItems.length - 5} آئٹمز دیکھیں →',
                style: const TextStyle(color: AppTheme.primary),
              ),
            ),
        ],
      ),
    );
  }
}
