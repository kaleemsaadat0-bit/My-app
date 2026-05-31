import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/business_provider.dart';
import '../../../app/theme.dart';
import '../../../widgets/common_widgets.dart';
import '../../../data/models/models.dart';
import 'add_sale_screen.dart';

// ============================================================
// ٹرانزیکشنز اسکرین (فروخت + خریداری)
// ============================================================

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});
  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  String _dateFilter = '';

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
      final sales = _dateFilter.isEmpty
          ? bp.sales
          : bp.sales.where((s) => s.date == _dateFilter).toList();
      final purchases = _dateFilter.isEmpty
          ? bp.purchases
          : bp.purchases.where((p) => p.date == _dateFilter).toList();

      final totalSales = sales.fold(0.0, (s, x) => s + x.total);
      final totalPurchases = purchases.fold(0.0, (s, x) => s + x.total);

      return Scaffold(
        appBar: AppBar(
          title: const Text('🔄 ٹرانزیکشنز'),
          backgroundColor: const Color(0xFF343a40),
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
                if (d != null) setState(() => _dateFilter = d.toIso8601String().split('T')[0]);
              },
            ),
            if (_dateFilter.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () => setState(() => _dateFilter = ''),
              ),
          ],
          bottom: TabBar(
            controller: _tabs,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            tabs: [
              Tab(text: '🛒 فروخت (${sales.length})'),
              Tab(text: '📦 خریداری (${purchases.length})'),
            ],
          ),
        ),
        body: Column(
          children: [
            // فلٹر بار
            if (_dateFilter.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                color: AppTheme.warning.withOpacity(0.2),
                child: Row(
                  children: [
                    const Icon(Icons.filter_alt, size: 16, color: AppTheme.warning),
                    const SizedBox(width: 6),
                    Text('فلٹر: $_dateFilter', style: const TextStyle(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    TextButton(
                        onPressed: () => setState(() => _dateFilter = ''),
                        child: const Text('صاف کریں', style: TextStyle(color: AppTheme.danger))),
                  ],
                ),
              ),
            // سمری
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              color: const Color(0xFF343a40),
              child: Row(
                children: [
                  Expanded(child: _chip('فروخت', 'Rs. ${totalSales.toStringAsFixed(0)}', AppTheme.success)),
                  Expanded(child: _chip('خریداری', 'Rs. ${totalPurchases.toStringAsFixed(0)}', AppTheme.warning)),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _SalesList(sales: sales, bp: bp),
                  _PurchasesList(purchases: purchases, bp: bp),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FloatingActionButton.extended(
              heroTag: 'purchase',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddPurchaseScreen()),
              ),
              backgroundColor: AppTheme.warning,
              foregroundColor: Colors.black,
              icon: const Icon(Icons.add_box),
              label: const Text('نئی خریداری'),
            ),
            const SizedBox(height: 10),
            FloatingActionButton.extended(
              heroTag: 'sale',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddSaleScreen()),
              ),
              backgroundColor: AppTheme.success,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('نئی فروخت'),
            ),
          ],
        ),
      );
    });
  }

  Widget _chip(String label, String value, Color color) => Column(children: [
    Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
  ]);
}

class _SalesList extends StatelessWidget {
  final List<Sale> sales;
  final BusinessProvider bp;
  const _SalesList({required this.sales, required this.bp});

