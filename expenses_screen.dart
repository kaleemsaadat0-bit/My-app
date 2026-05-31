import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/business_provider.dart';
import '../../../app/theme.dart';
import '../../../widgets/common_widgets.dart';
import '../../../data/models/models.dart';

// ============================================================
// اخراجات اسکرین
// ============================================================

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});
  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  String _dateFilter = '';
  String _categoryFilter = 'تمام';

  @override
  Widget build(BuildContext context) {
    return Consumer<BusinessProvider>(builder: (context, bp, _) {
      // فلٹر
      List<Expense> filtered = bp.expenses;
      if (_dateFilter.isNotEmpty) {
        filtered = filtered.where((e) => e.date == _dateFilter).toList();
      }
      if (_categoryFilter != 'تمام') {
        filtered = filtered.where((e) => e.category == _categoryFilter).toList();
      }

      final total = filtered.fold(0.0, (s, e) => s + e.amount);

      // کیٹیگری سمری
      final Map<String, double> catSummary = {};
      for (final e in bp.expenses) {
        catSummary[e.category] = (catSummary[e.category] ?? 0) + e.amount;
      }

      return Scaffold(
        appBar: AppBar(
          title: const Text('💸 اخراجات'),
          backgroundColor: AppTheme.danger,
          actions: [
            IconButton(
              icon: const Icon(Icons.calendar_today),
              onPressed: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (d != null) {
                  setState(() => _dateFilter = d.toIso8601String().split('T')[0]);
                }
              },
            ),
            if (_dateFilter.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () => setState(() => _dateFilter = ''),
              ),
          ],
        ),
        body: Column(
          children: [
            // سمری بار
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              color: AppTheme.danger,
              child: Row(
                children: [
                  Expanded(child: _chip('کل اخراجات', 'Rs. ${bp.totalExpenses.toStringAsFixed(0)}', Colors.white)),
                  Expanded(child: _chip('آج', 'Rs. ${bp.todayExpTotal.toStringAsFixed(0)}', Colors.orange.shade200)),
                  Expanded(child: _chip('فلٹر', 'Rs. ${total.toStringAsFixed(0)}',
                      _dateFilter.isNotEmpty ? Colors.yellow.shade200 : Colors.white)),
                ],
              ),
            ),

            // فلٹر
            if (_dateFilter.isNotEmpty || _categoryFilter != 'تمام')
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                color: AppTheme.warning.withOpacity(0.15),
                child: Row(
                  children: [
                    if (_dateFilter.isNotEmpty) ...[
                      const Icon(Icons.filter_alt, size: 14, color: AppTheme.warning),
                      const SizedBox(width: 4),
                      Text('تاریخ: $_dateFilter', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                    if (_categoryFilter != 'تمام') ...[
                      const SizedBox(width: 8),
                      Text('کیٹیگری: $_categoryFilter', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                    const Spacer(),
                    TextButton(
                      onPressed: () => setState(() {
                        _dateFilter = '';
                        _categoryFilter = 'تمام';
                      }),
                      child: const Text('صاف', style: TextStyle(color: AppTheme.danger, fontSize: 12)),
                    ),
                  ],
                ),
              ),

            // کیٹیگری فلٹر چپس
            if (catSummary.isNotEmpty) ...[
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  children: [
                    _catChip('تمام', catSummary.values.fold(0.0, (s, v) => s + v)),
                    ...catSummary.entries.map((e) => _catChip(e.key, e.value)),
                  ],
                ),
              ),
            ],

            // لسٹ
            Expanded(
              child: filtered.isEmpty
                  ? EmptyState(
                      message: 'کوئی خرچہ نہیں',
                      icon: Icons.money_off_outlined,
                      buttonLabel: '➕ خرچہ شامل کریں',
                      onButtonPress: () => _showAddDialog(context, bp),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: filtered.length,
                      itemBuilder: (ctx, i) => _expenseCard(ctx, filtered[i], bp),
                    ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showAddDialog(context, bp),
          backgroundColor: AppTheme.danger,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: const Text('خرچہ شامل کریں'),
        ),
      );
    });
  }

  Widget _chip(String label, String value, Color color) => Column(
    children: [
      Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
      Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10)),
    ],
  );

  Widget _catChip(String cat, double total) {
    final isSelected = _categoryFilter == cat;
    return GestureDetector(
      onTap: () => setState(() => _categoryFilter = cat),
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.danger : AppTheme.lightBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppTheme.danger : AppTheme.cardBorder),
        ),
        child: Text(
          '$cat (${total.toStringAsFixed(0)})',
          style: TextStyle(
            fontSize: 11,
            color: isSelected ? Colors.white : AppTheme.textPrimary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _expenseCard(BuildContext context, Expense e, BusinessProvider bp) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.danger.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_getCategoryIcon(e.category), color: AppTheme.danger, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.category,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  Text(e.date, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                  if (e.note != null && e.note!.isNotEmpty)
                    Text(e.note!, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Rs. ${e.amount.toStringAsFixed(2)}',
                    style: const TextStyle(
                        color: AppTheme.danger, fontWeight: FontWeight.w900, fontSize: 16)),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, size: 16, color: AppTheme.orange),
                      onPressed: () => _showEditDialog(context, bp, e),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      icon: const Icon(Icons.delete, size: 16, color: AppTheme.danger),
                      onPressed: () => _deleteExpense(context, bp, e),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String cat) {
    switch (cat) {
      case 'کرایہ': return Icons.home;
      case 'بجلی': return Icons.bolt;
      case 'پانی': return Icons.water_drop;
      case 'گیس': return Icons.local_fire_department;
      case 'تنخواہ': return Icons.person;
      case 'ٹرانسپورٹ': return Icons.local_shipping;
      case 'مرمت': return Icons.build;
      case 'ٹیلیفون': return Icons.phone;
      case 'انٹرنیٹ': return Icons.wifi;
      default: return Icons.receipt_long;
    }
  }

  void _showAddDialog(BuildContext context, BusinessProvider bp) {
    String selectedCategory = expenseCategories.first;
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final dateCtrl = TextEditingController(
        text: DateTime.now().toIso8601String().split('T')[0]);
    final key = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              left: 20, right: 20, top: 20),
          child: Form(
            key: key,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('💸 نیا خرچہ',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),

                // کیٹیگری
                const Text('📂 کیٹیگری *',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  items: expenseCategories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setSt(() => selectedCategory = v!),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(height: 12),
                AppFormField(
                  label: '💰 رقم',
                  controller: amountCtrl,
                  required: true,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) => (v == null ||
                          v.isEmpty ||
                          (double.tryParse(v) ?? 0) <= 0)
                      ? 'درست رقم درج کریں'
                      : null,
                ),
                const SizedBox(height: 12),
                DatePickerField(label: '📅 تاریخ', controller: dateCtrl),
                const SizedBox(height: 12),
                AppFormField(
                    label: '📝 نوٹ', controller: noteCtrl,
                    hint: 'اختیاری تفصیل'),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (!key.currentState!.validate()) return;
                      await bp.addExpense(
                        category: selectedCategory,
                        amount: double.parse(amountCtrl.text),
                        date: dateCtrl.text,
                        note: noteCtrl.text.trim().isNotEmpty
                            ? noteCtrl.text.trim()
                            : null,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (mounted) showSnackBar(context, '✅ خرچہ محفوظ!');
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.danger,
                        foregroundColor: Colors.white),
                    child: const Text('💾 محفوظ کریں'),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, BusinessProvider bp, Expense e) {
    String selectedCategory = e.category;
    final amountCtrl = TextEditingController(text: e.amount.toString());
    final noteCtrl = TextEditingController(text: e.note ?? '');
    final dateCtrl = TextEditingController(text: e.date);
    final key = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              left: 20, right: 20, top: 20),
          child: Form(
            key: key,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('✏️ خرچہ ترمیم',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                const Text('📂 کیٹیگری',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  items: expenseCategories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setSt(() => selectedCategory = v!),
                  decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                ),
                const SizedBox(height: 12),
                AppFormField(
                    label: '💰 رقم', controller: amountCtrl, required: true,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true)),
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
                      final cashDiff =
                          (double.tryParse(amountCtrl.text) ?? 0) - e.amount;
                      // پہلے پرانا حذف، پھر نیا شامل کریں
                      await bp.deleteExpense(e.id);
                      await bp.addExpense(
                        category: selectedCategory,
                        amount: double.parse(amountCtrl.text),
                        date: dateCtrl.text,
                        note: noteCtrl.text.trim().isNotEmpty ? noteCtrl.text.trim() : null,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (mounted) showSnackBar(context, '✅ ترمیم محفوظ!');
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.orange, foregroundColor: Colors.white),
                    child: const Text('💾 محفوظ'),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _deleteExpense(
      BuildContext context, BusinessProvider bp, Expense e) async {
    final ok = await showConfirmDialog(
        context, '🗑️ خرچہ حذف کریں؟',
        'Rs. ${e.amount.toStringAsFixed(2)} — ${e.category} — ${e.date}');
    if (ok) {
      await bp.deleteExpense(e.id);
      if (mounted) showSnackBar(context, '✅ خرچہ حذف!');
    }
  }

  static const List<String> expenseCategories = [
    'کرایہ', 'بجلی', 'پانی', 'گیس', 'تنخواہ', 'ٹرانسپورٹ',
    'مرمت', 'اشتہار', 'ٹیکس', 'بیمہ', 'دفتری اخراجات', 'صفائی',
    'سیکیورٹی', 'ٹیلیفون', 'انٹرنیٹ', 'پیکنگ', 'لوڈنگ/انلوڈنگ', 'دیگر',
  ];
}

