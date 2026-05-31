import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import '../data/database/database_helper.dart';
import '../data/models/models.dart';

// ============================================================
// IQBAL TRADERS — Business Logic Provider (Clean, Null-Safe)
// ============================================================

class BusinessProvider extends ChangeNotifier {
  final _db = DatabaseHelper();

  String shopName        = 'IQBAL TRADERS';
  double cashInHand      = 0.0;
  List<CashLedgerEntry>  cashLedger     = [];
  List<Customer>         customers      = [];
  List<Supplier>         suppliers      = [];
  List<UdharPerson>      udharPersons   = [];
  List<StockItem>        stockItems     = [];
  List<Sale>             sales          = [];
  List<Purchase>         purchases      = [];
  List<Expense>          expenses       = [];
  List<CashInOutEntry>   cashInOutList  = [];
  List<StockAdjustment>  stockAdj       = [];
  List<Partner>          partners       = [];
  List<UndoAction>       undoStack      = [];
  bool  isLoading   = true;
  String? errorMsg;

  // ── Init ────────────────────────────────────────────────────
  Future<void> initialize() async {
    isLoading = true;
    notifyListeners();
    try { await _reload(); } catch (e) { errorMsg = e.toString(); }
    isLoading = false;
    notifyListeners();
  }

  Future<void> _reload() async {
    shopName     = await _db.getSetting('shopName', defaultValue: 'IQBAL TRADERS');
    cashInHand   = await _db.getCashInHand();
    cashLedger   = await _db.getCashLedger();
    customers    = await _db.getAllCustomers();
    suppliers    = await _db.getAllSuppliers();
    udharPersons = await _db.getAllUdharPersons();
    stockItems   = await _db.getAllStockItems();
    sales        = await _db.getAllSales();
    purchases    = await _db.getAllPurchases();
    expenses     = await _db.getAllExpenses();
    cashInOutList = await _db.getAllCashInOut();
    stockAdj     = await _db.getAllStockAdjustments();
    partners     = await _db.getAllPartners();
  }

  Future<void> reload() async { await _reload(); notifyListeners(); }

  // ── Settings ────────────────────────────────────────────────
  Future<void> saveShopName(String n) async {
    await _db.setSetting('shopName', n); shopName = n; notifyListeners();
  }
  Future<bool> verifyPassword(String p) async =>
      (await _db.getSetting('password', defaultValue: '1234')) == p;
  Future<void> changePassword(String p) => _db.setSetting('password', p);
  Future<void> setOpeningBalance(double amount) async {
    cashInHand = amount;
    await _db.setCashInHand(amount);
    await _addCashLedger(amount, 'ابتدائی بیلنس', _today());
    notifyListeners();
  }

  // ── WAC ─────────────────────────────────────────────────────
  double getWac(int itemId) {
    try { return stockItems.firstWhere((i) => i.id == itemId).purchaseRate; }
    catch (_) { return 0; }
  }

  double _newWac(int itemId, double newQty, double newRate) {
    try {
      final item = stockItems.firstWhere((i) => i.id == itemId, orElse: ()=>StockItem(id:0,name:'',category:'',purchaseRate:0,quantity:0,alertLimit:0,purchaseHistory:[],createdAt:''));
      final total = item.quantity * item.purchaseRate + newQty * newRate;
      final qty   = item.quantity + newQty;
      return qty > 0 ? total / qty : newRate;
    } catch (_) { return newRate; }
  }

  // ── Profit ──────────────────────────────────────────────────
  double get totalGrossProfit => sales.fold(0.0, (s, sale) =>
      s + sale.items.fold(0.0, (ss, i) =>
          ss + i.total - (i.costRate > 0 ? i.costRate : getWac(i.itemId)) * i.qty));

  double get totalExpenses    => expenses.fold(0.0, (s, e) => s + e.amount);
  double get totalAdjLoss     => stockAdj.where((a) => a.adjType=='loss').fold(0.0,(s,a)=>s+a.amount);
  double get totalAdjGain     => stockAdj.where((a) => a.adjType=='gain').fold(0.0,(s,a)=>s+a.amount);
  double get totalCustDisc    => customers.expand((c)=>c.transactions).where((t)=>t.type=='ڈسکاؤنٹ').fold(0.0,(s,t)=>s+t.amount.abs());
  double get totalSuppDisc    => suppliers.expand((s)=>s.transactions).where((t)=>t.type=='ڈسکاؤنٹ').fold(0.0,(s,t)=>s+t.amount.abs());
  double get totalCustTax     => customers.expand((c)=>c.transactions).where((t)=>t.type=='ٹیکس').fold(0.0,(s,t)=>s+t.amount.abs());
  double get netProfit        => totalGrossProfit - totalExpenses - totalAdjLoss + totalAdjGain - totalCustDisc + totalSuppDisc + totalCustTax;