  @override
  Widget build(BuildContext context) {
    if (sales.isEmpty) {
      return EmptyState(
        message: 'کوئی فروخت نہیں',
        icon: Icons.shopping_cart_outlined,
        buttonLabel: '➕ نئی فروخت',
        onButtonPress: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddSaleScreen())),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: sales.length,
      itemBuilder: (ctx, i) {
        final sale = sales[i];
        final customer = bp.getCust(sale.customerId);
        final itemDesc = sale.items.map((si) {
          final item = bp.getStock(si.itemId);
          return '${item?.name ?? '?'} ×${si.qty}${item?.unit ?? ''}';
        }).join('، ');
        final profit = sale.items.fold(0.0, (s, si) {
          final cost = si.costRate > 0 ? si.costRate : bp.getWac(si.itemId);
          return s + si.total - (cost * si.qty);
        });

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(customer?.name ?? 'کسٹمر نہیں', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text(sale.date, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                        if (itemDesc.isNotEmpty) Text(itemDesc, style: const TextStyle(fontSize: 12)),
                        if (sale.note != null && sale.note!.isNotEmpty)
                          Text('📝 ${sale.note}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                      ],
                    )),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Rs. ${sale.total.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.success, fontSize: 16)),
                        if (sale.creditAmount > 0)
                          Text('بقایا: Rs. ${sale.creditAmount.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 11, color: AppTheme.danger)),
                        Text('منافع: Rs. ${profit.toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 11, color: AppTheme.success)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (sale.discount > 0) _tag('ڈسکاؤنٹ: ${sale.discount.toStringAsFixed(0)}', AppTheme.warning),
                    if (sale.fee > 0) _tag('چارج: ${sale.fee.toStringAsFixed(0)}', AppTheme.orange),
                    _tag('نقد: ${sale.cashReceived.toStringAsFixed(0)}', AppTheme.success),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.delete, color: AppTheme.danger, size: 20),
                      onPressed: () => _deleteSale(context, sale),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _tag(String label, Color color) => Container(
    margin: const EdgeInsets.only(right: 6),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
    child: Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold)),
  );

  Future<void> _deleteSale(BuildContext context, Sale sale) async {
    final ok = await showConfirmDialog(context, '🗑️ فروخت حذف کریں؟',
        'یہ فروخت حذف ہو گی، اسٹاک واپس آئے گا، اور کسٹمر بیلنس اپڈیٹ ہو گا۔');
    if (ok) {
      await bp.deleteSale(sale.id);
      if (context.mounted) showSnackBar(context, '✅ فروخت حذف!');
    }
  }
}

class _PurchasesList extends StatelessWidget {
  final List<Purchase> purchases;
  final BusinessProvider bp;
  const _PurchasesList({required this.purchases, required this.bp});

  @override
  Widget build(BuildContext context) {
    if (purchases.isEmpty) {
      return EmptyState(
        message: 'کوئی خریداری نہیں',
        icon: Icons.inventory_2_outlined,
        buttonLabel: '➕ نئی خریداری',
        onButtonPress: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddPurchaseScreen())),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: purchases.length,
      itemBuilder: (ctx, i) {
        final p = purchases[i];
        final supplier = bp.getSupp(p.supplierId);
        final itemDesc = p.items.map((pi) {
          final item = bp.getStock(pi.itemId);
          return '${item?.name ?? '?'} ×${pi.qty}${item?.unit ?? ''}';
        }).join('، ');

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(supplier?.name ?? 'سپلائر نہیں', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text(p.date, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                        if (itemDesc.isNotEmpty) Text(itemDesc, style: const TextStyle(fontSize: 12)),
                        if (p.note != null && p.note!.isNotEmpty)
                          Text('📝 ${p.note}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                      ],
                    )),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Rs. ${p.total.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.warning, fontSize: 16)),
                        if (p.creditAmount > 0)
                          Text('بقایا: Rs. ${p.creditAmount.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 11, color: AppTheme.danger)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    if (p.discount > 0) _tag('ڈسکاؤنٹ: ${p.discount.toStringAsFixed(0)}', AppTheme.success),
                    _tag('ادا: ${p.cashPaid.toStringAsFixed(0)}', AppTheme.warning),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.delete, color: AppTheme.danger, size: 20),
                      onPressed: () => _deletePurchase(context, p),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _tag(String label, Color color) => Container(
    margin: const EdgeInsets.only(right: 6),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
    child: Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold)),
  );

  Future<void> _deletePurchase(BuildContext context, Purchase p) async {
    final ok = await showConfirmDialog(context, '🗑️ خریداری حذف کریں؟',
        'یہ خریداری حذف ہو گی، اسٹاک واپس کٹے گا، اور سپلائر بیلنس اپڈیٹ ہو گا۔');
    if (ok) {
      await bp.deletePurchase(p.id);
      if (context.mounted) showSnackBar(context, '✅ خریداری حذف!');
    }
  }
}

// ============================================================
// نئی خریداری اسکرین
// ============================================================

class AddPurchaseScreen extends StatefulWidget {
  const AddPurchaseScreen({super.key});
  @override
  State<AddPurchaseScreen> createState() => _AddPurchaseScreenState();
}

class _AddPurchaseScreenState extends State<AddPurchaseScreen> {
  Supplier? _selectedSupplier;
  List<_PurchaseItemEntry> _items = [];
  final _discountCtrl = TextEditingController(text: '0');
  final _feeCtrl = TextEditingController(text: '0');
  final _cashCtrl = TextEditingController(text: '0');
  final _noteCtrl = TextEditingController();
  final _dateCtrl = TextEditingController(text: DateTime.now().toIso8601String().split('T')[0]);
  bool _isProcessing = false;

