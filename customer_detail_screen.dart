import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/business_provider.dart';
import '../../../app/theme.dart';
import '../../../widgets/common_widgets.dart';
import '../../../data/models/models.dart';

// ============================================================
// کسٹمر تفصیل اسکرین — ٹرانزیکشن تاریخچہ
// ============================================================

class CustomerDetailScreen extends StatelessWidget {
  final int customerId;

  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context) {
    return Consumer<BusinessProvider>(
      builder: (context, bp, _) {
        final Customer? c;
        try {
          c = bp.customers.firstWhere((x) => x.id == customerId, orElse: () => Customer(id:0,name:'حذف شدہ',phone:'',address:'',balance:0,transactions:[],createdAt:''));
        } catch (_) {
          return Scaffold(
            appBar: AppBar(title: const Text('کسٹمر نہیں ملا')),
            body: const Center(child: Text('کسٹمر حذف ہو چکا ہے۔')),
          );
        }

        // کسٹمر کی فروخت نکالیں
        final custSales =
            bp.sales.where((s) => s.customerId == customerId).toList();

        // بیلنس رنگ
        final balColor = c.balance > 0
            ? AppTheme.danger
            : c.balance < 0
                ? AppTheme.success
                : Colors.grey;
        final balLabel = c.balance > 0
            ? 'واجب الادا'
            : c.balance < 0
                ? 'اضافی ادائیگی'
                : 'برابر';

        // کل فروخت
        final totalSales =
            custSales.fold(0.0, (s, sale) => s + sale.total);
        final totalPaid =
            custSales.fold(0.0, (s, sale) => s + sale.cashReceived);

        return Scaffold(
          backgroundColor: AppTheme.lightBg,
          appBar: AppBar(
            title: Text(c.name),
            backgroundColor: AppTheme.primary,
            actions: [
              IconButton(
                icon: const Icon(Icons.print),
                tooltip: 'پرنٹ',
                onPressed: () =>
                    _printStatement(context, bp, c!, custSales),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                // پروفائل کارڈ
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 34,
                          backgroundColor: AppTheme.primary.withOpacity(0.1),
                          child: Text(
                            c.name.isNotEmpty ? c.name[0] : '?',
                            style: const TextStyle(
                                fontSize: 28,
                                color: AppTheme.primary,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(c.name,
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                        if (c.phone.isNotEmpty)
                          Text('📞 ${c.phone}',
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 13)),
                        if (c.address.isNotEmpty)
                          Text('📍 ${c.address}',
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 13)),
                        const SizedBox(height: 12),
                        // بیلنس
                        Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 20),
                          decoration: BoxDecoration(
                            color: balColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: balColor.withOpacity(0.3)),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'Rs. ${c.balance.abs().toStringAsFixed(2)}',
                                style: TextStyle(
                                    color: balColor,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900),
                              ),
                              StatusBadge(label: balLabel, color: balColor),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // اسٹیٹس گرڈ
                Row(
                  children: [
                    Expanded(
                      child: _miniStatCard('کل فروخت',
                          'Rs. ${totalSales.toStringAsFixed(0)}',
                          AppTheme.primary, Icons.shopping_cart),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _miniStatCard('کل ادائیگی',
                          'Rs. ${totalPaid.toStringAsFixed(0)}',
                          AppTheme.success, Icons.payments),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _miniStatCard('فروخت تعداد',
                          '${custSales.length}',
                          AppTheme.info, Icons.receipt),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ٹرانزیکشن تاریخچہ
                Card(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(12),
                              topRight: Radius.circular(12)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.history, color: Colors.white),
                            SizedBox(width: 8),
                            Text('📋 لین دین تاریخچہ',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15)),
                          ],
                        ),
                      ),
                      if (c.transactions.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('کوئی ٹرانزیکشن نہیں',
                              style: TextStyle(color: Colors.grey)),
                        )
                      else
                        ...c.transactions.reversed.map((t) {
                          final isPositive = t.amount < 0;
                          return TransactionTile(
                            date: t.date,
                            type: t.type,
                            amount: t.amount.abs(),
                            note: t.note,
                            isPositive: isPositive,
                          );
                        }),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // فروخت تفصیل
                if (custSales.isNotEmpty) ...[
                  Card(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            color: AppTheme.success,
                            borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(12),
                                topRight: Radius.circular(12)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.shopping_cart,
                                  color: Colors.white),
                              SizedBox(width: 8),
                              Text('🛒 فروخت تفصیل',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15)),
                            ],
                          ),
                        ),
                        ...custSales.take(10).map((sale) {
                          final itemDesc = sale.items.map((i) {
                            final item = bp.getStock(i.itemId);
                            return '${item?.name ?? '?'} ×${i.qty}${item?.unit ?? ''}@${i.rate.toStringAsFixed(0)}';
                          }).join(', ');
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              border: Border(
                                  bottom: BorderSide(
                                      color: AppTheme.cardBorder
                                          .withOpacity(0.4))),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(sale.date,
                                          style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey)),
                                      Text(itemDesc,
                                          style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight:
                                                  FontWeight.bold)),
                                      if (sale.note != null &&
                                          sale.note!.isNotEmpty)
                                        Text(sale.note!,
                                            style: const TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey)),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'Rs. ${sale.total.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          color: AppTheme.primary,
                                          fontSize: 14),
                                    ),
                                    if (sale.creditAmount > 0)
                                      Text(
                                        'بقایا: ${sale.creditAmount.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                            fontSize: 10,
                                            color: AppTheme.danger),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 60),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _miniStatCard(
      String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 12)),
          Text(label,
              style:
                  const TextStyle(color: Colors.grey, fontSize: 10)),
        ],
      ),
    );
  }

  void _printStatement(BuildContext context, BusinessProvider bp,
      Customer c, List<Sale> sales) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('🖨️ پرنٹ فیچر جلد آ رہا ہے...'),
      backgroundColor: AppTheme.info,
    ));
  }
}