  double get totalStockValue  => stockItems.fold(0.0, (s,i)=>s+(i.quantity*i.purchaseRate));
  double get totalReceivables => customers.fold(0.0,(s,c)=>s+(c.balance>0?c.balance:0));
  double get totalPayables    => suppliers.fold(0.0,(s,x)=>s+(x.balance>0?x.balance:0));
  int    get lowStockCount    => stockItems.where((i)=>i.isLowStock).length;

  String _today() => DateTime.now().toIso8601String().split('T')[0];

  // Today
  List<Sale>         get todaySales       => sales.where((s)=>s.date==_today()).toList();
  List<Purchase>     get todayPurchases   => purchases.where((p)=>p.date==_today()).toList();
  List<Expense>      get todayExpList     => expenses.where((e)=>e.date==_today()).toList();
  List<CashInOutEntry> get todayCashList  => cashInOutList.where((c)=>c.date==_today()).toList();
  double get todaySalesTotal    => todaySales.fold(0.0,(s,x)=>s+x.total);
  double get todayCashReceived  => todaySales.fold(0.0,(s,x)=>s+x.cashReceived);
  double get todayPurchTotal    => todayPurchases.fold(0.0,(s,x)=>s+x.total);
  double get todayCashPaid      => todayPurchases.fold(0.0,(s,x)=>s+x.cashPaid);
  double get todayExpTotal      => todayExpList.fold(0.0,(s,x)=>s+x.amount);
  double get todayGrossProfit   => todaySales.fold(0.0,(s,sale)=>
      s+sale.items.fold(0.0,(ss,i)=>ss+i.total-(i.costRate>0?i.costRate:getWac(i.itemId))*i.qty));

  double getMonthlyProfit(int m, int y) {
    double p=0,ex=0;
    for (final s in sales) { final d=DateTime.tryParse(s.date); if(d!=null&&d.month==m&&d.year==y){ for(final i in s.items){p+=i.total-(i.costRate>0?i.costRate:getWac(i.itemId))*i.qty;}}}
    for (final e in expenses){final d=DateTime.tryParse(e.date);if(d!=null&&d.month==m&&d.year==y)ex+=e.amount;}
    return p-ex;
  }

  double calcItemProfit(int itemId) {
    double p=0;
    for(final s in sales){for(final i in s.items.where((x)=>x.itemId==itemId)){p+=i.total-(i.costRate>0?i.costRate:getWac(itemId))*i.qty;}}
    return p;
  }

  // ── Cash Ledger ─────────────────────────────────────────────
  Future<void> _addCashLedger(double change, String type, String date, {String note=''}) async {
    cashInHand += change;
    await _db.setCashInHand(cashInHand);
    final entry = CashLedgerEntry(id:0, date:date, type:type, amount:change, balance:cashInHand, note:note);
    await _db.insertCashLedger(entry);
    cashLedger = await _db.getCashLedger();
  }

  // ── Customers ───────────────────────────────────────────────
  Future<void> addCustomer(Customer c) async {
    final id = await _db.insertCustomer(c);
    customers.add(Customer(id:id,name:c.name,phone:c.phone,address:c.address,balance:0,transactions:[],createdAt:c.createdAt));
    undoStack.add(UndoAction(type:'add_customer',data:{'id':id}));
    notifyListeners();
  }
  Future<void> updateCustomer(Customer c) async {
    await _db.updateCustomer(c);
    final i = customers.indexWhere((x)=>x.id==c.id);
    if (i!=-1) customers[i]=c;
    notifyListeners();
  }
  Future<void> deleteCustomer(int id) async {
    await _db.deleteCustomer(id);
    customers.removeWhere((c)=>c.id==id);
    notifyListeners();
  }
  Future<void> receiveCustomerPayment(int cid, double amount, String date, String note) async {
    final c = customers.firstWhere((x)=>x.id==cid, orElse: ()=>Customer(id:0,name:'',phone:'',address:'',balance:0,transactions:[],createdAt:''));
    final ts = DateTime.now().millisecondsSinceEpoch;
    c.balance -= amount;
    await _db.updateCustomer(c);
    final t = AppTransaction(date:date,type:'وصولی',amount:-amount,note:note,timestamp:ts);
    await _db.insertCustomerTx(cid, t);
    c.transactions.add(t);
    await _addCashLedger(amount,'کسٹمر وصولی',date,note:note);
    undoStack.add(UndoAction(type:'cust_receipt',data:{'cid':cid,'amount':amount,'ts':ts}));
    notifyListeners();
  }
  Future<void> addCustomerDiscount(int cid, double amount, String date, String note) async {
    final c = customers.firstWhere((x)=>x.id==cid, orElse: ()=>Customer(id:0,name:'',phone:'',address:'',balance:0,transactions:[],createdAt:''));
    final ts = DateTime.now().millisecondsSinceEpoch;
    c.balance -= amount;
    await _db.updateCustomer(c);
    final t = AppTransaction(date:date,type:'ڈسکاؤنٹ',amount:-amount,note:note,timestamp:ts);
    await _db.insertCustomerTx(cid, t);
    c.transactions.add(t);
    undoStack.add(UndoAction(type:'cust_disc',data:{'cid':cid,'amount':amount,'ts':ts}));
    notifyListeners();
  }
  Future<void> addCustomerTax(int cid, double amount, String date, String note) async {
    final c = customers.firstWhere((x)=>x.id==cid, orElse: ()=>Customer(id:0,name:'',phone:'',address:'',balance:0,transactions:[],createdAt:''));
    final ts = DateTime.now().millisecondsSinceEpoch;
    c.balance += amount;
    await _db.updateCustomer(c);
    final t = AppTransaction(date:date,type:'ٹیکس',amount:amount,note:note,timestamp:ts);
    await _db.insertCustomerTx(cid, t);
    c.transactions.add(t);
    undoStack.add(UndoAction(type:'cust_tax',data:{'cid':cid,'amount':amount,'ts':ts}));
    notifyListeners();
  }

