import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/business_provider.dart';
import '../../../app/theme.dart';
import '../../../widgets/common_widgets.dart';
import '../../../data/models/models.dart';

// ============================================================
// نئی فروخت اسکرین — مکمل بزنس لاجک
// ============================================================

class AddSaleScreen extends StatefulWidget {
  const AddSaleScreen({super.key});
  @override
  State<AddSaleScreen> createState() => _AddSaleScreenState();
}

class _AddSaleScreenState extends State<AddSaleScreen> {
  // کسٹمر
  Customer? _selectedCustomer;

  // آئٹمز
  List<_SaleItemEntry> _items = [];

  // پیمنٹ
  final _discountCtrl = TextEditingController(text: '0');
  final _feeCtrl = TextEditingController(text: '0');
  final _cashCtrl = TextEditingController(text: '0');
  final _noteCtrl = TextEditingController();
  final _dateCtrl = TextEditingController(
      text: DateTime.now().toIso8601String().split('T')[0]);

  bool _isProcessing = false;

  @override
  void dispose() {
    _discountCtrl.dispose();
    _feeCtrl.dispose();
    _cashCtrl.dispose();
    _noteCtrl.dispose();
    _dateCtrl.dispose();
    super.dispose();
  }

  // ============================================================
  // کیلکولیشنز
  // ============================================================
  double get _subTotal =>
      _items.fold(0.0, (s, i) => s + (i.qty * i.rate));

  double get _discount =>
      double.tryParse(_discountCtrl.text) ?? 0;

  double get _fee => double.tryParse(_feeCtrl.text) ?? 0;

  double get _total => _subTotal - _discount + _fee;

  double get _cashReceived =>
      double.tryParse(_cashCtrl.text) ?? 0;

  double get _creditAmount => _total - _cashReceived;

  // ============================================================
  // آئٹم شامل
  // ============================================================
  void _addItem(StockItem item) {
    final existing = _items.indexWhere((i) => i.itemId == item.id);
    setState(() {
      if (existing != -1) {
        _items[existing].qty += 1;
      } else {
        _items.add(_SaleItemEntry(
          itemId: item.id,
          itemName: item.name,
          unit: item.unit,
          availableQty: item.quantity,
          rate: item.purchaseRate,
          qty: 1,
          costRate: item.purchaseRate,
        ));
      }
    });
  }

  // ============================================================
  // فروخت محفوظ
  // ============================================================
  Future<void> _saveSale() async {
    if (_selectedCustomer == null) {
      showSnackBar(context, '❌ کسٹمر منتخب کریں!', isError: true);
      return;
    }
    if (_items.isEmpty) {
      showSnackBar(context, '❌ کم از کم ایک آئٹم شامل کریں!', isError: true);
      return;
    }

    // مقدار جانچ
    for (final item in _items) {
      if (item.qty <= 0) {
        showSnackBar(context, '❌ ${item.itemName} کی مقدار درست کریں!', isError: true);
        return;
      }
      if (item.rate <= 0) {
        showSnackBar(context, '❌ ${item.itemName} کا ریٹ درست کریں!', isError: true);
        return;
      }
      if (item.qty > item.availableQty) {
        showSnackBar(context, '❌ ${item.itemName}: صرف ${item.availableQty} ${item.unit} موجود ہے!', isError: true);
        return;
      }
    }

    if (_cashReceived < 0) {
      showSnackBar(context, '❌ نقد رقم منفی نہیں ہو سکتی!', isError: true);
      return;
    }

    setState(() => _isProcessing = true);
    try {
      final bp = context.read<BusinessProvider>();
      final saleItems = _items
          .map((i) => SaleItem(
                itemId: i.itemId,
                qty: i.qty,
                rate: i.rate,
                total: i.qty * i.rate,
                costRate: i.costRate,
              ))
          .toList();

      final saleId = await bp.addSale(
        customerId: _selectedCustomer!.id,
        items: saleItems,
        discount: _discount,
        fee: _fee,
        cashReceived: _cashReceived > _total ? _total : _cashReceived,
        date: _dateCtrl.text,
        note: _noteCtrl.text.trim().isNotEmpty ? _noteCtrl.text.trim() : null,
      );

      if (mounted) {
        _showReceiptDialog(context, bp, saleId);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) showSnackBar(context, '❌ خرابی: $e', isError: true);
    }
    setState(() => _isProcessing = false);
  }

