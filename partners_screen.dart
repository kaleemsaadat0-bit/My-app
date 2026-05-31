import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/business_provider.dart';
import '../../../app/theme.dart';
import '../../../widgets/common_widgets.dart';
import '../../../data/models/models.dart';

// ============================================================
// پارٹنرز اسکرین
// ============================================================

class PartnersScreen extends StatelessWidget {
  const PartnersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BusinessProvider>(builder: (context, bp, _) {
      final totalShares = bp.partners.fold(0.0, (s, p) => s + p.sharePercent);
      return Scaffold(
        appBar: AppBar(
          title: const Text('🤝 پارٹنرز'),
          backgroundColor: AppTheme.purple,
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _showAddDialog(context, bp),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              // نیٹ منافع سمری
              GradientSummaryBox(
                title: '📈 کل خالص منافع',
                amount: 'Rs. ${bp.netProfit.toStringAsFixed(2)}',
                icon: Icons.trending_up,
                colors: const [AppTheme.purple, Color(0xFF9c27b0)],
                subtitle: 'یہ رقم پارٹنرز میں تقسیم ہو گی',
              ),
              const SizedBox(height: 14),

              // شیئر مجموعہ انتباہ
              if (totalShares != 100 && bp.partners.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.warning.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.warning.withOpacity(0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning, color: AppTheme.warning, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'کل شیئر: $totalShares% (100% ہونا چاہیے)',
                        style: const TextStyle(color: AppTheme.warning, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),

              // پارٹنرز کارڈز
              if (bp.partners.isEmpty)
                EmptyState(
                  message: 'کوئی پارٹنر نہیں',
                  icon: Icons.people_outline,
                  buttonLabel: '➕ پارٹنر شامل کریں',
                  onButtonPress: () => _showAddDialog(context, bp),
                )
              else
                ...bp.partners.map((p) => _partnerCard(context, bp, p)),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showAddDialog(context, bp),
          backgroundColor: AppTheme.purple,
          child: const Icon(Icons.person_add, color: Colors.white),
        ),
      );
    });
  }

  Widget _partnerCard(BuildContext context, BusinessProvider bp, Partner p) {
    final share = bp.getPartnerShare(p.id);
    final balance = share - p.totalWithdrawal;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ہیڈر
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppTheme.purple.withOpacity(0.1),
                  child: Text(p.name.isNotEmpty ? p.name[0] : '?',
                      style: const TextStyle(fontSize: 20, color: AppTheme.purple, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                    Row(children: [
                      const Icon(Icons.pie_chart, size: 14, color: AppTheme.purple),
                      const SizedBox(width: 4),
                      Text('${p.sharePercent}% حصہ',
                          style: const TextStyle(color: AppTheme.purple, fontWeight: FontWeight.bold)),
                    ]),
                  ]),
                ),
                PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'edit') _showEditDialog(context, bp, p);
                    if (v == 'delete') _deletePartner(context, bp, p);
                    if (v == 'withdraw') _showWithdrawDialog(context, bp, p);
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'withdraw', child: Text('💸 نکاسی')),
                    const PopupMenuItem(value: 'edit', child: Text('✏️ ترمیم')),
                    const PopupMenuItem(value: 'delete', child: Text('🗑️ حذف', style: TextStyle(color: AppTheme.danger))),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // شیئر تفصیل
            _infoGrid([
              ('منافع میں حصہ', 'Rs. ${share.toStringAsFixed(2)}', AppTheme.success),
              ('کل نکاسی', 'Rs. ${p.totalWithdrawal.toStringAsFixed(2)}', AppTheme.danger),
              ('باقی بیلنس', 'Rs. ${balance.toStringAsFixed(2)}',
                  balance >= 0 ? AppTheme.primary : AppTheme.danger),
            ]),
            const SizedBox(height: 10),

            // نکاسی بٹن
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showWithdrawDialog(context, bp, p),
                icon: const Icon(Icons.money, size: 16),
                label: const Text('💸 نکاسی کریں'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.danger, foregroundColor: Colors.white),
              ),
            ),

            // نکاسی تاریخچہ
            if (p.withdrawals.isNotEmpty) ...[
              const SizedBox(height: 8),
              ExpansionTile(
                title: Text('📋 نکاسی تاریخچہ (${p.withdrawals.length})',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                tilePadding: EdgeInsets.zero,
                children: p.withdrawals.take(5).map((w) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: AppTheme.cardBorder.withOpacity(0.4)))),
                  child: Row(children: [
                    Expanded(child: Text('${w['date']} — ${w['note'] ?? ''}',
                        style: const TextStyle(fontSize: 11))),
                    Text('Rs. ${(w['amount'] as num).toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.danger)),
                  ]),
                )).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoGrid(List<(String, String, Color)> items) {
    return Row(
      children: items.map((item) => Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: item.$3.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: item.$3.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Text(item.$1, style: TextStyle(fontSize: 9, color: item.$3, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
              const SizedBox(height: 3),
              Text(item.$2, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: item.$3), textAlign: TextAlign.center),
            ],
          ),
        ),
      )).toList(),
    );
  }

  void _showAddDialog(BuildContext context, BusinessProvider bp) {
    final nameCtrl = TextEditingController();
    final shareCtrl = TextEditingController();
    final key = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Form(key: key, child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('🤝 نیا پارٹنر', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          AppFormField(label: '📛 نام', controller: nameCtrl, required: true),
          const SizedBox(height: 12),
          AppFormField(
            label: '📊 شیئر فیصد (%)',
            controller: shareCtrl, required: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) {
              if (v == null || v.isEmpty) return 'شیئر فیصد ضروری ہے';
              final n = double.tryParse(v) ?? 0;
              if (n <= 0 || n > 100) return '1 سے 100 کے درمیان درج کریں';
              return null;
            },
          ),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () async {
              if (!key.currentState!.validate()) return;
              await bp.addPartner(Partner(
                id: 0, name: nameCtrl.text.trim(),
                sharePercent: double.parse(shareCtrl.text),
                totalWithdrawal: 0, withdrawals: [],
              ));
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) showSnackBar(context, '✅ پارٹنر شامل!');
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.purple, foregroundColor: Colors.white),
            child: const Text('💾 محفوظ'),
          )),
          const SizedBox(height: 16),
        ])),
      ),
    );
  }

  void _showEditDialog(BuildContext context, BusinessProvider bp, Partner p) {
    final nameCtrl = TextEditingController(text: p.name);
    final shareCtrl = TextEditingController(text: p.sharePercent.toString());
    final key = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Form(key: key, child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('✏️ ${p.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          AppFormField(label: '📛 نام', controller: nameCtrl, required: true),
          const SizedBox(height: 12),
          AppFormField(label: '📊 شیئر (%)', controller: shareCtrl, required: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true)),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () async {
              if (!key.currentState!.validate()) return;
              await bp.updatePartner(p.copyWith(
                name: nameCtrl.text.trim(),
                sharePercent: double.parse(shareCtrl.text),
              ));
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) showSnackBar(context, '✅ محفوظ!');
            },
            child: const Text('💾 محفوظ'),
          )),
          const SizedBox(height: 16),
        ])),
      ),
    );
  }

  void _showWithdrawDialog(BuildContext context, BusinessProvider bp, Partner p) {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: DateTime.now().toIso8601String().split('T')[0]);
    final key = GlobalKey<FormState>();
    final share = bp.getPartnerShare(p.id);
    final remaining = share - p.totalWithdrawal;

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Form(key: key, child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('💸 ${p.name} — نکاسی', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppTheme.info.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Column(children: [
              _infoRow('کل حصہ', 'Rs. ${share.toStringAsFixed(2)}'),
              _infoRow('کل نکاسی', 'Rs. ${p.totalWithdrawal.toStringAsFixed(2)}'),
              _infoRow('دستیاب', 'Rs. ${remaining.toStringAsFixed(2)}'),
            ]),
          ),
          const SizedBox(height: 12),
          AppFormField(
            label: '💰 نکاسی رقم',
            controller: amountCtrl, required: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) {
              if (v == null || v.isEmpty || (double.tryParse(v) ?? 0) <= 0) return 'درست رقم درج کریں';
              return null;
            },
          ),
          const SizedBox(height: 12),
          DatePickerField(label: '📅 تاریخ', controller: dateCtrl),
          const SizedBox(height: 12),
          AppFormField(label: '📝 نوٹ', controller: noteCtrl),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () async {
              if (!key.currentState!.validate()) return;
              await bp.partnerWithdrawal(p.id, double.parse(amountCtrl.text), noteCtrl.text, dateCtrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) showSnackBar(context, '✅ نکاسی محفوظ!');
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger, foregroundColor: Colors.white),
            child: const Text('💾 محفوظ'),
          )),
          const SizedBox(height: 16),
        ])),
      ),
    );
  }

  Widget _infoRow(String l, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(l, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      Text(v, style: const TextStyle(fontSize: 12)),
    ]),
  );

  Future<void> _deletePartner(BuildContext context, BusinessProvider bp, Partner p) async {
    final ok = await showConfirmDialog(context, '🗑️ ${p.name} حذف کریں؟', 'پارٹنر اور تمام نکاسی تاریخچہ حذف ہو جائے گا!');
    if (ok) {
      await bp.deletePartner(p.id);
      if (context.mounted) showSnackBar(context, '✅ حذف!');
    }
  }
}
