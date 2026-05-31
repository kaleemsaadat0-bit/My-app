import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/business_provider.dart';
import '../../../app/theme.dart';
import '../../../widgets/common_widgets.dart';
import '../../../data/models/models.dart';

// ============================================================
// ادھار مینجمنٹ اسکرین
// balance > 0 = ہم نے دینا ہے (Given)
// balance < 0 = ہم نے لینا ہے (Taken)
// ============================================================

class UdharScreen extends StatefulWidget {
  const UdharScreen({super.key});
  @override
  State<UdharScreen> createState() => _UdharScreenState();
}

class _UdharScreenState extends State<UdharScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BusinessProvider>(builder: (context, bp, _) {
      final allPersons = bp.udharPersons;
      final given = allPersons.where((u) => u.balance > 0).toList();
      final taken = allPersons.where((u) => u.balance < 0).toList();
      final settled = allPersons.where((u) => u.balance == 0).toList();

      final totalGiven = given.fold(0.0, (s, u) => s + u.balance);
      final totalTaken = taken.fold(0.0, (s, u) => s + u.balance.abs());

      final q = _searchQuery.toLowerCase();
      List<UdharPerson> current;
      if (_tabCtrl.index == 0) {
        current = _searchQuery.isEmpty
            ? given
            : given.where((u) => u.name.toLowerCase().contains(q)).toList();
      } else if (_tabCtrl.index == 1) {
        current = _searchQuery.isEmpty
            ? taken
            : taken.where((u) => u.name.toLowerCase().contains(q)).toList();
      } else {
        current = _searchQuery.isEmpty
            ? settled
            : settled.where((u) => u.name.toLowerCase().contains(q)).toList();
      }

      return Scaffold(
        appBar: AppBar(
          title: const Text('🤝 ادھار مینجمنٹ'),
          backgroundColor: AppTheme.purple,
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _showAddDialog(context, bp),
            ),
          ],
          bottom: TabBar(
            controller: _tabCtrl,
            onTap: (_) => setState(() {}),
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            tabs: [
              Tab(text: '📤 دیا (${given.length})'),
              Tab(text: '📥 لیا (${taken.length})'),
              Tab(text: '✅ برابر (${settled.length})'),
            ],
          ),
        ),
        body: Column(
          children: [
            // سمری
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              color: AppTheme.purple,
              child: Row(
                children: [
                  Expanded(child: _chip('کل دیا', 'Rs. ${totalGiven.toStringAsFixed(0)}', Colors.orange.shade200)),
                  Expanded(child: _chip('کل لیا', 'Rs. ${totalTaken.toStringAsFixed(0)}', Colors.green.shade200)),
                  Expanded(child: _chip('خالص', 'Rs. ${(totalGiven - totalTaken).abs().toStringAsFixed(0)}',
                      totalGiven >= totalTaken ? Colors.orange.shade200 : Colors.green.shade200)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: AppSearchBox(
                controller: _searchCtrl,
                hint: '🔍 نام سے تلاش',
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
            ),
            Expanded(
              child: current.isEmpty
                  ? EmptyState(
                      message: 'کوئی ریکارڈ نہیں',
                      icon: Icons.handshake_outlined,
                      buttonLabel: '➕ شامل کریں',
                      onButtonPress: () => _showAddDialog(context, bp),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: current.length,
                      itemBuilder: (ctx, i) => _card(ctx, current[i], bp),
                    ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showAddDialog(context, bp),
          backgroundColor: AppTheme.purple,
          child: const Icon(Icons.person_add, color: Colors.white),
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

  Widget _card(BuildContext context, UdharPerson u, BusinessProvider bp) {
    final isGiven = u.balance > 0;
    final isSettled = u.balance == 0;
    final color = isSettled ? Colors.grey : isGiven ? AppTheme.orange : AppTheme.success;
    final label = isSettled ? 'برابر' : isGiven ? 'دیا (واپس لینا ہے)' : 'لیا (واپس دینا ہے)';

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
                  backgroundColor: color.withOpacity(0.1),
                  child: Text(u.name.isNotEmpty ? u.name[0] : '?',
                      style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(u.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      if (u.phone.isNotEmpty)
                        Text('📞 ${u.phone}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Rs. ${u.balance.abs().toStringAsFixed(2)}',
                        style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 16)),
                    StatusBadge(label: label, color: color),
                  ],
                ),
              ],
            ),
            if (u.transactions.isNotEmpty) ...[
              const SizedBox(height: 8),
              ExpansionTile(
                title: Text('📋 تاریخچہ (${u.transactions.length})',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                tilePadding: EdgeInsets.zero,
                children: u.transactions.reversed.take(5).map((t) {
                  final pos = t.amount < 0 || t.type == 'واپسی';
                  return TransactionTile(
                    date: t.date, type: t.type, amount: t.amount.abs(),
                    note: t.note, isPositive: pos,
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (!isGiven || isSettled)
                  _actionBtn('📤 ادھار دیں', AppTheme.orange, () => _giveUdhar(context, bp, u)),
                if (isGiven || isSettled)
                  _actionBtn('📥 ادھار لیں', AppTheme.success, () => _takeUdhar(context, bp, u)),
                _actionBtn('↩️ واپسی', AppTheme.primary, () => _returnUdhar(context, bp, u)),
                _actionBtn('✏️ ترمیم', AppTheme.info, () => _showEditDialog(context, bp, u)),
                _actionBtn('🗑️ حذف', AppTheme.danger, () => _delete(context, bp, u)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionBtn(String label, Color color, VoidCallback onTap) =>
      OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
        ),
        child: Text(label),
      );

  void _showAddDialog(BuildContext context, BusinessProvider bp) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final key = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🤝 نیا شخص شامل کریں', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                    await bp.addUdharPerson(UdharPerson(
                      id: 0, name: nameCtrl.text.trim(), phone: phoneCtrl.text.trim(),
                      address: addressCtrl.text.trim(), balance: 0,
                      transactions: [], createdAt: DateTime.now().toIso8601String(),
                    ));
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) showSnackBar(context, '✅ شخص شامل!');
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

  void _showEditDialog(BuildContext context, BusinessProvider bp, UdharPerson u) {
    final nameCtrl = TextEditingController(text: u.name);
    final phoneCtrl = TextEditingController(text: u.phone);
    final addressCtrl = TextEditingController(text: u.address);
    final key = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Form(key: key,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('✏️ ${u.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            AppFormField(label: '📛 نام', controller: nameCtrl, required: true),
            const SizedBox(height: 12),
            AppFormField(label: '📞 فون', controller: phoneCtrl, keyboardType: TextInputType.phone),
            const SizedBox(height: 12),
            AppFormField(label: '📍 پتہ', controller: addressCtrl),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: () async {
                if (!key.currentState!.validate()) return;
                await bp.updateUdharPerson(u.copyWith(name: nameCtrl.text.trim(), phone: phoneCtrl.text.trim(), address: addressCtrl.text.trim()));
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) showSnackBar(context, '✅ محفوظ!');
              },
              child: const Text('💾 محفوظ'),
            )),
            const SizedBox(height: 16),
          ]),
        ),
      ),
    );
  }

  void _giveUdhar(BuildContext context, BusinessProvider bp, UdharPerson u) {
    _udharDialog(context, bp, u, '📤 ادھار دیں (کیش آؤٹ)',
        AppTheme.orange, (amount, date, note) async {
      await bp.giveUdhar(u.id, amount, date, note);
      if (mounted) showSnackBar(context, '✅ Rs. ${amount.toStringAsFixed(2)} ادھار دیا!');
    });
  }

  void _takeUdhar(BuildContext context, BusinessProvider bp, UdharPerson u) {
    _udharDialog(context, bp, u, '📥 ادھار لیں (کیش ان)',
        AppTheme.success, (amount, date, note) async {
      await bp.takeUdhar(u.id, amount, date, note);
      if (mounted) showSnackBar(context, '✅ Rs. ${amount.toStringAsFixed(2)} ادھار لیا!');
    });
  }

  void _returnUdhar(BuildContext context, BusinessProvider bp, UdharPerson u) {
    final isGiven = u.balance > 0;
    _udharDialog(context, bp, u,
        isGiven ? '↩️ واپسی (آپ نے دیا تھا، واپس آیا)' : '↩️ واپسی (آپ نے لیا تھا، واپس دیں)',
        AppTheme.primary, (amount, date, note) async {
      await bp.returnUdhar(u.id, amount, isGiven, date, note);
      if (mounted) showSnackBar(context, '✅ واپسی Rs. ${amount.toStringAsFixed(2)} محفوظ!');
    });
  }

  void _udharDialog(BuildContext context, BusinessProvider bp, UdharPerson u,
      String title, Color color,
      Future<void> Function(double, String, String) onSave) {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: DateTime.now().toIso8601String().split('T')[0]);
    final key = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Form(key: key,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('موجودہ بیلنس:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('Rs. ${u.balance.abs().toStringAsFixed(2)}', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
              ]),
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
                  await onSave(double.parse(amountCtrl.text), dateCtrl.text, noteCtrl.text);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white),
                child: const Text('💾 محفوظ'),
              ),
            ),
            const SizedBox(height: 16),
          ]),
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, BusinessProvider bp, UdharPerson u) async {
    final ok = await showConfirmDialog(context, '🗑️ ${u.name} حذف کریں؟', 'تمام تاریخچہ حذف ہو جائے گا!');
    if (ok) {
      await bp.deleteUdharPerson(u.id);
      if (mounted) showSnackBar(context, '✅ حذف!');
    }
  }
}
