import 'package:flutter/material.dart';
import '../../../core/utils/currency_utils.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/constants/app_constants.dart';
import 'package:provider/provider.dart';
import '../../../providers/business_provider.dart';
import '../../../app/theme.dart';
import '../../../widgets/common_widgets.dart';
import '../../../data/models/models.dart';
import 'customer_detail_screen.dart';

// ============================================================
// کسٹمرز اسکرین
// ============================================================

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Customer> _filteredCustomers(List<Customer> all) {
    if (_searchQuery.isEmpty) return all;
    final q = _searchQuery.toLowerCase();
    return all.where((c) {
      return c.name.toLowerCase().contains(q) ||
          c.phone.contains(q) ||
          c.address.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BusinessProvider>(
      builder: (context, bp, _) {
        final customers = _filteredCustomers(bp.customers);
        final totalReceivables =
            bp.customers.fold(0.0, (s, c) => s + (c.balance > 0 ? c.balance : 0));
        final totalOverpaid =
            bp.customers.fold(0.0, (s, c) => s + (c.balance < 0 ? c.balance.abs() : 0));

        return Scaffold(
          appBar: AppBar(
            title: const Text('👥 کسٹمرز'),
            backgroundColor: AppTheme.primary,
            actions: [
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => _showAddCustomerDialog(context, bp),
              ),
            ],
          ),
          body: Column(
            children: [
              // سمری
              Container(
                padding: const EdgeInsets.all(12),
                color: AppTheme.primary,
                child: Row(
                  children: [
                    Expanded(
                      child: _summaryChip('کل کسٹمرز',
                          '${bp.customers.length}', Icons.people, Colors.white),
                    ),
                    Expanded(
                      child: _summaryChip('واجبات',
                          'Rs. ${totalReceivables.toStringAsFixed(0)}',
                          Icons.arrow_downward, Colors.red.shade200),
                    ),
                    Expanded(
                      child: _summaryChip('اضافی',
                          'Rs. ${totalOverpaid.toStringAsFixed(0)}',
                          Icons.arrow_upward, Colors.green.shade200),
                    ),
                  ],
                ),
              ),

              // سرچ
              Padding(
                padding: const EdgeInsets.all(12),
                child: AppSearchBox(
                  controller: _searchCtrl,
                  hint: '🔍 کسٹمر تلاش کریں (نام، فون، پتہ)',
                  onChanged: (v) => setState(() => _searchQuery = v),
                ),
              ),

              // لسٹ
              Expanded(
                child: customers.isEmpty
                    ? EmptyState(
                        message: 'کوئی کسٹمر نہیں ملا',
                        icon: Icons.people_outline,
                        buttonLabel: '➕ کسٹمر شامل کریں',
                        onButtonPress: () =>
                            _showAddCustomerDialog(context, bp),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: customers.length,
                        itemBuilder: (ctx, i) =>
                            _customerCard(ctx, customers[i], bp),
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddCustomerDialog(context, bp),
            backgroundColor: AppTheme.primary,
            child: const Icon(Icons.person_add, color: Colors.white),
          ),
        );
      },
    );
  }

  Widget _summaryChip(
      String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 18),
        Text(value,
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 13)),
        Text(label,
            style: const TextStyle(color: Colors.white60, fontSize: 10)),
      ],
    );
  }

  Widget _customerCard(
      BuildContext context, Customer c, BusinessProvider bp) {
    final balanceColor = c.balance > 0
        ? AppTheme.danger
        : c.balance < 0
            ? AppTheme.success
            : Colors.grey;
    final balanceLabel = c.balance > 0
        ? 'واجب الادا'
        : c.balance < 0
            ? 'اضافی'
            : 'برابر';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => CustomerDetailScreen(customerId: c.id)),
        ),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppTheme.primary.withOpacity(0.1),
                    child: Text(
                      c.name.isNotEmpty ? c.name[0] : '?',
                      style: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                        if (c.phone.isNotEmpty)
                          Text('📞 ${c.phone}',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600)),
                        if (c.address.isNotEmpty)
                          Text('📍 ${c.address}',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Rs. ${c.balance.abs().toStringAsFixed(2)}',
                        style: TextStyle(
                            color: balanceColor,
                            fontWeight: FontWeight.w900,
                            fontSize: 16),
                      ),
                      StatusBadge(label: balanceLabel, color: balanceColor),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _showReceivePaymentDialog(context, bp, c),
                      icon: const Icon(Icons.payments, size: 16),
                      label: const Text('💵 وصولی',
                          style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.success,
                          side: const BorderSide(color: AppTheme.success)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _showDiscountDialog(context, bp, c),
                      icon: const Icon(Icons.discount, size: 16),
                      label: const Text('🏷️ ڈسکاؤنٹ',
                          style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.warning,
                          side: const BorderSide(color: AppTheme.warning)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'tax')
                        _showTaxDialog(context, bp, c);
                      else if (v == 'edit')
                        _showEditCustomerDialog(context, bp, c);
                      else if (v == 'delete')
                        _deleteCustomer(context, bp, c);
                      else if (v == 'detail')
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  CustomerDetailScreen(customerId: c.id)),
                        );
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                          value: 'detail',
                          child: Text('📋 تفصیل دیکھیں')),
                      const PopupMenuItem(
                          value: 'tax', child: Text('🧾 ٹیکس شامل')),
                      const PopupMenuItem(
                          value: 'edit', child: Text('✏️ ترمیم')),
                      const PopupMenuItem(
                          value: 'delete',
                          child: Text('🗑️ حذف',
                              style: TextStyle(color: AppTheme.danger))),
                    ],
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppTheme.cardBorder),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.more_vert, size: 18),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // کسٹمر شامل کریں
  void _showAddCustomerDialog(BuildContext context, BusinessProvider bp) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 20, right: 20, top: 20),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('👤 نیا کسٹمر شامل کریں',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              AppFormField(
                  label: '📛 نام',
                  controller: nameCtrl,
                  required: true),
              const SizedBox(height: 12),
              AppFormField(
                  label: '📞 فون',
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              AppFormField(
                  label: '📍 پتہ',
                  controller: addressCtrl),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    await bp.addCustomer(Customer(
                      id: 0,
                      name: nameCtrl.text.trim(),
                      phone: phoneCtrl.text.trim(),
                      address: addressCtrl.text.trim(),
                      balance: 0,
                      transactions: [],
                      createdAt: DateTime.now().toIso8601String(),
                    ));
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted)
                      showSnackBar(context, '✅ کسٹمر شامل ہو گیا!');
                  },
                  child: const Text('💾 محفوظ کریں'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // کسٹمر ترمیم
  void _showEditCustomerDialog(
      BuildContext context, BusinessProvider bp, Customer c) {
    final nameCtrl = TextEditingController(text: c.name);
    final phoneCtrl = TextEditingController(text: c.phone);
    final addressCtrl = TextEditingController(text: c.address);
    final formKey = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 20, right: 20, top: 20),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('✏️ ${c.name} — ترمیم',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              AppFormField(
                  label: '📛 نام',
                  controller: nameCtrl,
                  required: true),
              const SizedBox(height: 12),
              AppFormField(
                  label: '📞 فون',
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              AppFormField(label: '📍 پتہ', controller: addressCtrl),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final updated = c.copyWith(
                      name: nameCtrl.text.trim(),
                      phone: phoneCtrl.text.trim(),
                      address: addressCtrl.text.trim(),
                    );
                    await bp.updateCustomer(updated);
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted)
                      showSnackBar(context, '✅ تبدیلیاں محفوظ!');
                  },
                  child: const Text('💾 محفوظ کریں'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // وصولی ڈائیلاگ
  void _showReceivePaymentDialog(
      BuildContext context, BusinessProvider bp, Customer c) {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: DateTime.now().toIso8601String().split('T')[0]);
    final formKey = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 20, right: 20, top: 20),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('💵 ${c.name} — وصولی',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('موجودہ بیلنس:',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                        'Rs. ${c.balance.toStringAsFixed(2)}',
                        style: TextStyle(
                            color: c.balance > 0
                                ? AppTheme.danger
                                : AppTheme.success,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppFormField(
                label: '💰 رقم',
                controller: amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                required: true,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'رقم ضروری ہے';
                  if ((double.tryParse(v) ?? 0) <= 0)
                    return 'درست رقم درج کریں';
                  return null;
                },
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
                    if (!formKey.currentState!.validate()) return;
                    final amount = double.parse(amountCtrl.text);
                    await bp.receiveCustomerPayment(
                        c.id, amount, dateCtrl.text, noteCtrl.text);
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted)
                      showSnackBar(context,
                          '✅ Rs. ${amount.toStringAsFixed(2)} وصول ہوا!');
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.success,
                      foregroundColor: Colors.white),
                  child: const Text('💾 محفوظ کریں'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // ڈسکاؤنٹ ڈائیلاگ
  void _showDiscountDialog(
      BuildContext context, BusinessProvider bp, Customer c) {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: DateTime.now().toIso8601String().split('T')[0]);
    final formKey = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 20, right: 20, top: 20),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('🏷️ ${c.name} — ڈسکاؤنٹ',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: AppTheme.warning.withOpacity(0.3)),
                ),
                child: const Text(
                  'ℹ️ ڈسکاؤنٹ دینے سے کسٹمر کا بیلنس کم ہو گا اور منافع میں کمی ہو گی۔',
                  style: TextStyle(fontSize: 12),
                ),
              ),
              const SizedBox(height: 12),
              AppFormField(
                label: '💰 ڈسکاؤنٹ رقم',
                controller: amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                required: true,
              ),
              const SizedBox(height: 12),
              DatePickerField(label: '📅 تاریخ', controller: dateCtrl),
              const SizedBox(height: 12),
              AppFormField(
                  label: '📝 تفصیل', controller: noteCtrl, required: true),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final amount = double.parse(amountCtrl.text);
                    await bp.addCustomerDiscount(
                        c.id, amount, dateCtrl.text, noteCtrl.text);
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted)
                      showSnackBar(context,
                          '✅ ڈسکاؤنٹ Rs. ${amount.toStringAsFixed(2)} شامل!');
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.warning,
                      foregroundColor: Colors.black),
                  child: const Text('💾 محفوظ کریں'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // ٹیکس ڈائیلاگ
  void _showTaxDialog(
      BuildContext context, BusinessProvider bp, Customer c) {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: DateTime.now().toIso8601String().split('T')[0]);
    final formKey = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 20, right: 20, top: 20),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('🧾 ${c.name} — ٹیکس شامل',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.info.withOpacity(0.3)),
                ),
                child: const Text(
                  'ℹ️ یہ رقم کسٹمر کے کھاتے میں جمع ہوگی (انہیں دینی ہوگی) اور منافع میں شامل ہوگی۔',
                  style: TextStyle(fontSize: 12),
                ),
              ),
              const SizedBox(height: 12),
              AppFormField(
                label: '💰 ٹیکس رقم',
                controller: amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                required: true,
              ),
              const SizedBox(height: 12),
              DatePickerField(label: '📅 تاریخ', controller: dateCtrl),
              const SizedBox(height: 12),
              AppFormField(
                label: '📝 تفصیل',
                controller: noteCtrl,
                required: true,
                hint: 'مثلاً: اکٹروئی ٹیکس، ٹرانسپورٹ چارج',
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final amount = double.parse(amountCtrl.text);
                    await bp.addCustomerTax(
                        c.id, amount, dateCtrl.text, noteCtrl.text);
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted)
                      showSnackBar(context,
                          '✅ ٹیکس Rs. ${amount.toStringAsFixed(2)} شامل!');
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.info,
                      foregroundColor: Colors.white),
                  child: const Text('💾 محفوظ کریں'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteCustomer(
      BuildContext context, BusinessProvider bp, Customer c) async {
    final confirm = await showConfirmDialog(
      context,
      '🗑️ ${c.name} حذف کریں؟',
      'یہ کسٹمر اور اس کی تمام تاریخچہ ہمیشہ کے لیے حذف ہو جائے گی!',
    );
    if (confirm) {
      await bp.deleteCustomer(c.id);
      if (mounted) showSnackBar(context, '✅ کسٹمر حذف ہو گیا!');
    }
  }
}

// AppUtils extension
extension AppUtils on Object {
  static String sanitizeInput(String input) =>
      input.replaceAll(RegExp(r'[<>"\']'), '').trim();
  static String today() =>
      DateTime.now().toIso8601String().split('T')[0];
}