  // ── Suppliers ───────────────────────────────────────────────
  Future<void> addSupplier(Supplier s) async {
    final id = await _db.insertSupplier(s);
    suppliers.add(Supplier(id:id,name:s.name,phone:s.phone,address:s.address,balance:0,transactions:[],createdAt:s.createdAt));
    undoStack.add(UndoAction(type:'add_supplier',data:{'id':id}));
    notifyListeners();
  }
  Future<void> updateSupplier(Supplier s) async {
    await _db.updateSupplier(s);
    final i = suppliers.indexWhere((x)=>x.id==s.id);
    if (i!=-1) suppliers[i]=s;
    notifyListeners();
  }
  Future<void> deleteSupplier(int id) async {
    await _db.deleteSupplier(id);
    suppliers.removeWhere((s)=>s.id==id);
    notifyListeners();
  }
  Future<void> paySupplier(int sid, double amount, String date, String note) async {
    final s = suppliers.firstWhere((x)=>x.id==sid, orElse: ()=>Supplier(id:0,name:'',phone:'',address:'',balance:0,transactions:[],createdAt:''));
    final ts = DateTime.now().millisecondsSinceEpoch;
    s.balance -= amount;
    await _db.updateSupplier(s);
    final t = AppTransaction(date:date,type:'ادائیگی',amount:-amount,note:note,timestamp:ts);
    await _db.insertSupplierTx(sid, t);
    s.transactions.add(t);
    await _addCashLedger(-amount,'سپلائر ادائیگی',date,note:note);
    undoStack.add(UndoAction(type:'supp_pay',data:{'sid':sid,'amount':amount,'ts':ts}));
    notifyListeners();
  }
  Future<void> addSupplierDiscount(int sid, double amount, String date, String note) async {
    final s = suppliers.firstWhere((x)=>x.id==sid, orElse: ()=>Supplier(id:0,name:'',phone:'',address:'',balance:0,transactions:[],createdAt:''));
    final ts = DateTime.now().millisecondsSinceEpoch;
    s.balance -= amount;
    await _db.updateSupplier(s);
    final t = AppTransaction(date:date,type:'ڈسکاؤنٹ',amount:-amount,note:note,timestamp:ts);
    await _db.insertSupplierTx(sid, t);
    s.transactions.add(t);
    undoStack.add(UndoAction(type:'supp_disc',data:{'sid':sid,'amount':amount,'ts':ts}));
    notifyListeners();
  }