  // ============================================================
  // رسید ڈائیلاگ
  // ============================================================
  void _showReceiptDialog(
      BuildContext context, BusinessProvider bp, int saleId) async {
    final sale = bp.sales.firstWhere((s) => s.id == saleId,
        orElse: () => bp.sales.first);

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('✅ فروخت مکمل!',
            style: TextStyle(color: AppTheme.success, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _receiptRow('کسٹمر:', _selectedCustomer?.name ?? ''),
            _receiptRow('کل رقم:', 'Rs. ${_total.toStringAsFixed(2)}'),
            if (_discount > 0) _receiptRow('ڈسکاؤنٹ:', 'Rs. ${_discount.toStringAsFixed(2)}'),
            if (_fee > 0) _receiptRow('اضافی چارج:', 'Rs. ${_fee.toStringAsFixed(2)}'),
            _receiptRow('نقد وصول:', 'Rs. ${_cashReceived.toStringAsFixed(2)}'),
            if (_creditAmount > 0)
              _receiptRow('بقایا:', 'Rs. ${_creditAmount.toStringAsFixed(2)}',
                  color: AppTheme.danger),
            if (_creditAmount < 0)
              _receiptRow('واپس کریں:', 'Rs. ${_creditAmount.abs().toStringAsFixed(2)}',
                  color: AppTheme.success),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('✓ بند کریں'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              // پرنٹ فیچر
            },
            icon: const Icon(Icons.print, size: 16),
            label: const Text('🖨️ پرنٹ'),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.info),
          ),
        ],
      ),
    );
  }

  Widget _receiptRow(String label, String value, {Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(value,
                style: TextStyle(color: color ?? AppTheme.textPrimary, fontWeight: FontWeight.bold)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Consumer<BusinessProvider>(builder: (context, bp, _) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('🛒 نئی فروخت'),
          backgroundColor: AppTheme.success,
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ============ کسٹمر ============
                  _sectionCard(
                    '👤 کسٹمر منتخب کریں',
                    AppTheme.primary,
                    Column(
                      children: [
                        DropdownButtonFormField<Customer>(
                          value: _selectedCustomer,
                          items: bp.customers
                              .map((c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(
                                      '${c.name}${c.balance > 0 ? ' (بقایا: ${c.balance.toStringAsFixed(0)})' : ''}',
                                      style: TextStyle(
                                          color: c.balance > 0 ? AppTheme.danger : null),
                                    ),
                                  ))
                              .toList(),
                          onChanged: (c) => setState(() => _selectedCustomer = c),
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            hintText: 'کسٹمر منتخب کریں',
                          ),
                        ),
                        if (_selectedCustomer != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                                color: AppTheme.info.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(8)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('بقایا بیلنس:', style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text(
                                  'Rs. ${_selectedCustomer!.balance.toStringAsFixed(2)}',
                                  style: TextStyle(
                                      color: _selectedCustomer!.balance > 0 ? AppTheme.danger : AppTheme.success,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ============ آئٹمز ============
                  _sectionCard(
                    '📦 آئٹمز شامل کریں',
                    AppTheme.info,
                    Column(
                      children: [
                        // آئٹم سرچ
                        _ItemSearchWidget(
                          stockItems: bp.stockItems,
                          onItemSelected: _addItem,
                        ),
                        const SizedBox(height: 10),
                        if (_items.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Text('کوئی آئٹم شامل نہیں',
                                style: TextStyle(color: Colors.grey)),
                          )
                        else
                          ..._items.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final item = entry.value;
                            return _itemRow(idx, item, bp);
                          }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ============ پیمنٹ ============
                  _sectionCard(
                    '💰 پیمنٹ تفصیل',
                    AppTheme.success,
                    Column(
                      children: [
                        // سب ٹوٹل
                        _summaryRow('سب ٹوٹل:', 'Rs. ${_subTotal.toStringAsFixed(2)}'),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('🏷️ ڈسکاؤنٹ (Rs.)',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  const SizedBox(height: 4),
                                  TextFormField(
                                    controller: _discountCtrl,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    textAlign: TextAlign.right,
                                    onChanged: (_) => setState(() {}),
                                    decoration: InputDecoration(
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                      isDense: true,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('➕ اضافی چارج (Rs.)',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  const SizedBox(height: 4),
                                  TextFormField(
                                    controller: _feeCtrl,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    textAlign: TextAlign.right,
                                    onChanged: (_) => setState(() {}),
                                    decoration: InputDecoration(
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                      isDense: true,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _summaryRow('کل رقم:', 'Rs. ${_total.toStringAsFixed(2)}', bold: true, large: true),
                        const SizedBox(height: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('💵 نقد وصول شدہ (Rs.)',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _cashCtrl,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    textAlign: TextAlign.right,
                                    onChanged: (_) => setState(() {}),
                                    decoration: InputDecoration(
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                      isDense: true,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () {
                                    _cashCtrl.text = _total.toStringAsFixed(2);
                                    setState(() {});
                                  },
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.success.withOpacity(0.2),
                                      foregroundColor: AppTheme.success,
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
                                  child: const Text('مکمل', style: TextStyle(fontSize: 12)),
                                ),
                                const SizedBox(width: 6),
                                ElevatedButton(
                                  onPressed: () {
                                    _cashCtrl.text = '0';
                                    setState(() {});
                                  },
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.danger.withOpacity(0.1),
                                      foregroundColor: AppTheme.danger,
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
                                  child: const Text('ادھار', style: TextStyle(fontSize: 12)),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _creditAmount > 0
                                ? AppTheme.danger.withOpacity(0.08)
                                : _creditAmount < 0
                                    ? AppTheme.success.withOpacity(0.08)
                                    : AppTheme.success.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: _creditAmount > 0
                                    ? AppTheme.danger.withOpacity(0.3)
                                    : AppTheme.success.withOpacity(0.3)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _creditAmount > 0 ? '⏳ بقایا (ادھار):' : _creditAmount < 0 ? '↩️ واپس کریں:' : '✅ مکمل ادائیگی',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _creditAmount > 0 ? AppTheme.danger : AppTheme.success),
                              ),
                              Text(
                                'Rs. ${_creditAmount.abs().toStringAsFixed(2)}',
                                style: TextStyle(
                                    color: _creditAmount > 0 ? AppTheme.danger : AppTheme.success,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('📅 تاریخ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  const SizedBox(height: 4),
                                  TextFormField(
                                    controller: _dateCtrl,
                                    readOnly: true,
                                    onTap: () async {
                                      final d = await showDatePicker(
                                        context: context,
                                        initialDate: DateTime.now(),
                                        firstDate: DateTime(2000),
                                        lastDate: DateTime(2100),
                                      );
                                      if (d != null) {
                                        _dateCtrl.text = d.toIso8601String().split('T')[0];
                                      }
                                    },
                                    decoration: InputDecoration(
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                      isDense: true,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                      suffixIcon: const Icon(Icons.calendar_today, size: 18),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('📝 نوٹ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  const SizedBox(height: 4),
                                  TextFormField(
                                    controller: _noteCtrl,
                                    textAlign: TextAlign.right,
                                    decoration: InputDecoration(
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                      isDense: true,
                                      hintText: 'اختیاری',
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 90),
                ],
              ),
            ),
            if (_isProcessing) const LoadingOverlay(),
          ],
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.all(14),
          color: Colors.white,
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.success.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      const Text('کل رقم', style: TextStyle(fontSize: 11)),
                      Text('Rs. ${_total.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.success, fontSize: 16)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : _saveSale,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.success,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isProcessing
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('✅ فروخت مکمل کریں', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _sectionCard(String title, Color color, Widget child) => Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color)),
              const SizedBox(height: 12),
              child,
            ],
          ),
        ),
      );

  Widget _summaryRow(String label, String value, {bool bold = false, bool large = false}) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.w900 : FontWeight.normal,
                  fontSize: large ? 18 : 14,
                  color: large ? AppTheme.primary : null)),
        ],
      );

  Widget _itemRow(int idx, _SaleItemEntry item, BusinessProvider bp) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: AppTheme.lightBg,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(item.itemName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ),
                Text('دستیاب: ${item.availableQty} ${item.unit}',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppTheme.danger, size: 18),
                  onPressed: () => setState(() => _items.removeAt(idx)),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(child: _miniInput('مقدار (${item.unit})', item.qty.toString(), (v) {
                  setState(() => _items[idx].qty = double.tryParse(v) ?? 0);
                })),
                const SizedBox(width: 10),
                Expanded(child: _miniInput('ریٹ (Rs.)', item.rate.toStringAsFixed(2), (v) {
                  setState(() => _items[idx].rate = double.tryParse(v) ?? 0);
                })),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('کل', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6)),
                        child: Text(
                          'Rs. ${(item.qty * item.rate).toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.primary, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (item.qty > item.availableQty) ...[
              const SizedBox(height: 4),
              Text('⚠️ اسٹاک کم ہے! صرف ${item.availableQty} ${item.unit} دستیاب',
                  style: const TextStyle(color: AppTheme.danger, fontSize: 11)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _miniInput(String label, String initial, ValueChanged<String> onChange) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
        const SizedBox(height: 3),
        TextFormField(
          initialValue: initial,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textAlign: TextAlign.right,
          onChanged: onChange,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          ),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ],
    );
  }
}

// آئٹم سرچ ویجٹ
class _ItemSearchWidget extends StatefulWidget {
  final List<StockItem> stockItems;
  final ValueChanged<StockItem> onItemSelected;

  const _ItemSearchWidget({required this.stockItems, required this.onItemSelected});

  @override
  State<_ItemSearchWidget> createState() => _ItemSearchWidgetState();
}

class _ItemSearchWidgetState extends State<_ItemSearchWidget> {
  final _ctrl = TextEditingController();
  List<StockItem> _results = [];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _search(String q) {
    if (q.isEmpty) {
      setState(() => _results = []);
      return;
    }
    setState(() {
      _results = widget.stockItems
          .where((i) =>
              i.name.toLowerCase().contains(q.toLowerCase()) ||
              i.category.toLowerCase().contains(q.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: _ctrl,
          textAlign: TextAlign.right,
          onChanged: _search,
          decoration: InputDecoration(
            hintText: '🔍 آئٹم تلاش کریں...',
            prefixIcon: const Icon(Icons.search, color: AppTheme.info),
            suffixIcon: _ctrl.text.isNotEmpty
                ? IconButton(icon: const Icon(Icons.clear), onPressed: () {
                    _ctrl.clear(); _search('');
                  }) : null,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            isDense: true,
          ),
        ),
        if (_results.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            constraints: const BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.cardBorder),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _results.length,
              itemBuilder: (ctx, i) {
                final item = _results[i];
                return ListTile(
                  dense: true,
                  title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${item.quantity} ${item.unit} | Rs. ${item.purchaseRate.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 11)),
                  trailing: item.isLowStock
                      ? const StatusBadge(label: '⚠️ کم', color: AppTheme.danger)
                      : null,
                  onTap: () {
                    widget.onItemSelected(item);
                    _ctrl.clear();
                    _search('');
                  },
                );
              },
            ),
          ),
        ],
        if (_results.isEmpty && _ctrl.text.isEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: widget.stockItems.take(8).map((item) => GestureDetector(
              onTap: () => widget.onItemSelected(item),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: item.isLowStock ? AppTheme.danger.withOpacity(0.1) : AppTheme.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: (item.isLowStock ? AppTheme.danger : AppTheme.info).withOpacity(0.3)),
                ),
                child: Text('${item.name} (${item.quantity})',
                    style: TextStyle(fontSize: 12, color: item.isLowStock ? AppTheme.danger : AppTheme.info)),
              ),
            )).toList(),
          ),
        ],
      ],
    );
  }
}

class _SaleItemEntry {
  final int itemId;
  final String itemName;
  final String unit;
  final double availableQty;
  double rate;
  double qty;
  final double costRate;

  _SaleItemEntry({
    required this.itemId,
    required this.itemName,
    required this.unit,
    required this.availableQty,
    required this.rate,
    required this.qty,
    required this.costRate,
  });
}

