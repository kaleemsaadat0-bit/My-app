import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/business_provider.dart';
import '../../../app/theme.dart';
import '../../../widgets/common_widgets.dart';
import '../../../data/models/models.dart';

// ============================================================
// اسٹاک مینجمنٹ اسکرین
// ============================================================

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});
  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _searchCtrl = TextEditingController();
  String _search = '';
  String _sortBy = 'name';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  List<StockItem> _applyFilters(List<StockItem> all, {bool lowOnly = false}) {
    var items = all.where((i) {
      if (_search.isNotEmpty) {
        return i.name.toLowerCase().contains(_search.toLowerCase()) ||
            i.category.toLowerCase().contains(_search.toLowerCase());
      }
      return true;
    }).toList();
    if (lowOnly) items = items.where((i) => i.isLowStock).toList();
    items.sort((a, b) {
      switch (_sortBy) {
        case 'qty':  return b.quantity.compareTo(a.quantity);
        case 'value': return (b.quantity * b.purchaseRate).compareTo(a.quantity * a.purchaseRate);
        default:     return a.name.compareTo(b.name);
      }
    });
    return items;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BusinessProvider>(builder: (context, bp, _) {
      final allItems = bp.stockItems;
      final lowItems = allItems.where((i) => i.isLowStock).toList();

      return Scaffold(
        appBar: AppBar(
          title: const Text('📦 اسٹاک مینجمنٹ'),
          backgroundColor: AppTheme.info,
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.sort, color: Colors.white),
              onSelected: (v) => setState(() => _sortBy = v),
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'name', child: Text('نام کے مطابق')),
                const PopupMenuItem(value: 'qty', child: Text('مقدار کے مطابق')),
                const PopupMenuItem(value: 'value', child: Text('مالیت کے مطابق')),
              ],
            ),
            IconButton(icon: const Icon(Icons.add), onPressed: () => _showAddStockDialog(context, bp)),
          ],
          bottom: TabBar(
            controller: _tabs,
            onTap: (_) => setState(() {}),
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            tabs: [
              Tab(text: 'تمام (${allItems.length})'),
              Tab(text: '⚠️ کم (${lowItems.length})'),
              Tab(text: '⚖️ ایڈجسٹمنٹ'),
            ],
          ),
        ),
        body: Column(
          children: [
            // سمری
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              color: AppTheme.info,
              child: Row(
                children: [
                  Expanded(child: _chip('کل آئٹمز', '${allItems.length}', Colors.white)),
                  Expanded(child: _chip('کم اسٹاک', '${lowItems.length}', Colors.orange.shade200)),
                  Expanded(child: _chip('کل مالیت', 'Rs. ${bp.totalStockValue.toStringAsFixed(0)}', Colors.green.shade200)),
                ],
              ),
            ),
            if (_tabs.index != 2) ...[
              Padding(
                padding: const EdgeInsets.all(12),
                child: AppSearchBox(
                  controller: _searchCtrl,
                  hint: '🔍 آئٹم یا کیٹیگری تلاش کریں',
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
            ],
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _buildItemList(context, bp, _applyFilters(allItems)),
                  _buildItemList(context, bp, _applyFilters(allItems, lowOnly: true)),
                  _buildAdjustmentTab(context, bp),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: _tabs.index != 2
            ? FloatingActionButton(
                onPressed: () => _showAddStockDialog(context, bp),
                backgroundColor: AppTheme.info,
                child: const Icon(Icons.add, color: Colors.white),
              )
            : null,
      );
    });
  }

  Widget _chip(String label, String value, Color color) => Column(children: [
    Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
    Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10)),
  ]);

  Widget _buildItemList(BuildContext context, BusinessProvider bp, List<StockItem> items) {
    if (items.isEmpty) {
      return EmptyState(
        message: 'کوئی آئٹم نہیں ملا',
        icon: Icons.inventory_2_outlined,
        buttonLabel: '➕ آئٹم شامل کریں',
        onButtonPress: () => _showAddStockDialog(context, bp),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      itemCount: items.length,
      itemBuilder: (ctx, i) => _stockCard(ctx, bp, items[i]),
    );
  }

  Widget _stockCard(BuildContext context, BusinessProvider bp, StockItem item) {
    final profit = bp.calcItemProfit(item.id);
    final value = item.quantity * item.purchaseRate;
    final lastSupplier = item.lastSupplierId != null ? bp.getSupp(item.lastSupplierId!) : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: item.isLowStock ? AppTheme.danger.withOpacity(0.1) : AppTheme.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.inventory_2, color: item.isLowStock ? AppTheme.danger : AppTheme.info),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(width: 6),
                          if (item.isLowStock) const StatusBadge(label: '⚠️ کم', color: AppTheme.danger),
                        ],
                      ),
                      if (item.category.isNotEmpty)
                        Text('📂 ${item.category}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      if (lastSupplier != null)
                        Text('🚚 ${lastSupplier.name}', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${item.quantity} ${item.unit}',
                        style: TextStyle(
                            fontWeight: FontWeight.w900, fontSize: 18,
                            color: item.isLowStock ? AppTheme.danger : AppTheme.info)),
                    Text('Rs. ${value.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // اسٹیٹس بار
            Row(
              children: [
                _infoTag('ریٹ', 'Rs. ${item.purchaseRate.toStringAsFixed(2)}', AppTheme.primary),
                const SizedBox(width: 8),
                _infoTag('الرٹ', '${item.alertLimit} ${item.unit}', AppTheme.warning),
                const SizedBox(width: 8),
                _infoTag('منافع', 'Rs. ${profit.toStringAsFixed(0)}', AppTheme.success),
              ],
            ),
            const SizedBox(height: 10),

            // خریداری تاریخچہ
            if (item.purchaseHistory.isNotEmpty) ...[
              ExpansionTile(
                title: Text('📜 خریداری تاریخچہ (${item.purchaseHistory.length})',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                children: item.purchaseHistory.reversed.take(5).map((ph) {
                  final supplier = bp.getSupp(ph.supplierId);
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: AppTheme.cardBorder.withOpacity(0.3)))),
                    child: Row(
                      children: [
                        Expanded(child: Text('${ph.date} — ${supplier?.name ?? '?'}',
                            style: const TextStyle(fontSize: 11))),
                        Text('${ph.quantity} ${item.unit} @ Rs. ${ph.rate.toStringAsFixed(2)}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],

            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showAdjDialog(context, bp, item),
                    icon: const Icon(Icons.tune, size: 14),
                    label: const Text('⚖️ ایڈجسٹ', style: TextStyle(fontSize: 12)),
                    style: OutlinedButton.styleFrom(foregroundColor: AppTheme.purple, side: const BorderSide(color: AppTheme.purple)),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.edit, color: AppTheme.orange),
                  onPressed: () => _showEditDialog(context, bp, item),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppTheme.danger),
                  onPressed: () => _deleteItem(context, bp, item),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoTag(String label, String value, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
    child: Column(
      children: [
        Text(label, style: TextStyle(fontSize: 9, color: color)),
        Text(value, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
      ],
    ),
  );

  // وزن ایڈجسٹمنٹ ٹیب
  Widget _buildAdjustmentTab(BuildContext context, BusinessProvider bp) {
    final adjs = bp.stockAdj;
    final totalLoss = adjs.where((a) => a.adjType == 'loss').fold(0.0, (s, a) => s + a.amount);
    final totalGain = adjs.where((a) => a.adjType == 'gain').fold(0.0, (s, a) => s + a.amount);

    return Column(
      children: [
        // سمری
        Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppTheme.purple, Color(0xFF9c27b0)]),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(child: Column(children: [
                const Text('کل نقصان', style: TextStyle(color: Colors.white70, fontSize: 12)),
                Text('Rs. ${totalLoss.toStringAsFixed(0)}', style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold)),
              ])),
              Expanded(child: Column(children: [
                const Text('کل فائدہ', style: TextStyle(color: Colors.white70, fontSize: 12)),
                Text('Rs. ${totalGain.toStringAsFixed(0)}', style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
              ])),
              ElevatedButton(
                onPressed: () => _showNewAdjDialog(context, bp),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppTheme.purple),
                child: const Text('➕ نئی'),
              ),
            ],
          ),
        ),
        Expanded(
          child: adjs.isEmpty
              ? const EmptyState(message: 'کوئی ایڈجسٹمنٹ نہیں', icon: Icons.tune_outlined)
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: adjs.length,
                  itemBuilder: (ctx, i) {
                    final a = adjs[i];
                    final isLoss = a.adjType == 'loss';
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: (isLoss ? AppTheme.danger : AppTheme.success).withOpacity(0.1),
                          child: Icon(isLoss ? Icons.trending_down : Icons.trending_up,
                              color: isLoss ? AppTheme.danger : AppTheme.success),
                        ),
                        title: Text('${a.itemName} — ${isLoss ? 'نقصان' : 'فائدہ'}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        subtitle: Text('${a.qty} ${a.unit} × Rs. ${a.rate.toStringAsFixed(2)}\n${a.date}${a.note != null ? ' | ${a.note}' : ''}',
                            style: const TextStyle(fontSize: 11)),
                        trailing: Text('Rs. ${a.amount.toStringAsFixed(0)}',
                            style: TextStyle(color: isLoss ? AppTheme.danger : AppTheme.success, fontWeight: FontWeight.bold)),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // آئٹم شامل
  void _showAddStockDialog(BuildContext context, BusinessProvider bp) {
    final nameCtrl = TextEditingController();
    final catCtrl = TextEditingController();
    final rateCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '0');
    final alertCtrl = TextEditingController(text: '0');
    String selectedUnit = 'KG';
    final key = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSt) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Form(key: key, child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('📦 نیا آئٹم شامل کریں', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            AppFormField(label: '📛 نام', controller: nameCtrl, required: true),
            const SizedBox(height: 12),
            AppFormField(label: '📂 کیٹیگری', controller: catCtrl),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: AppFormField(label: '💰 خریداری ریٹ', controller: rateCtrl, required: true,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('یونٹ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: selectedUnit,
                  items: AppConstants.stockUnits.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                  onChanged: (v) => setSt(() => selectedUnit = v!),
                  decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)), isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
                ),
              ])),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: AppFormField(label: '📊 ابتدائی مقدار', controller: qtyCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true))),
              const SizedBox(width: 12),
              Expanded(child: AppFormField(label: '⚠️ الرٹ حد', controller: alertCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true))),
            ]),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: () async {
                if (!key.currentState!.validate()) return;
                await bp.addStockItem(StockItem(
                  id: 0, name: nameCtrl.text.trim(), category: catCtrl.text.trim(),
                  purchaseRate: double.tryParse(rateCtrl.text) ?? 0,
                  quantity: double.tryParse(qtyCtrl.text) ?? 0,
                  alertLimit: double.tryParse(alertCtrl.text) ?? 0,
                  purchaseHistory: [], createdAt: DateTime.now().toIso8601String(), unit: selectedUnit,
                ));
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) showSnackBar(context, '✅ آئٹم شامل!');
              },
              child: const Text('💾 محفوظ'),
            )),
            const SizedBox(height: 16),
          ]),
        )),
      )),
    );
  }

  void _showEditDialog(BuildContext context, BusinessProvider bp, StockItem item) {
    final nameCtrl = TextEditingController(text: item.name);
    final catCtrl = TextEditingController(text: item.category);
    final rateCtrl = TextEditingController(text: item.purchaseRate.toString());
    final alertCtrl = TextEditingController(text: item.alertLimit.toString());
    String selectedUnit = item.unit;
    final key = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSt) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Form(key: key, child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('✏️ ${item.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          AppFormField(label: '📛 نام', controller: nameCtrl, required: true),
          const SizedBox(height: 12),
          AppFormField(label: '📂 کیٹیگری', controller: catCtrl),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: AppFormField(label: '💰 ریٹ (WAC)', controller: rateCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true))),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('یونٹ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: selectedUnit,
                items: AppConstants.stockUnits.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                onChanged: (v) => setSt(() => selectedUnit = v!),
                decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)), isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
              ),
            ])),
          ]),
          const SizedBox(height: 12),
          AppFormField(label: '⚠️ الرٹ حد', controller: alertCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true)),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () async {
              if (!key.currentState!.validate()) return;
              await bp.updateStockItem(item.copyWith(
                name: nameCtrl.text.trim(), category: catCtrl.text.trim(),
                purchaseRate: double.tryParse(rateCtrl.text) ?? item.purchaseRate,
                alertLimit: double.tryParse(alertCtrl.text) ?? item.alertLimit, unit: selectedUnit,
              ));
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) showSnackBar(context, '✅ محفوظ!');
            },
            child: const Text('💾 محفوظ'),
          )),
          const SizedBox(height: 16),
        ])),
      )),
    );
  }

  void _showAdjDialog(BuildContext context, BusinessProvider bp, StockItem item) {
    String adjType = 'loss';
    final qtyCtrl = TextEditingController();
    final rateCtrl = TextEditingController(text: item.purchaseRate.toStringAsFixed(2));
    final noteCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: DateTime.now().toIso8601String().split('T')[0]);
    final key = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSt) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Form(key: key, child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('⚖️ ${item.name} — ایڈجسٹمنٹ', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppTheme.info.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Text('موجودہ: ${item.quantity} ${item.unit} | ریٹ: Rs. ${item.purchaseRate.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'loss', label: Text('⬇️ نقصان'), icon: Icon(Icons.trending_down)),
              ButtonSegment(value: 'gain', label: Text('⬆️ فائدہ'), icon: Icon(Icons.trending_up)),
            ],
            selected: {adjType},
            onSelectionChanged: (v) => setSt(() => adjType = v.first),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: AppFormField(label: 'مقدار (${item.unit})', controller: qtyCtrl, required: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true))),
            const SizedBox(width: 12),
            Expanded(child: AppFormField(label: 'ریٹ', controller: rateCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true))),
          ]),
          const SizedBox(height: 12),
          DatePickerField(label: '📅 تاریخ', controller: dateCtrl),
          const SizedBox(height: 12),
          AppFormField(label: '📝 وجہ', controller: noteCtrl),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () async {
              if (!key.currentState!.validate()) return;
              try {
                await bp.saveStockAdj(
                  itemId: item.id, adjType: adjType,
                  qty: double.parse(qtyCtrl.text),
                  rate: double.tryParse(rateCtrl.text) ?? item.purchaseRate,
                  date: dateCtrl.text, note: noteCtrl.text,
                );
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) showSnackBar(context, '✅ ایڈجسٹمنٹ محفوظ!');
              } catch (e) {
                if (mounted) showSnackBar(context, '❌ $e', isError: true);
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: adjType == 'loss' ? AppTheme.danger : AppTheme.success,
                foregroundColor: Colors.white),
            child: const Text('💾 محفوظ'),
          )),
          const SizedBox(height: 16),
        ])),
      )),
    );
  }

  void _showNewAdjDialog(BuildContext context, BusinessProvider bp) {
    if (bp.stockItems.isEmpty) {
      showSnackBar(context, '❌ پہلے آئٹم شامل کریں!', isError: true);
      return;
    }
    StockItem? selectedItem = bp.stockItems.first;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('آئٹم منتخب کریں'),
        content: DropdownButtonFormField<StockItem>(
          value: selectedItem,
          items: bp.stockItems.map((i) => DropdownMenuItem(value: i, child: Text('${i.name} (${i.quantity} ${i.unit})'))).toList(),
          onChanged: (v) => selectedItem = v,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('منسوخ')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (selectedItem != null) _showAdjDialog(context, bp, selectedItem!);
            },
            child: const Text('جاری رکھیں'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteItem(BuildContext context, BusinessProvider bp, StockItem item) async {
    final ok = await showConfirmDialog(context, '🗑️ ${item.name} حذف کریں؟', 'یہ آئٹم اور اس کا تمام تاریخچہ حذف ہو جائے گا!');
    if (ok) {
      await bp.deleteStockItem(item.id);
      if (mounted) showSnackBar(context, '✅ آئٹم حذف!');
    }
  }
}

class AppConstants {
  static const List<String> stockUnits = ['KG','Gram','Ton','Bag','Box','Carton','Piece','Liter','Meter','Yard','Dozen'];
}
