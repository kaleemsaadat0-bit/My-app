import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/business_provider.dart';
import '../../../app/theme.dart';
import '../../../widgets/common_widgets.dart';
import '../../../data/models/models.dart';

// ============================================================
// سپلائرز اسکرین
// ============================================================

class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({super.key});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  List<Supplier> _filtered(List<Supplier> all) {
    if (_searchQuery.isEmpty) return all;
    final q = _searchQuery.toLowerCase();
    return all.where((s) =>
        s.name.toLowerCase().contains(q) ||
        s.phone.contains(q) ||
        s.address.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BusinessProvider>(builder: (context, bp, _) {
      final suppliers = _filtered(bp.suppliers);
      final totalPayable = bp.suppliers
          .fold(0.0, (s, x) => s + (x.balance > 0 ? x.balance : 0));
      final totalOverpaid = bp.suppliers
          .fold(0.0, (s, x) => s + (x.balance < 0 ? x.balance.abs() : 0));

      return Scaffold(
        appBar: AppBar(
          title: const Text('🚚 سپلائرز'),
          backgroundColor: AppTheme.warning,
          foregroundColor: Colors.black,
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _showAddDialog(context, bp),
            ),
          ],
        ),
        body: Column(
          children: [
            // سمری
            Container(
              padding: const EdgeInsets.all(12),
              color: AppTheme.warning,
              child: Row(
                children: [
                  Expanded(child: _chip('سپلائرز', '${bp.suppliers.length}', Colors.black87)),
                  Expanded(child: _chip('واجبات', 'Rs. ${totalPayable.toStringAsFixed(0)}', AppTheme.danger)),
                  Expanded(child: _chip('اضافی', 'Rs. ${totalOverpaid.toStringAsFixed(0)}', AppTheme.success)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: AppSearchBox(
                controller: _searchCtrl,
                hint: '🔍 سپلائر تلاش کریں',
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
            ),
            Expanded(
              child: suppliers.isEmpty
                  ? EmptyState(
                      message: 'کوئی سپلائر نہیں ملا',
                      icon: Icons.local_shipping_outlined,
                      buttonLabel: '➕ سپلائر شامل کریں',
                      onButtonPress: () => _showAddDialog(context, bp),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: suppliers.length,
                      itemBuilder: (ctx, i) => _card(ctx, suppliers[i], bp),
                    ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showAddDialog(context, bp),
          backgroundColor: AppTheme.warning,
          foregroundColor: Colors.black,
          child: const Icon(Icons.add),
        ),
      );
    });
  }

  Widget _chip(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
        Text(label, style: const TextStyle(color: Colors.black54, fontSize: 10)),
      ],
    );
  }

  Widget _card(BuildContext context, Supplier s, BusinessProvider bp) {
    final balColor = s.balance > 0 ? AppTheme.danger : s.balance < 0 ? AppTheme.success : Colors.grey;
    final balLabel = s.balance > 0 ? 'واجب الادا' : s.balance < 0 ? 'اضافی' : 'برابر';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.warning.withOpacity(0.2),
                  child: Text(s.name.isNotEmpty ? s.name[0] : '?',
                      style: const TextStyle(color: AppTheme.warning, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      if (s.phone.isNotEmpty) Text('📞 ${s.phone}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      if (s.address.isNotEmpty) Text('📍 ${s.address}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Rs. ${s.balance.abs().toStringAsFixed(2)}',
                        style: TextStyle(color: balColor, fontWeight: FontWeight.w900, fontSize: 16)),
                    StatusBadge(label: balLabel, color: balColor),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            // ٹرانزیکشن تاریخچہ بٹن
            if (s.transactions.isNotEmpty) ...[
              ExpansionTile(
                title: Text('📋 تاریخچہ (${s.transactions.length})',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                tilePadding: EdgeInsets.zero,
                children: s.transactions.reversed.take(5).map((t) {
                  final isPositive = t.amount < 0;
                  return TransactionTile(
                    date: t.date,
                    type: t.type,
                    amount: t.amount.abs(),
                    note: t.note,
                    isPositive: isPositive,
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showPayDialog(context, bp, s),
                    icon: const Icon(Icons.payment, size: 16),
                    label: const Text('💸 ادائیگی', style: TextStyle(fontSize: 12)),
                    style: OutlinedButton.styleFrom(foregroundColor: AppTheme.danger, side: const BorderSide(color: AppTheme.danger)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showDiscountDialog(context, bp, s),
                    icon: const Icon(Icons.discount, size: 16),
                    label: const Text('🏷️ ڈسکاؤنٹ', style: TextStyle(fontSize: 12)),
                    style: OutlinedButton.styleFrom(foregroundColor: AppTheme.success, side: const BorderSide(color: AppTheme.success)),
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'edit') _showEditDialog(context, bp, s);
                    if (v == 'delete') _delete(context, bp, s);
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('✏️ ترمیم')),
                    const PopupMenuItem(value: 'delete', child: Text('🗑️ حذف', style: TextStyle(color: AppTheme.danger))),
                  ],
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(border: Border.all(color: AppTheme.cardBorder), borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.more_vert, size: 18),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context, BusinessProvider bp) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final key = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🚚 نیا سپلائر', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              AppFormField(label: '📛 نام', controller: nameCtrl, required: true),
              const SizedBox(height: 12),
              AppFormField(label: '📞 فون', controller: phoneCtrl, keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              AppFormField(label: '📍 پتہ', controller: addressCtrl),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!key.currentState!.validate()) return;
                    await bp.addSupplier(Supplier(
                      id: 0, name: nameCtrl.text.trim(), phone: phoneCtrl.text.trim(),
                      address: addressCtrl.text.trim(), balance: 0,
                      transactions: [], createdAt: DateTime.now().toIso8601String(),
                    ));
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) showSnackBar(context, '✅ سپلائر شامل!');
                  },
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

  void _showEditDialog(BuildContext context, BusinessProvider bp, Supplier s) {
    final nameCtrl = TextEditingController(text: s.name);
    final phoneCtrl = TextEditingController(text: s.phone);
    final addressCtrl = TextEditingController(text: s.address);
    final key = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('✏️ ${s.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              AppFormField(label: '📛 نام', controller: nameCtrl, required: true),
              const SizedBox(height: 12),
              AppFormField(label: '📞 فون', controller: phoneCtrl, keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              AppFormField(label: '📍 پتہ', controller: addressCtrl),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!key.currentState!.validate()) return;
                    await bp.updateSupplier(s.copyWith(
                      name: nameCtrl.text.trim(), phone: phoneCtrl.text.trim(), address: addressCtrl.text.trim(),
                    ));
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) showSnackBar(context, '✅ تبدیلیاں محفوظ!');
                  },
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

  void _showPayDialog(BuildContext context, BusinessProvider bp, Supplier s) {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: DateTime.now().toIso8601String().split('T')[0]);
    final key = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('💸 ${s.name} — ادائیگی', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AppTheme.info.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('موجودہ بیلنس:', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('Rs. ${s.balance.toStringAsFixed(2)}', style: TextStyle(color: s.balance > 0 ? AppTheme.danger : AppTheme.success, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppFormField(
                label: '💰 رقم', controller: amountCtrl, required: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) => (v == null || v.isEmpty || (double.tryParse(v) ?? 0) <= 0) ? 'درست رقم درج کریں' : null,
              ),
              const SizedBox(height: 12),
              DatePickerField(label: '📅 تاریخ', controller: dateCtrl),
              const SizedBox(height: 12),
              AppFormField(label: '📝 نوٹ', controller: noteCtrl),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!key.currentState!.validate()) return;
                    final amount = double.parse(amountCtrl.text);
                    await bp.paySupplier(s.id, amount, dateCtrl.text, noteCtrl.text);
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) showSnackBar(context, '✅ Rs. ${amount.toStringAsFixed(2)} ادا ہوا!');
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger, foregroundColor: Colors.white),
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

  void _showDiscountDialog(BuildContext context, BusinessProvider bp, Supplier s) {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: DateTime.now().toIso8601String().split('T')[0]);
    final key = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('🏷️ ${s.name} — ڈسکاؤنٹ', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              AppFormField(
                label: '💰 ڈسکاؤنٹ رقم', controller: amountCtrl, required: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 12),
              DatePickerField(label: '📅 تاریخ', controller: dateCtrl),
              const SizedBox(height: 12),
              AppFormField(label: '📝 تفصیل', controller: noteCtrl, required: true),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!key.currentState!.validate()) return;
                    final amount = double.parse(amountCtrl.text);
                    await bp.addSupplierDiscount(s.id, amount, dateCtrl.text, noteCtrl.text);
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) showSnackBar(context, '✅ ڈسکاؤنٹ شامل!');
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.success, foregroundColor: Colors.white),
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

  Future<void> _delete(BuildContext context, BusinessProvider bp, Supplier s) async {
    final ok = await showConfirmDialog(context, '🗑️ ${s.name} حذف کریں؟',
        'اس سپلائر اور تمام تاریخچہ کو ہمیشہ کے لیے حذف کریں؟');
    if (ok) {
      await bp.deleteSupplier(s.id);
      if (mounted) showSnackBar(context, '✅ سپلائر حذف!');
    }
  }
}