  // ── Udhar ───────────────────────────────────────────────────
  Future<void> addUdharPerson(UdharPerson u) async {
    final id = await _db.insertUdharPerson(u);
    udharPersons.add(UdharPerson(id:id,name:u.name,phone:u.phone,address:u.address,balance:0,transactions:[],createdAt:u.createdAt));
    notifyListeners();
  }
  Future<void> updateUdharPerson(UdharPerson u) async {
    await _db.updateUdharPerson(u);
    final i = udharPersons.indexWhere((x)=>x.id==u.id);
    if (i!=-1) udharPersons[i]=u;
    notifyListeners();
  }
  Future<void> deleteUdharPerson(int id) async {
    await _db.deleteUdharPerson(id);
    udharPersons.removeWhere((u)=>u.id==id);
    notifyListeners();
  }
  Future<void> giveUdhar(int uid, double amount, String date, String note) async {
    final u = udharPersons.firstWhere((x)=>x.id==uid, orElse: ()=>UdharPerson(id:0,name:'',phone:'',address:'',balance:0,transactions:[],createdAt:''));
    final ts = DateTime.now().millisecondsSinceEpoch;
    u.balance += amount;
    await _db.updateUdharPerson(u);
    final t = AppTransaction(date:date,type:'ادھار دیا',amount:amount,note:note,timestamp:ts);
    await _db.insertUdharTx(uid, t);
    u.transactions.add(t);
    await _addCashLedger(-amount,'ادھار دیا',date,note:note);
    undoStack.add(UndoAction(type:'udhar_give',data:{'uid':uid,'amount':amount,'ts':ts}));
    notifyListeners();
  }
  Future<void> takeUdhar(int uid, double amount, String date, String note) async {
    final u = udharPersons.firstWhere((x)=>x.id==uid, orElse: ()=>UdharPerson(id:0,name:'',phone:'',address:'',balance:0,transactions:[],createdAt:''));
    final ts = DateTime.now().millisecondsSinceEpoch;
    u.balance -= amount;
    await _db.updateUdharPerson(u);
    final t = AppTransaction(date:date,type:'ادھار لیا',amount:-amount,note:note,timestamp:ts);
    await _db.insertUdharTx(uid, t);
    u.transactions.add(t);
    await _addCashLedger(amount,'ادھار لیا',date,note:note);
    undoStack.add(UndoAction(type:'udhar_take',data:{'uid':uid,'amount':amount,'ts':ts}));
    notifyListeners();
  }
  Future<void> returnUdhar(int uid, double amount, bool wasGiven, String date, String note) async {
    final u = udharPersons.firstWhere((x)=>x.id==uid, orElse: ()=>UdharPerson(id:0,name:'',phone:'',address:'',balance:0,transactions:[],createdAt:''));
    final ts = DateTime.now().millisecondsSinceEpoch;
    if (wasGiven) { u.balance -= amount; await _addCashLedger(amount,'ادھار واپسی',date,note:note); }
    else           { u.balance += amount; await _addCashLedger(-amount,'ادھار واپسی',date,note:note); }
    await _db.updateUdharPerson(u);
    final t = AppTransaction(date:date,type:'واپسی',amount:wasGiven?-amount:amount,note:note,timestamp:ts);
    await _db.insertUdharTx(uid, t);
    u.transactions.add(t);
    notifyListeners();
  }

  // ── Stock ───────────────────────────────────────────────────
  Future<void> addStockItem(StockItem item) async {
    final id = await _db.insertStockItem(item);
    stockItems.add(item.copyWith()..id == id);
    final newItem = StockItem(id:id,name:item.name,category:item.category,purchaseRate:item.purchaseRate,quantity:item.quantity,alertLimit:item.alertLimit,lastSupplierId:item.lastSupplierId,purchaseHistory:[],createdAt:item.createdAt,unit:item.unit);
    stockItems.removeWhere((x)=>x.id==0);
    stockItems.add(newItem);
    stockItems.sort((a,b)=>a.name.compareTo(b.name));
    undoStack.add(UndoAction(type:'add_stock',data:{'id':id}));
    notifyListeners();
  }
  Future<void> updateStockItem(StockItem item) async {
    await _db.updateStockItem(item);
    final i = stockItems.indexWhere((x)=>x.id==item.id);
    if (i!=-1) stockItems[i]=item;
    notifyListeners();
  }
  Future<void> deleteStockItem(int id) async {
    await _db.deleteStockItem(id);
    stockItems.removeWhere((i)=>i.id==id);
    notifyListeners();
  }
  Future<void> saveStockAdj({required int itemId, required String adjType,
      required double qty, required double rate, required String date, String note=''}) async {
    final item = stockItems.firstWhere((i)=>i.id==itemId, orElse:()=>StockItem(id:0,name:'',category:'',purchaseRate:0,quantity:0,alertLimit:0,purchaseHistory:[],createdAt:''));
    if (adjType=='loss' && qty > item.quantity) {
      throw Exception('وزن کمی $qty ${item.unit} اسٹاک (${item.quantity}) سے زیادہ نہیں ہو سکتی!');
    }
    final amount = qty * rate;
    final ts = DateTime.now().millisecondsSinceEpoch;
    final adj = StockAdjustment(id:0,itemId:itemId,itemName:item.name,adjType:adjType,qty:qty,rate:rate,amount:amount,unit:item.unit,date:date,note:note.isEmpty?(adjType=='loss'?'وزن کمی':'وزن اضافہ'):note,timestamp:ts);
    final id = await _db.insertStockAdjustment(adj);
    stockAdj.insert(0, StockAdjustment(id:id,itemId:itemId,itemName:item.name,adjType:adjType,qty:qty,rate:rate,amount:amount,unit:item.unit,date:date,note:adj.note,timestamp:ts));
    if (adjType=='loss') item.quantity -= qty;
    else item.quantity += qty;
    await _db.updateStockItem(item);
    undoStack.add(UndoAction(type:'stock_adj',data:{'adjId':id,'itemId':itemId,'adjType':adjType,'qty':qty}));
    notifyListeners();
  }

