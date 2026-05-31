import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/models.dart';

// ============================================================
// IQBAL TRADERS — SQLite Database Helper (Clean, Null-Safe)
// ============================================================

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _db;
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Future<Database> get database async {
    _db ??= await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'iqbal_traders.db');
    return openDatabase(path, version: 1, onCreate: _create);
  }

  Future<void> _create(Database db, int v) async {
    final batch = db.batch();
    batch.execute('''CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT NOT NULL)''');
    batch.execute('''CREATE TABLE customers(
      id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL,
      phone TEXT DEFAULT '', address TEXT DEFAULT '',
      balance REAL DEFAULT 0, createdAt TEXT NOT NULL)''');
    batch.execute('''CREATE TABLE customer_transactions(
      id INTEGER PRIMARY KEY AUTOINCREMENT, customerId INTEGER NOT NULL,
      date TEXT NOT NULL, type TEXT NOT NULL, amount REAL NOT NULL,
      note TEXT DEFAULT '', timestamp INTEGER NOT NULL,
      saleId INTEGER, purchaseId INTEGER)''');
    batch.execute('''CREATE TABLE suppliers(
      id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL,
      phone TEXT DEFAULT '', address TEXT DEFAULT '',
      balance REAL DEFAULT 0, createdAt TEXT NOT NULL)''');
    batch.execute('''CREATE TABLE supplier_transactions(
      id INTEGER PRIMARY KEY AUTOINCREMENT, supplierId INTEGER NOT NULL,
      date TEXT NOT NULL, type TEXT NOT NULL, amount REAL NOT NULL,
      note TEXT DEFAULT '', timestamp INTEGER NOT NULL,
      saleId INTEGER, purchaseId INTEGER)''');
    batch.execute('''CREATE TABLE udhar(
      id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL,
      phone TEXT DEFAULT '', address TEXT DEFAULT '',
      balance REAL DEFAULT 0, createdAt TEXT NOT NULL)''');
    batch.execute('''CREATE TABLE udhar_transactions(
      id INTEGER PRIMARY KEY AUTOINCREMENT, udharId INTEGER NOT NULL,
      date TEXT NOT NULL, type TEXT NOT NULL, amount REAL NOT NULL,
      note TEXT DEFAULT '', timestamp INTEGER NOT NULL)''');
    batch.execute('''CREATE TABLE stock(
      id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL,
      category TEXT DEFAULT '', purchaseRate REAL DEFAULT 0,
      quantity REAL DEFAULT 0, alertLimit REAL DEFAULT 0,
      lastSupplierId INTEGER, createdAt TEXT NOT NULL, unit TEXT DEFAULT 'KG')''');
    batch.execute('''CREATE TABLE purchase_history(
      id INTEGER PRIMARY KEY AUTOINCREMENT, itemId INTEGER NOT NULL,
      supplierId INTEGER NOT NULL, rate REAL NOT NULL,
      quantity REAL NOT NULL, date TEXT NOT NULL,
      purchaseId INTEGER, timestamp INTEGER NOT NULL)''');
    batch.execute('''CREATE TABLE stock_adjustments(
      id INTEGER PRIMARY KEY AUTOINCREMENT, itemId INTEGER NOT NULL,
      itemName TEXT NOT NULL, adjType TEXT NOT NULL,
      qty REAL NOT NULL, rate REAL NOT NULL, amount REAL NOT NULL,
      unit TEXT DEFAULT 'KG', date TEXT NOT NULL,
      note TEXT DEFAULT '', timestamp INTEGER NOT NULL)''');
    batch.execute('''CREATE TABLE sales(
      id INTEGER PRIMARY KEY AUTOINCREMENT, customerId INTEGER NOT NULL,
      total REAL NOT NULL, discount REAL DEFAULT 0, fee REAL DEFAULT 0,
      cashReceived REAL DEFAULT 0, creditAmount REAL DEFAULT 0,
      date TEXT NOT NULL, timestamp INTEGER NOT NULL, note TEXT DEFAULT '')''');
    batch.execute('''CREATE TABLE sale_items(
      id INTEGER PRIMARY KEY AUTOINCREMENT, saleId INTEGER NOT NULL,
      itemId INTEGER NOT NULL, qty REAL NOT NULL, rate REAL NOT NULL,
      total REAL NOT NULL, costRate REAL NOT NULL)''');
    batch.execute('''CREATE TABLE purchases(
      id INTEGER PRIMARY KEY AUTOINCREMENT, supplierId INTEGER NOT NULL,
      total REAL NOT NULL, discount REAL DEFAULT 0, fee REAL DEFAULT 0,
      cashPaid REAL DEFAULT 0, creditAmount REAL DEFAULT 0,
      date TEXT NOT NULL, timestamp INTEGER NOT NULL, note TEXT DEFAULT '')''');
    batch.execute('''CREATE TABLE purchase_items(
      id INTEGER PRIMARY KEY AUTOINCREMENT, purchaseId INTEGER NOT NULL,
      itemId INTEGER NOT NULL, qty REAL NOT NULL, rate REAL NOT NULL,
      total REAL NOT NULL)''');
    batch.execute('''CREATE TABLE expenses(
      id INTEGER PRIMARY KEY AUTOINCREMENT, category TEXT NOT NULL,
      amount REAL NOT NULL, note TEXT DEFAULT '',
      date TEXT NOT NULL, timestamp INTEGER NOT NULL,
      linkedSupplierId INTEGER)''');
    batch.execute('''CREATE TABLE cash_in_out(
      id INTEGER PRIMARY KEY AUTOINCREMENT, type TEXT NOT NULL,
      amount REAL NOT NULL, note TEXT DEFAULT '',
      date TEXT NOT NULL, timestamp INTEGER NOT NULL)''');
    batch.execute('''CREATE TABLE cash_ledger(
      id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL,
      type TEXT NOT NULL, amount REAL NOT NULL,
      balance REAL NOT NULL, note TEXT DEFAULT '')''');
    batch.execute('''CREATE TABLE partners(
      id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL,
      sharePercent REAL NOT NULL, totalWithdrawal REAL DEFAULT 0)''');
    batch.execute('''CREATE TABLE partner_withdrawals(
      id INTEGER PRIMARY KEY AUTOINCREMENT, partnerId INTEGER NOT NULL,
      amount REAL NOT NULL, note TEXT DEFAULT '',
      date TEXT NOT NULL, timestamp INTEGER NOT NULL)''');
    await batch.commit(noResult: true);
    // defaults
    await db.insert('settings', {'key': 'shopName', 'value': 'IQBAL TRADERS'});
    await db.insert('settings', {'key': 'password', 'value': '1234'});
    await db.insert('settings', {'key': 'cashInHand', 'value': '0.0'});
  }

  // ── Settings ────────────────────────────────────────────────
  Future<String> getSetting(String key, {String defaultValue = ''}) async {
    final db = await database;
    final r = await db.query('settings', where: 'key=?', whereArgs: [key]);
    return r.isEmpty ? defaultValue : (r.first['value'] as String);
  }
  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert('settings', {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }
  Future<double> getCashInHand() async =>
      double.tryParse(await getSetting('cashInHand', defaultValue: '0.0')) ?? 0.0;
  Future<void> setCashInHand(double v) async => setSetting('cashInHand', v.toString());

  // ── Customers ───────────────────────────────────────────────
  Future<int> insertCustomer(Customer c) async {
    final db = await database;
    final m = c.toMap()..remove('id');
    return db.insert('customers', m);
  }
  Future<void> updateCustomer(Customer c) async {
    final db = await database;
    await db.update('customers', c.toMap(), where: 'id=?', whereArgs: [c.id]);
  }
  Future<void> deleteCustomer(int id) async {
    final db = await database;
    await db.delete('customers', where: 'id=?', whereArgs: [id]);
    await db.delete('customer_transactions', where: 'customerId=?', whereArgs: [id]);
  }
  Future<List<Customer>> getAllCustomers() async {
    final db = await database;
    final rows = await db.query('customers', orderBy: 'name ASC');
    final list = rows.map(Customer.fromMap).toList();
    for (final c in list) c.transactions = await getCustomerTx(c.id);
    return list;
  }
  Future<void> insertCustomerTx(int cid, AppTransaction t) async {
    final db = await database;
    await db.insert('customer_transactions', {
      'customerId': cid, 'date': t.date, 'type': t.type,
      'amount': t.amount, 'note': t.note, 'timestamp': t.timestamp,
      'saleId': t.saleId, 'purchaseId': t.purchaseId,
    });
  }
  Future<List<AppTransaction>> getCustomerTx(int cid) async {
    final db = await database;
    final rows = await db.query('customer_transactions',
        where: 'customerId=?', whereArgs: [cid], orderBy: 'timestamp ASC');
    return rows.map(AppTransaction.fromMap).toList();
  }
  Future<void> deleteCustomerTxBySaleId(int cid, int saleId) async {
    final db = await database;
    await db.delete('customer_transactions',
        where: 'customerId=? AND saleId=?', whereArgs: [cid, saleId]);
  }
  Future<void> deleteLastCustomerTx(int cid) async {
    final db = await database;
    final r = await db.query('customer_transactions',
        where: 'customerId=?', whereArgs: [cid],
        orderBy: 'timestamp DESC', limit: 1);
    if (r.isNotEmpty) {
      await db.delete('customer_transactions', where: 'id=?', whereArgs: [r.first['id']]);
    }
  }

  // ── Suppliers ───────────────────────────────────────────────
  Future<int> insertSupplier(Supplier s) async {
    final db = await database;
    final m = s.toMap()..remove('id');
    return db.insert('suppliers', m);
  }
  Future<void> updateSupplier(Supplier s) async {
    final db = await database;
    await db.update('suppliers', s.toMap(), where: 'id=?', whereArgs: [s.id]);
  }
  Future<void> deleteSupplier(int id) async {
    final db = await database;
    await db.delete('suppliers', where: 'id=?', whereArgs: [id]);
    await db.delete('supplier_transactions', where: 'supplierId=?', whereArgs: [id]);
  }
  Future<List<Supplier>> getAllSuppliers() async {
    final db = await database;
    final rows = await db.query('suppliers', orderBy: 'name ASC');
    final list = rows.map(Supplier.fromMap).toList();
    for (final s in list) s.transactions = await getSupplierTx(s.id);
    return list;
  }
  Future<void> insertSupplierTx(int sid, AppTransaction t) async {
    final db = await database;
    await db.insert('supplier_transactions', {
      'supplierId': sid, 'date': t.date, 'type': t.type,
      'amount': t.amount, 'note': t.note, 'timestamp': t.timestamp,
      'saleId': t.saleId, 'purchaseId': t.purchaseId,
    });
  }
  Future<List<AppTransaction>> getSupplierTx(int sid) async {
    final db = await database;
    final rows = await db.query('supplier_transactions',
        where: 'supplierId=?', whereArgs: [sid], orderBy: 'timestamp ASC');
    return rows.map(AppTransaction.fromMap).toList();
  }
  Future<void> deleteSupplierTxByPurchaseId(int sid, int pid) async {
    final db = await database;
    await db.delete('supplier_transactions',
        where: 'supplierId=? AND purchaseId=?', whereArgs: [sid, pid]);
  }
  Future<void> deleteLastSupplierTx(int sid) async {
    final db = await database;
    final r = await db.query('supplier_transactions',
        where: 'supplierId=?', whereArgs: [sid],
        orderBy: 'timestamp DESC', limit: 1);
    if (r.isNotEmpty) {
      await db.delete('supplier_transactions', where: 'id=?', whereArgs: [r.first['id']]);
    }
  }

  // ── Udhar ───────────────────────────────────────────────────
  Future<int> insertUdharPerson(UdharPerson u) async {
    final db = await database;
    final m = u.toMap()..remove('id');
    return db.insert('udhar', m);
  }
  Future<void> updateUdharPerson(UdharPerson u) async {
    final db = await database;
    await db.update('udhar', u.toMap(), where: 'id=?', whereArgs: [u.id]);
  }
  Future<void> deleteUdharPerson(int id) async {
    final db = await database;
    await db.delete('udhar', where: 'id=?', whereArgs: [id]);
    await db.delete('udhar_transactions', where: 'udharId=?', whereArgs: [id]);
  }
  Future<List<UdharPerson>> getAllUdharPersons() async {
    final db = await database;
    final rows = await db.query('udhar', orderBy: 'name ASC');
    final list = rows.map(UdharPerson.fromMap).toList();
    for (final u in list) u.transactions = await getUdharTx(u.id);
    return list;
  }
  Future<void> insertUdharTx(int uid, AppTransaction t) async {
    final db = await database;
    await db.insert('udhar_transactions', {
      'udharId': uid, 'date': t.date, 'type': t.type,
      'amount': t.amount, 'note': t.note, 'timestamp': t.timestamp,
    });
  }
  Future<List<AppTransaction>> getUdharTx(int uid) async {
    final db = await database;
    final rows = await db.query('udhar_transactions',
        where: 'udharId=?', whereArgs: [uid], orderBy: 'timestamp ASC');
    return rows.map(AppTransaction.fromMap).toList();
  }
  Future<void> deleteLastUdharTx(int uid) async {
    final db = await database;
    final r = await db.query('udhar_transactions',
        where: 'udharId=?', whereArgs: [uid],
        orderBy: 'timestamp DESC', limit: 1);
    if (r.isNotEmpty) {
      await db.delete('udhar_transactions', where: 'id=?', whereArgs: [r.first['id']]);
    }
  }

  // ── Stock ───────────────────────────────────────────────────
  Future<int> insertStockItem(StockItem item) async {
    final db = await database;
    final m = item.toMap()..remove('id');
    return db.insert('stock', m);
  }
  Future<void> updateStockItem(StockItem item) async {
    final db = await database;
    await db.update('stock', item.toMap(), where: 'id=?', whereArgs: [item.id]);
  }
  Future<void> deleteStockItem(int id) async {
    final db = await database;
    await db.delete('stock', where: 'id=?', whereArgs: [id]);
    await db.delete('purchase_history', where: 'itemId=?', whereArgs: [id]);
    await db.delete('stock_adjustments', where: 'itemId=?', whereArgs: [id]);
  }
  Future<List<StockItem>> getAllStockItems() async {
    final db = await database;
    final rows = await db.query('stock', orderBy: 'name ASC');
    final list = rows.map(StockItem.fromMap).toList();
    for (final i in list) i.purchaseHistory = await getPurchaseHistory(i.id);
    return list;
  }
  Future<void> insertPurchaseHistory(int itemId, PurchaseHistory ph) async {
    final db = await database;
    await db.insert('purchase_history', {
      'itemId': itemId, 'supplierId': ph.supplierId, 'rate': ph.rate,
      'quantity': ph.quantity, 'date': ph.date,
      'purchaseId': ph.purchaseId, 'timestamp': ph.timestamp,
    });
  }
  Future<List<PurchaseHistory>> getPurchaseHistory(int itemId) async {
    final db = await database;
    final rows = await db.query('purchase_history',
        where: 'itemId=?', whereArgs: [itemId], orderBy: 'timestamp ASC');
    return rows.map(PurchaseHistory.fromMap).toList();
  }
  Future<void> deleteLastPurchaseHistory(int itemId) async {
    final db = await database;
    final r = await db.query('purchase_history',
        where: 'itemId=?', whereArgs: [itemId],
        orderBy: 'timestamp DESC', limit: 1);
    if (r.isNotEmpty) {
      await db.delete('purchase_history', where: 'id=?', whereArgs: [r.first['id']]);
    }
  }
  Future<int> insertStockAdjustment(StockAdjustment adj) async {
    final db = await database;
    final m = adj.toMap()..remove('id');
    return db.insert('stock_adjustments', m);
  }
  Future<void> deleteStockAdjustment(int id) async {
    final db = await database;
    await db.delete('stock_adjustments', where: 'id=?', whereArgs: [id]);
  }
  Future<List<StockAdjustment>> getAllStockAdjustments() async {
    final db = await database;
    final rows = await db.query('stock_adjustments', orderBy: 'timestamp DESC');
    return rows.map(StockAdjustment.fromMap).toList();
  }

  // ── Sales ───────────────────────────────────────────────────
  Future<int> insertSale(Sale sale) async {
    final db = await database;
    return db.transaction((txn) async {
      final m = sale.toMap()..remove('id');
      final id = await txn.insert('sales', m);
      for (final item in sale.items) {
        await txn.insert('sale_items', {...item.toMap(), 'saleId': id});
      }
      return id;
    });
  }
  Future<void> deleteSale(int id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('sales', where: 'id=?', whereArgs: [id]);
      await txn.delete('sale_items', where: 'saleId=?', whereArgs: [id]);
    });
  }
  Future<List<Sale>> getAllSales() async {
    final db = await database;
    final rows = await db.query('sales', orderBy: 'timestamp DESC');
    final list = rows.map(Sale.fromMap).toList();
    for (final s in list) s.items = await _getSaleItems(db, s.id);
    return list;
  }
  Future<List<SaleItem>> _getSaleItems(Database db, int sid) async {
    final rows = await db.query('sale_items', where: 'saleId=?', whereArgs: [sid]);
    return rows.map(SaleItem.fromMap).toList();
  }

  // ── Purchases ───────────────────────────────────────────────
  Future<int> insertPurchase(Purchase p) async {
    final db = await database;
    return db.transaction((txn) async {
      final m = p.toMap()..remove('id');
      final id = await txn.insert('purchases', m);
      for (final item in p.items) {
        await txn.insert('purchase_items', {...item.toMap(), 'purchaseId': id});
      }
      return id;
    });
  }
  Future<void> deletePurchase(int id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('purchases', where: 'id=?', whereArgs: [id]);
      await txn.delete('purchase_items', where: 'purchaseId=?', whereArgs: [id]);
    });
  }
  Future<List<Purchase>> getAllPurchases() async {
    final db = await database;
    final rows = await db.query('purchases', orderBy: 'timestamp DESC');
    final list = rows.map(Purchase.fromMap).toList();
    for (final p in list) p.items = await _getPurchaseItems(db, p.id);
    return list;
  }
  Future<List<PurchaseItem>> _getPurchaseItems(Database db, int pid) async {
    final rows = await db.query('purchase_items', where: 'purchaseId=?', whereArgs: [pid]);
    return rows.map(PurchaseItem.fromMap).toList();
  }

  // ── Expenses ────────────────────────────────────────────────
  Future<int> insertExpense(Expense e) async {
    final db = await database;
    final m = e.toMap()..remove('id');
    return db.insert('expenses', m);
  }
  Future<void> updateExpense(Expense e) async {
    final db = await database;
    await db.update('expenses', e.toMap(), where: 'id=?', whereArgs: [e.id]);
  }
  Future<void> deleteExpense(int id) async {
    final db = await database;
    await db.delete('expenses', where: 'id=?', whereArgs: [id]);
  }
  Future<List<Expense>> getAllExpenses() async {
    final db = await database;
    final rows = await db.query('expenses', orderBy: 'timestamp DESC');
    return rows.map(Expense.fromMap).toList();
  }

  // ── Cash In/Out ─────────────────────────────────────────────
  Future<int> insertCashInOut(CashInOutEntry e) async {
    final db = await database;
    final m = e.toMap()..remove('id');
    return db.insert('cash_in_out', m);
  }
  Future<void> deleteCashInOut(int id) async {
    final db = await database;
    await db.delete('cash_in_out', where: 'id=?', whereArgs: [id]);
  }
  Future<List<CashInOutEntry>> getAllCashInOut() async {
    final db = await database;
    final rows = await db.query('cash_in_out', orderBy: 'timestamp DESC');
    return rows.map(CashInOutEntry.fromMap).toList();
  }
  Future<int> insertCashLedger(CashLedgerEntry e) async {
    final db = await database;
    final m = e.toMap()..remove('id');
    return db.insert('cash_ledger', m);
  }
  Future<void> deleteLastCashLedger() async {
    final db = await database;
    final r = await db.query('cash_ledger', orderBy: 'id DESC', limit: 1);
    if (r.isNotEmpty) {
      await db.delete('cash_ledger', where: 'id=?', whereArgs: [r.first['id']]);
    }
  }
  Future<List<CashLedgerEntry>> getCashLedger() async {
    final db = await database;
    final rows = await db.query('cash_ledger', orderBy: 'id DESC');
    return rows.map(CashLedgerEntry.fromMap).toList();
  }

  // ── Partners ────────────────────────────────────────────────
  Future<int> insertPartner(Partner p) async {
    final db = await database;
    final m = p.toMap()..remove('id');
    return db.insert('partners', m);
  }
  Future<void> updatePartner(Partner p) async {
    final db = await database;
    await db.update('partners', p.toMap(), where: 'id=?', whereArgs: [p.id]);
  }
  Future<void> deletePartner(int id) async {
    final db = await database;
    await db.delete('partners', where: 'id=?', whereArgs: [id]);
    await db.delete('partner_withdrawals', where: 'partnerId=?', whereArgs: [id]);
  }
  Future<List<Partner>> getAllPartners() async {
    final db = await database;
    final rows = await db.query('partners');
    final list = rows.map(Partner.fromMap).toList();
    for (final p in list) {
      final wRows = await db.query('partner_withdrawals',
          where: 'partnerId=?', whereArgs: [p.id], orderBy: 'timestamp DESC');
      p.withdrawals = wRows.map((r) => {
        'amount': r['amount'], 'note': r['note'],
        'date': r['date'], 'timestamp': r['timestamp'],
      }).toList();
    }
    return list;
  }
  Future<void> insertPartnerWithdrawal(
      int pid, double amount, String note, String date, int ts) async {
    final db = await database;
    await db.insert('partner_withdrawals', {
      'partnerId': pid, 'amount': amount,
      'note': note, 'date': date, 'timestamp': ts,
    });
  }

  // ── Backup / Restore ────────────────────────────────────────
  Future<Map<String, dynamic>> exportAll() async {
    return {
      'shopName': await getSetting('shopName', defaultValue: 'IQBAL TRADERS'),
      'password': await getSetting('password', defaultValue: '1234'),
      'cashInHand': {
        'currentBalance': await getCashInHand(),
        'ledger': (await getCashLedger()).map((h) => h.toMap()).toList(),
      },
      'customers':   (await getAllCustomers()).map((c) => {...c.toMap(), 'transactions': c.transactions.map((t) => t.toMap()).toList()}).toList(),
      'suppliers':   (await getAllSuppliers()).map((s) => {...s.toMap(), 'transactions': s.transactions.map((t) => t.toMap()).toList()}).toList(),
      'udhar':       (await getAllUdharPersons()).map((u) => {...u.toMap(), 'transactions': u.transactions.map((t) => t.toMap()).toList()}).toList(),
      'stock':       (await getAllStockItems()).map((i) => {...i.toMap(), 'purchaseHistory': i.purchaseHistory.map((h) => h.toMap()).toList()}).toList(),
      'sales':       (await getAllSales()).map((s) => {...s.toMap(), 'items': s.items.map((i) => i.toMap()).toList()}).toList(),
      'purchases':   (await getAllPurchases()).map((p) => {...p.toMap(), 'items': p.items.map((i) => i.toMap()).toList()}).toList(),
      'expenses':    (await getAllExpenses()).map((e) => e.toMap()).toList(),
      'cashInOut':   (await getAllCashInOut()).map((c) => c.toMap()).toList(),
      'stockAdj':    (await getAllStockAdjustments()).map((a) => a.toMap()).toList(),
      'partners':    (await getAllPartners()).map((p) => {...p.toMap(), 'withdrawals': p.withdrawals}).toList(),
      'exportedAt':  DateTime.now().toIso8601String(),
      'version':     '2.0',
    };
  }

  Future<void> importAll(Map<String, dynamic> data) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final t in [
        'customer_transactions','supplier_transactions','udhar_transactions',
        'purchase_history','stock_adjustments','sale_items','purchase_items',
        'cash_ledger','partner_withdrawals','customers','suppliers','udhar',
        'stock','sales','purchases','expenses','cash_in_out','partners',
      ]) { await txn.delete(t); }

      await txn.insert('settings', {'key':'shopName','value': data['shopName'] ?? 'IQBAL TRADERS'}, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.insert('settings', {'key':'password','value': data['password'] ?? '1234'}, conflictAlgorithm: ConflictAlgorithm.replace);
      final cash = (data['cashInHand']?['currentBalance'] as num?)?.toDouble() ?? 0.0;
      await txn.insert('settings', {'key':'cashInHand','value': cash.toString()}, conflictAlgorithm: ConflictAlgorithm.replace);

      for (final c in (data['customers'] as List? ?? [])) {
        final id = await txn.insert('customers', {'id':c['id'],'name':c['name']??'','phone':c['phone']??'','address':c['address']??'','balance':(c['balance'] as num?)?.toDouble()??0.0,'createdAt':c['createdAt']??''}, conflictAlgorithm: ConflictAlgorithm.replace);
        for (final t in (c['transactions'] as List? ?? [])) {
          await txn.insert('customer_transactions', {'customerId':id,'date':t['date']??'','type':t['type']??'','amount':(t['amount'] as num?)?.toDouble()??0.0,'note':t['note']??'','timestamp':t['timestamp']??0,'saleId':t['saleId'],'purchaseId':t['purchaseId']});
        }
      }
      for (final s in (data['suppliers'] as List? ?? [])) {
        final id = await txn.insert('suppliers', {'id':s['id'],'name':s['name']??'','phone':s['phone']??'','address':s['address']??'','balance':(s['balance'] as num?)?.toDouble()??0.0,'createdAt':s['createdAt']??''}, conflictAlgorithm: ConflictAlgorithm.replace);
        for (final t in (s['transactions'] as List? ?? [])) {
          await txn.insert('supplier_transactions', {'supplierId':id,'date':t['date']??'','type':t['type']??'','amount':(t['amount'] as num?)?.toDouble()??0.0,'note':t['note']??'','timestamp':t['timestamp']??0,'saleId':t['saleId'],'purchaseId':t['purchaseId']});
        }
      }
      for (final u in (data['udhar'] as List? ?? [])) {
        final id = await txn.insert('udhar', {'id':u['id'],'name':u['name']??'','phone':u['phone']??'','address':u['address']??'','balance':(u['balance'] as num?)?.toDouble()??0.0,'createdAt':u['createdAt']??''}, conflictAlgorithm: ConflictAlgorithm.replace);
        for (final t in (u['transactions'] as List? ?? [])) {
          await txn.insert('udhar_transactions', {'udharId':id,'date':t['date']??'','type':t['type']??'','amount':(t['amount'] as num?)?.toDouble()??0.0,'note':t['note']??'','timestamp':t['timestamp']??0});
        }
      }
      for (final i in (data['stock'] as List? ?? [])) {
        final id = await txn.insert('stock', {'id':i['id'],'name':i['name']??'','category':i['category']??'','purchaseRate':(i['purchaseRate'] as num?)?.toDouble()??0.0,'quantity':(i['quantity'] as num?)?.toDouble()??0.0,'alertLimit':(i['alertLimit'] as num?)?.toDouble()??0.0,'lastSupplierId':i['lastSupplierId'],'createdAt':i['createdAt']??'','unit':i['unit']??'KG'}, conflictAlgorithm: ConflictAlgorithm.replace);
        for (final h in (i['purchaseHistory'] as List? ?? [])) {
          await txn.insert('purchase_history', {'itemId':id,'supplierId':h['supplierId']??0,'rate':(h['rate'] as num?)?.toDouble()??0.0,'quantity':(h['quantity'] as num?)?.toDouble()??0.0,'date':h['date']??'','purchaseId':h['purchaseId'],'timestamp':h['timestamp']??0});
        }
      }
      for (final s in (data['sales'] as List? ?? [])) {
        final id = await txn.insert('sales', {'id':s['id'],'customerId':s['customerId']??0,'total':(s['total'] as num?)?.toDouble()??0.0,'discount':(s['discount'] as num?)?.toDouble()??0.0,'fee':(s['fee'] as num?)?.toDouble()??0.0,'cashReceived':(s['cashReceived'] as num?)?.toDouble()??0.0,'creditAmount':(s['creditAmount'] as num?)?.toDouble()??0.0,'date':s['date']??'','timestamp':s['timestamp']??0,'note':s['note']??''}, conflictAlgorithm: ConflictAlgorithm.replace);
        for (final item in (s['items'] as List? ?? [])) {
          await txn.insert('sale_items', {'saleId':id,'itemId':item['itemId']??0,'qty':(item['qty'] as num?)?.toDouble()??0.0,'rate':(item['rate'] as num?)?.toDouble()??0.0,'total':(item['total'] as num?)?.toDouble()??0.0,'costRate':(item['costRate'] as num?)?.toDouble()??0.0});
        }
      }
      for (final p in (data['purchases'] as List? ?? [])) {
        final id = await txn.insert('purchases', {'id':p['id'],'supplierId':p['supplierId']??0,'total':(p['total'] as num?)?.toDouble()??0.0,'discount':(p['discount'] as num?)?.toDouble()??0.0,'fee':(p['fee'] as num?)?.toDouble()??0.0,'cashPaid':(p['cashPaid'] as num?)?.toDouble()??0.0,'creditAmount':(p['creditAmount'] as num?)?.toDouble()??0.0,'date':p['date']??'','timestamp':p['timestamp']??0,'note':p['note']??''}, conflictAlgorithm: ConflictAlgorithm.replace);
        for (final item in (p['items'] as List? ?? [])) {
          await txn.insert('purchase_items', {'purchaseId':id,'itemId':item['itemId']??0,'qty':(item['qty'] as num?)?.toDouble()??0.0,'rate':(item['rate'] as num?)?.toDouble()??0.0,'total':(item['total'] as num?)?.toDouble()??0.0});
        }
      }
      for (final e in (data['expenses'] as List? ?? [])) {
        await txn.insert('expenses', {'id':e['id'],'category':e['category']??'','amount':(e['amount'] as num?)?.toDouble()??0.0,'note':e['note']??'','date':e['date']??'','timestamp':e['timestamp']??0,'linkedSupplierId':e['linkedSupplierId']}, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final c in (data['cashInOut'] as List? ?? [])) {
        await txn.insert('cash_in_out', {'id':c['id'],'type':c['type']??'','amount':(c['amount'] as num?)?.toDouble()??0.0,'note':c['note']??'','date':c['date']??'','timestamp':c['timestamp']??0}, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final a in (data['stockAdj'] as List? ?? [])) {
        await txn.insert('stock_adjustments', {'id':a['id'],'itemId':a['itemId']??0,'itemName':a['itemName']??'','adjType':a['adjType']??'loss','qty':(a['qty'] as num?)?.toDouble()??0.0,'rate':(a['rate'] as num?)?.toDouble()??0.0,'amount':(a['amount'] as num?)?.toDouble()??0.0,'unit':a['unit']??'KG','date':a['date']??'','note':a['note']??'','timestamp':a['timestamp']??0}, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final pt in (data['partners'] as List? ?? [])) {
        final id = await txn.insert('partners', {'id':pt['id'],'name':pt['name']??'','sharePercent':(pt['sharePercent'] as num?)?.toDouble()??0.0,'totalWithdrawal':(pt['totalWithdrawal'] as num?)?.toDouble()??0.0}, conflictAlgorithm: ConflictAlgorithm.replace);
        for (final w in (pt['withdrawals'] as List? ?? [])) {
          await txn.insert('partner_withdrawals', {'partnerId':id,'amount':(w['amount'] as num?)?.toDouble()??0.0,'note':w['note']??'','date':w['date']??'','timestamp':w['timestamp']??0});
        }
      }
      if (data['cashInHand']?['ledger'] != null) {
        for (final h in (data['cashInHand']['ledger'] as List)) {
          await txn.insert('cash_ledger', {'date':h['date']??'','type':h['type']??'','amount':(h['amount'] as num?)?.toDouble()??0.0,'balance':(h['balance'] as num?)?.toDouble()??0.0,'note':h['note']??''});
        }
      }
    });
  }

  Future<void> clearTransactions() async {
    final db = await database;
    await db.transaction((txn) async {
      for (final t in ['customer_transactions','supplier_transactions','udhar_transactions','sale_items','purchase_items','cash_ledger','stock_adjustments','partner_withdrawals','sales','purchases','expenses','cash_in_out']) {
        await txn.delete(t);
      }
      await txn.rawUpdate('UPDATE customers SET balance=0');
      await txn.rawUpdate('UPDATE suppliers SET balance=0');
      await txn.rawUpdate('UPDATE udhar SET balance=0');
      await txn.rawUpdate('UPDATE partners SET totalWithdrawal=0');
      await txn.insert('settings', {'key':'cashInHand','value':'0.0'}, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  Future<void> fullReset() async {
    final db = await database;
    await db.transaction((txn) async {
      for (final t in ['customer_transactions','supplier_transactions','udhar_transactions','purchase_history','stock_adjustments','sale_items','purchase_items','cash_ledger','partner_withdrawals','customers','suppliers','udhar','stock','sales','purchases','expenses','cash_in_out','partners']) {
        await txn.delete(t);
      }
      await txn.insert('settings', {'key':'shopName','value':'IQBAL TRADERS'}, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.insert('settings', {'key':'password','value':'1234'}, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.insert('settings', {'key':'cashInHand','value':'0.0'}, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }
}