  @override
  void dispose() {
    _discountCtrl.dispose(); _feeCtrl.dispose();
    _cashCtrl.dispose(); _noteCtrl.dispose(); _dateCtrl.dispose();
    super.dispose();
  }

  double get _subTotal => _items.fold(0.0, (s, i) => s + (i.qty * i.rate));
  double get _discount => double.tryParse(_discountCtrl.text) ?? 0;
  double get _fee => double.tryParse(_feeCtrl.text) ?? 0;
  double get _total => _subTotal - _discount + _fee;
  double get _cashPaid => double.tryParse(_cashCtrl.text) ?? 0;
  double get _creditAmount => _total - _cashPaid;

  void _addItem(StockItem item) {
    final existing = _items.indexWhere((i) => i.itemId == item.id);
    setState(() {
      if (existing != -1) {
        _items[existing].qty += 1;
      } else {
        _items.add(_PurchaseItemEntry(
          itemId: item.id, itemName: item.name, unit: item.unit,
          rate: item.purchaseRate, qty: 1,
        ));
      }
    });
  }

  Future<void> _savePurchase() async {
    if (_selectedSupplier == null) {
      showSnackBar(context, '❌ سپلائر منتخب کریں!', isError: true); return;
    }
    if (_items.isEmpty) {
      showSnackBar(context, '❌ کم از کم ایک آئٹم شامل کریں!', isError: true); return;
    }
    for (final item in _items) {
      if (item.qty <= 0 || item.rate <= 0) {
        showSnackBar(context, '❌ ${item.itemName} کی مقدار/ریٹ درست کریں!', isError: true); return;
      }
    }
    setState(() => _isProcessing = true);
    try {
      final bp = context.read<BusinessProvider>();
      final purchaseItems = _items.map((i) => PurchaseItem(
        itemId: i.itemId, qty: i.qty, rate: i.rate, total: i.qty * i.rate,
      )).toList();
      await bp.addPurchase(
        supplierId: _selectedSupplier!.id,
        items: purchaseItems,
        discount: _discount, fee: _fee,
        cashPaid: _cashPaid > _total ? _total : _cashPaid,
        date: _dateCtrl.text,
        note: _noteCtrl.text.trim().isNotEmpty ? _noteCtrl.text.trim() : null,
      );
      if (mounted) {
        showSnackBar(context, '✅ خریداری مکمل! Rs. ${_total.toStringAsFixed(2)}');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) showSnackBar(context, '❌ $e', isError: true);
    }
    setState(() => _isProcessing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BusinessProvider>(builder: (context, bp, _) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('📦 نئی خریداری'),
          backgroundColor: AppTheme.warning,
          foregroundColor: Colors.black,
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: Column(children: [
                // سپلائر
                Card(child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('🚚 سپلائر منتخب کریں', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.warning)),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<Supplier>(
                      value: _selectedSupplier,
                      items: bp.suppliers.map((s) => DropdownMenuItem(value: s, child: Text(
                        '${s.name}${s.balance > 0 ? ' (بقایا: ${s.balance.toStringAsFixed(0)})' : ''}',
                        style: TextStyle(color: s.balance > 0 ? AppTheme.danger : null),
                      ))).toList(),
                      onChanged: (s) => setState(() => _selectedSupplier = s),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        hintText: 'سپلائر منتخب کریں',
                      ),
                    ),
                  ]),
                )),
                const SizedBox(height: 12),