  // ── Sale ────────────────────────────────────────────────────
  Future<int> addSale({required int customerId, required List<SaleItem> items,
      required double discount, required double fee,
      required double cashReceived, required String date, String note=''}) async {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final subTotal = items.fold(0.0,(s,i)=>s+i.total);
    final total    = subTotal - discount + fee;
    final credit   = total - cashReceived;
    final sale = Sale(id:0,customerId:customerId,items:items,total:total,discount:discount,fee:fee,cashReceived:cashReceived,creditAmount:credit,date:date,timestamp:ts,note:note);
    final saleId = await _db.insertSale(sale);
    // stock reduce
    for (final i in items) {
      final item = stockItems.firstWhere((x)=>x.id==i.itemId, orElse:()=>StockItem(id:0,name:'',category:'',purchaseRate:0,quantity:0,alertLimit:0,purchaseHistory:[],createdAt:''));
      item.quantity -= i.qty;
      await _db.updateStockItem(item);
    }
    // customer balance
    final c = customers.firstWhere((x)=>x.id==customerId, orElse: ()=>Customer(id:0,name:'',phone:'',address:'',balance:0,transactions:[],createdAt:''));
    c.balance += credit;
    await _db.updateCustomer(c);
    // customer tx
    final txType = cashReceived<=0?'فروخت (ادھار)':credit<=0?'فروخت (نقد)':'فروخت (جزوی)';
    final ct = AppTransaction(date:date,type:txType,amount:credit,note:note,timestamp:ts,saleId:saleId);
    await _db.insertCustomerTx(customerId, ct);
    c.transactions.add(ct);
    if (cashReceived > 0) {
      await _addCashLedger(cashReceived,'فروخت وصولی',date,note:note);
    }
    final finalSale = Sale(id:saleId,customerId:customerId,items:items,total:total,discount:discount,fee:fee,cashReceived:cashReceived,creditAmount:credit,date:date,timestamp:ts,note:note);
    sales.insert(0, finalSale);
    undoStack.add(UndoAction(type:'sale',data:{'saleId':saleId,'customerId':customerId,'total':total,'cashReceived':cashReceived,'credit':credit,'items':items.map((i)=>i.toMap()).toList()}));
    notifyListeners();
    return saleId;
  }

  Future<void> deleteSale(int saleId) async {
    final sale = sales.firstWhere((s)=>s.id==saleId, orElse: ()=>Sale(id:0,customerId:0,items:[],total:0,discount:0,fee:0,cashReceived:0,creditAmount:0,date:'',timestamp:0));
    for (final i in sale.items) {
      final item = stockItems.firstWhere((x)=>x.id==i.itemId, orElse:()=>StockItem(id:0,name:'',category:'',purchaseRate:0,quantity:0,alertLimit:0,purchaseHistory:[],createdAt:''));
      if (item.id != 0) { item.quantity += i.qty; await _db.updateStockItem(item); }
    }
    final c = customers.firstWhere((x)=>x.id==sale.customerId, orElse:()=>Customer(id:0,name:'',phone:'',address:'',balance:0,transactions:[],createdAt:''));
    if (c.id != 0) {
      c.balance -= sale.creditAmount;
      await _db.updateCustomer(c);
      await _db.deleteCustomerTxBySaleId(c.id, saleId);
      c.transactions.removeWhere((t)=>t.saleId==saleId);
    }
    if (sale.cashReceived > 0) await _addCashLedger(-sale.cashReceived,'فروخت حذف',sale.date);
    await _db.deleteSale(saleId);
    sales.removeWhere((s)=>s.id==saleId);
    notifyListeners();
  }

  // ── Purchase ────────────────────────────────────────────────
  Future<int> addPurchase({required int supplierId, required List<PurchaseItem> items,
      required double discount, required double fee,
      required double cashPaid, required String date, String note=''}) async {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final subTotal = items.fold(0.0,(s,i)=>s+i.total);
    final total    = subTotal - discount + fee;
    final credit   = total - cashPaid;
    final p = Purchase(id:0,supplierId:supplierId,items:items,total:total,discount:discount,fee:fee,cashPaid:cashPaid,creditAmount:credit,date:date,timestamp:ts,note:note);
    final pId = await _db.insertPurchase(p);
    // stock add + WAC
    for (final i in items) {
      final item = stockItems.firstWhere((x)=>x.id==i.itemId, orElse:()=>StockItem(id:0,name:'',category:'',purchaseRate:0,quantity:0,alertLimit:0,purchaseHistory:[],createdAt:''));
      final newWac = _newWac(i.itemId, i.qty, i.rate);
      item.quantity     += i.qty;
      item.purchaseRate  = newWac;
      item.lastSupplierId = supplierId;
      await _db.updateStockItem(item);
      final ph = PurchaseHistory(supplierId:supplierId,rate:i.rate,quantity:i.qty,date:date,purchaseId:pId,timestamp:ts);
      await _db.insertPurchaseHistory(i.itemId, ph);
      item.purchaseHistory.add(ph);
    }
    // supplier balance
    final s = suppliers.firstWhere((x)=>x.id==supplierId, orElse: ()=>Supplier(id:0,name:'',phone:'',address:'',balance:0,transactions:[],createdAt:''));
    s.balance += credit;
    await _db.updateSupplier(s);
    final txType = cashPaid<=0?'خریداری (بقایا)':credit<=0?'خریداری (نقد)':'خریداری (جزوی)';
    final st = AppTransaction(date:date,type:txType,amount:credit,note:note,timestamp:ts,purchaseId:pId);
    await _db.insertSupplierTx(supplierId, st);
    s.transactions.add(st);
    if (cashPaid > 0) await _addCashLedger(-cashPaid,'خریداری ادائیگی',date,note:note);
    purchases.insert(0, Purchase(id:pId,supplierId:supplierId,items:items,total:total,discount:discount,fee:fee,cashPaid:cashPaid,creditAmount:credit,date:date,timestamp:ts,note:note));
    undoStack.add(UndoAction(type:'purchase',data:{'pId':pId,'supplierId':supplierId,'total':total,'cashPaid':cashPaid,'credit':credit}));
    notifyListeners();
    return pId;
  }

  Future<void> deletePurchase(int pId) async {
    final p = purchases.firstWhere((x)=>x.id==pId, orElse: ()=>Purchase(id:0,supplierId:0,items:[],total:0,discount:0,fee:0,cashPaid:0,creditAmount:0,date:'',timestamp:0));
    for (final i in p.items) {
      final item = stockItems.firstWhere((x)=>x.id==i.itemId, orElse:()=>StockItem(id:0,name:'',category:'',purchaseRate:0,quantity:0,alertLimit:0,purchaseHistory:[],createdAt:''));
      if (item.id != 0) {
        item.quantity -= i.qty;
        await _db.updateStockItem(item);
        await _db.deleteLastPurchaseHistory(i.itemId);
        if (item.purchaseHistory.isNotEmpty) item.purchaseHistory.removeLast();
      }
    }
    final s = suppliers.firstWhere((x)=>x.id==p.supplierId, orElse:()=>Supplier(id:0,name:'',phone:'',address:'',balance:0,transactions:[],createdAt:''));
    if (s.id != 0) {
      s.balance -= p.creditAmount;
      await _db.updateSupplier(s);
      await _db.deleteSupplierTxByPurchaseId(s.id, pId);
      s.transactions.removeWhere((t)=>t.purchaseId==pId);
    }
    if (p.cashPaid > 0) await _addCashLedger(p.cashPaid,'خریداری حذف',p.date);
    await _db.deletePurchase(pId);
    purchases.removeWhere((x)=>x.id==pId);
    notifyListeners();
  }

  // ── Expenses ────────────────────────────────────────────────
  Future<void> addExpense({required String category, required double amount,
      required String date, String note='', int? linkedSupplierId}) async {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final e = Expense(id:0,category:category,amount:amount,note:note,date:date,timestamp:ts,linkedSupplierId:linkedSupplierId);
    final id = await _db.insertExpense(e);
    expenses.insert(0, Expense(id:id,category:category,amount:amount,note:note,date:date,timestamp:ts,linkedSupplierId:linkedSupplierId));
    await _addCashLedger(-amount,'خرچہ: $category',date,note:note);
    undoStack.add(UndoAction(type:'expense',data:{'id':id,'amount':amount}));
    notifyListeners();
  }
  Future<void> deleteExpense(int id) async {
    final e = expenses.firstWhere((x)=>x.id==id, orElse: ()=>Expense(id:0,category:'',amount:0,date:'',timestamp:0));
    await _db.deleteExpense(id);
    await _addCashLedger(e.amount,'خرچہ حذف',e.date);
    expenses.removeWhere((x)=>x.id==id);
    notifyListeners();
  }

  // ── Cash In/Out ─────────────────────────────────────────────
  Future<void> addCashIn(double amount, String date, String note) async {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final entry = CashInOutEntry(id:0,type:'کیش ان',amount:amount,note:note,date:date,timestamp:ts);
    final id = await _db.insertCashInOut(entry);
    cashInOutList.insert(0, CashInOutEntry(id:id,type:'کیش ان',amount:amount,note:note,date:date,timestamp:ts));
    await _addCashLedger(amount,'کیش ان',date,note:note);
    undoStack.add(UndoAction(type:'cash_in',data:{'id':id,'amount':amount}));
    notifyListeners();
  }
  Future<void> addCashOut(double amount, String date, String note) async {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final entry = CashInOutEntry(id:0,type:'کیش آؤٹ',amount:-amount,note:note,date:date,timestamp:ts);
    final id = await _db.insertCashInOut(entry);
    cashInOutList.insert(0, CashInOutEntry(id:id,type:'کیش آؤٹ',amount:-amount,note:note,date:date,timestamp:ts));
    await _addCashLedger(-amount,'کیش آؤٹ',date,note:note);
    undoStack.add(UndoAction(type:'cash_out',data:{'id':id,'amount':amount}));
    notifyListeners();
  }
  Future<void> deleteCashEntry(int id) async {
    final e = cashInOutList.firstWhere((x)=>x.id==id, orElse: ()=>CashInOutEntry(id:0,type:'',amount:0,date:'',timestamp:0));
    await _db.deleteCashInOut(id);
    await _addCashLedger(-e.amount,'کیش انٹری حذف',e.date);
    cashInOutList.removeWhere((x)=>x.id==id);
    notifyListeners();
  }