                // آئٹمز
                Card(child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('📦 آئٹمز', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.info)),
                    const SizedBox(height: 10),
                    _ItemSearchWidget(stockItems: bp.stockItems, onItemSelected: _addItem),
                    const SizedBox(height: 10),
                    if (_items.isEmpty)
                      const Padding(padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text('کوئی آئٹم نہیں', style: TextStyle(color: Colors.grey))),
                    ..._items.asMap().entries.map((e) => _itemRow(e.key, e.value)),
                  ]),
                )),
                const SizedBox(height: 12),

                // پیمنٹ
                Card(child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('💰 پیمنٹ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.success)),
                    const SizedBox(height: 10),
                    _sumRow('سب ٹوٹل:', 'Rs. ${_subTotal.toStringAsFixed(2)}'),
                    const SizedBox(height: 8),
                    Row(children: [
                      Expanded(child: _field('ڈسکاؤنٹ', _discountCtrl)),
                      const SizedBox(width: 12),
                      Expanded(child: _field('اضافی چارج', _feeCtrl)),
                    ]),
                    const SizedBox(height: 8),
                    _sumRow('کل:', 'Rs. ${_total.toStringAsFixed(2)}', large: true),
                    const SizedBox(height: 8),
                    _field('نقد ادا (Rs.)', _cashCtrl),
                    const SizedBox(height: 6),
                    Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                      TextButton(onPressed: () { _cashCtrl.text = _total.toStringAsFixed(2); setState(() {}); }, child: const Text('مکمل ادائیگی')),
                      TextButton(onPressed: () { _cashCtrl.text = '0'; setState(() {}); }, child: const Text('بقایا', style: TextStyle(color: AppTheme.danger))),
                    ]),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (_creditAmount > 0 ? AppTheme.danger : AppTheme.success).withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text(_creditAmount > 0 ? '⏳ بقایا:' : '✅ مکمل', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('Rs. ${_creditAmount.abs().toStringAsFixed(2)}',
                            style: TextStyle(color: _creditAmount > 0 ? AppTheme.danger : AppTheme.success, fontWeight: FontWeight.w900, fontSize: 16)),
                      ]),
                    ),
                    const SizedBox(height: 8),
                    Row(children: [
                      Expanded(child: _dateField()),
                      const SizedBox(width: 12),
                      Expanded(child: _field('نوٹ', _noteCtrl)),
                    ]),
                  ]),
                )),
                const SizedBox(height: 90),
              ]),
            ),
            if (_isProcessing) const LoadingOverlay(),
          ],
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.all(14),
          color: Colors.white,
          child: ElevatedButton(
            onPressed: _isProcessing ? null : _savePurchase,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.warning, foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _isProcessing
                ? const CircularProgressIndicator(color: Colors.black)
                : Text('✅ خریداری مکمل — Rs. ${_total.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      );
    });
  }

  Widget _sumRow(String l, String v, {bool large = false}) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(l, style: const TextStyle(fontWeight: FontWeight.bold)),
      Text(v, style: TextStyle(fontWeight: large ? FontWeight.w900 : FontWeight.normal,
          fontSize: large ? 16 : 14, color: large ? AppTheme.warning : null)),
    ],
  );

  Widget _field(String label, TextEditingController ctrl) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
      const SizedBox(height: 4),
      TextFormField(
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textAlign: TextAlign.right,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        ),
      ),
    ],
  );

  Widget _dateField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('📅 تاریخ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
      const SizedBox(height: 4),
      TextFormField(
        controller: _dateCtrl,
        readOnly: true,
        onTap: () async {
          final d = await showDatePicker(context: context,
            initialDate: DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
          if (d != null) _dateCtrl.text = d.toIso8601String().split('T')[0];
        },
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          suffixIcon: const Icon(Icons.calendar_today, size: 18),
        ),
      ),
    ],
  );

  Widget _itemRow(int idx, _PurchaseItemEntry item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: AppTheme.lightBg,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(item.itemName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
            IconButton(
              icon: const Icon(Icons.delete, color: AppTheme.danger, size: 18),
              onPressed: () => setState(() => _items.removeAt(idx)),
              padding: EdgeInsets.zero, constraints: const BoxConstraints(),
            ),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: _miniInput('مقدار (${item.unit})', item.qty.toString(), (v) {
              setState(() => _items[idx].qty = double.tryParse(v) ?? 0);
            })),
            const SizedBox(width: 10),
            Expanded(child: _miniInput('ریٹ (Rs.)', item.rate.toStringAsFixed(2), (v) {
              setState(() => _items[idx].rate = double.tryParse(v) ?? 0);
            })),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('کل', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(color: AppTheme.warning.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                child: Text('Rs. ${(item.qty * item.rate).toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.warning, fontSize: 13)),
              ),
            ])),
          ]),
        ]),
      ),
    );
  }

  Widget _miniInput(String label, String init, ValueChanged<String> onChange) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
      const SizedBox(height: 3),
      TextFormField(
        initialValue: init,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textAlign: TextAlign.right,
        onChanged: onChange,
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
          isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        ),
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
      ),
    ],
  );
}

class _PurchaseItemEntry {
  final int itemId;
  final String itemName;
  final String unit;
  double rate;
  double qty;

  _PurchaseItemEntry({required this.itemId, required this.itemName, required this.unit, required this.rate, required this.qty});
}