  // ── Partners ────────────────────────────────────────────────
  Future<void> addPartner(Partner p) async {
    final id = await _db.insertPartner(p);
    partners.add(Partner(id:id,name:p.name,sharePercent:p.sharePercent,totalWithdrawal:0,withdrawals:[]));
    notifyListeners();
  }
  Future<void> updatePartner(Partner p) async {
    await _db.updatePartner(p);
    final i = partners.indexWhere((x)=>x.id==p.id);
    if (i!=-1) partners[i]=p;
    notifyListeners();
  }
  Future<void> deletePartner(int id) async {
    await _db.deletePartner(id);
    partners.removeWhere((p)=>p.id==id);
    notifyListeners();
  }
  Future<void> partnerWithdrawal(int pid, double amount, String note, String date) async {
    final p = partners.firstWhere((x)=>x.id==pid, orElse: ()=>Partner(id:0,name:'',sharePercent:0,totalWithdrawal:0,withdrawals:[]));
    final ts = DateTime.now().millisecondsSinceEpoch;
    p.totalWithdrawal += amount;
    await _db.updatePartner(p);
    await _db.insertPartnerWithdrawal(pid, amount, note, date, ts);
    p.withdrawals.insert(0, {'amount':amount,'note':note,'date':date,'timestamp':ts});
    await _addCashLedger(-amount,'پارٹنر نکاسی: ${p.name}',date);
    notifyListeners();
  }
  double getPartnerShare(int pid) {
    try {
      final p = partners.firstWhere((x)=>x.id==pid, orElse: ()=>Partner(id:0,name:'',sharePercent:0,totalWithdrawal:0,withdrawals:[]));
      return netProfit * (p.sharePercent / 100);
    } catch (_) { return 0; }
  }

  // ── Undo ────────────────────────────────────────────────────
  Future<bool> undo() async {
    if (undoStack.isEmpty) return false;
    final action = undoStack.removeLast();
    try {
      switch (action.type) {
        case 'sale':     await deleteSale(action.data['saleId'] as int); undoStack.removeLast(); break;
        case 'purchase': await deletePurchase(action.data['pId'] as int); undoStack.removeLast(); break;
        case 'expense':  await deleteExpense(action.data['id'] as int); undoStack.removeLast(); break;
        case 'cash_in':  await deleteCashEntry(action.data['id'] as int); undoStack.removeLast(); break;
        case 'cash_out': await deleteCashEntry(action.data['id'] as int); undoStack.removeLast(); break;
        case 'cust_receipt':
          final c = customers.firstWhere((x)=>x.id==action.data['cid'], orElse:()=>Customer(id:0,name:'',phone:'',address:'',balance:0,transactions:[],createdAt:''));
          c.balance += (action.data['amount'] as num).toDouble();
          await _db.updateCustomer(c);
          await _db.deleteLastCustomerTx(c.id);
          c.transactions.removeLast();
          await _addCashLedger(-(action.data['amount'] as num).toDouble(),'undo وصولی',_today());
          break;
        case 'cust_disc':
          final c = customers.firstWhere((x)=>x.id==action.data['cid'], orElse:()=>Customer(id:0,name:'',phone:'',address:'',balance:0,transactions:[],createdAt:''));
          c.balance += (action.data['amount'] as num).toDouble();
          await _db.updateCustomer(c);
          await _db.deleteLastCustomerTx(c.id);
          c.transactions.removeLast();
          break;
        case 'cust_tax':
          final c = customers.firstWhere((x)=>x.id==action.data['cid'], orElse:()=>Customer(id:0,name:'',phone:'',address:'',balance:0,transactions:[],createdAt:''));
          c.balance -= (action.data['amount'] as num).toDouble();
          await _db.updateCustomer(c);
          await _db.deleteLastCustomerTx(c.id);
          c.transactions.removeLast();
          break;
        case 'supp_pay':
          final s = suppliers.firstWhere((x)=>x.id==action.data['sid'], orElse:()=>Supplier(id:0,name:'',phone:'',address:'',balance:0,transactions:[],createdAt:''));
          s.balance += (action.data['amount'] as num).toDouble();
          await _db.updateSupplier(s);
          await _db.deleteLastSupplierTx(s.id);
          s.transactions.removeLast();
          await _addCashLedger((action.data['amount'] as num).toDouble(),'undo ادائیگی',_today());
          break;
        case 'supp_disc':
          final s = suppliers.firstWhere((x)=>x.id==action.data['sid'], orElse:()=>Supplier(id:0,name:'',phone:'',address:'',balance:0,transactions:[],createdAt:''));
          s.balance += (action.data['amount'] as num).toDouble();
          await _db.updateSupplier(s);
          await _db.deleteLastSupplierTx(s.id);
          s.transactions.removeLast();
          break;
        case 'udhar_give':
          final u = udharPersons.firstWhere((x)=>x.id==action.data['uid'], orElse:()=>UdharPerson(id:0,name:'',phone:'',address:'',balance:0,transactions:[],createdAt:''));
          u.balance -= (action.data['amount'] as num).toDouble();
          await _db.updateUdharPerson(u);
          await _db.deleteLastUdharTx(u.id);
          u.transactions.removeLast();
          await _addCashLedger((action.data['amount'] as num).toDouble(),'undo ادھار',_today());
          break;
        case 'udhar_take':
          final u = udharPersons.firstWhere((x)=>x.id==action.data['uid'], orElse:()=>UdharPerson(id:0,name:'',phone:'',address:'',balance:0,transactions:[],createdAt:''));
          u.balance += (action.data['amount'] as num).toDouble();
          await _db.updateUdharPerson(u);
          await _db.deleteLastUdharTx(u.id);
          u.transactions.removeLast();
          await _addCashLedger(-(action.data['amount'] as num).toDouble(),'undo ادھار',_today());
          break;
        case 'add_customer': await deleteCustomer(action.data['id'] as int); undoStack.removeLast(); break;
        case 'add_supplier': await deleteSupplier(action.data['id'] as int); undoStack.removeLast(); break;
        case 'add_stock':    await deleteStockItem(action.data['id'] as int); undoStack.removeLast(); break;
        case 'stock_adj':
          await _db.deleteStockAdjustment(action.data['adjId'] as int);
          final item = stockItems.firstWhere((i)=>i.id==action.data['itemId'], orElse:()=>StockItem(id:0,name:'',category:'',purchaseRate:0,quantity:0,alertLimit:0,purchaseHistory:[],createdAt:''));
          final qty = (action.data['qty'] as num).toDouble();
          if (action.data['adjType']=='loss') item.quantity += qty;
          else item.quantity -= qty;
          await _db.updateStockItem(item);
          stockAdj.removeWhere((a)=>a.id==action.data['adjId']);
          break;
      }
      notifyListeners();
      return true;
    } catch (_) { return false; }
  }

  // ── Backup ──────────────────────────────────────────────────
  Future<String> exportBackup() async {
    final data = await _db.exportAll();
    final json = jsonEncode(data);
    final dir  = await getApplicationDocumentsDirectory();
    final now  = DateTime.now();
    final fn   = 'iqbal_backup_${now.year}${now.month.toString().padLeft(2,'0')}${now.day.toString().padLeft(2,'0')}.json';
    final file = File('${dir.path}/$fn');
    await file.writeAsString(json);
    return file.path;
  }
  Future<bool> importBackup() async {
    final res = await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['json']);
    if (res==null||res.files.isEmpty) return false;
    final path = res.files.first.path;
    if (path==null) return false;
    final json = await File(path).readAsString();
    await _db.importAll(jsonDecode(json) as Map<String, dynamic>);
    await _reload();
    notifyListeners();
    return true;
  }
  Future<void> clearTransactions() async {
    await _db.clearTransactions(); await _reload(); notifyListeners();
  }
  Future<void> fullReset() async {
    await _db.fullReset(); await _reload(); notifyListeners();
  }

  // ── Filters ─────────────────────────────────────────────────
  List<Sale>     getSalesByRange(String from, String to) => sales.where((s)=>s.date>=from&&s.date<=to).toList();
  List<Purchase> getPurchByRange(String from, String to) => purchases.where((p)=>p.date>=from&&p.date<=to).toList();
  List<Expense>  getExpByRange(String from, String to)   => expenses.where((e)=>e.date>=from&&e.date<=to).toList();

  // ── Lookups ─────────────────────────────────────────────────
  StockItem?   getStock(int id) => stockItems.cast<StockItem?>().firstWhere((i)=>i?.id==id, orElse:()=>null);
  Customer?    getCust(int id) => customers.cast<Customer?>().firstWhere((c)=>c?.id==id, orElse:()=>null);
  Supplier?    getSupp(int id) => suppliers.cast<Supplier?>().firstWhere((s)=>s?.id==id, orElse:()=>null);
}
