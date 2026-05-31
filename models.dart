// ============================================================
// IQBAL TRADERS - All Data Models (Null-Safe, Clean)
// ============================================================

class AppTransaction {
  final String date;
  final String type;
  final double amount;
  final String note;
  final int timestamp;
  final int? saleId;
  final int? purchaseId;

  const AppTransaction({
    required this.date,
    required this.type,
    required this.amount,
    this.note = '',
    required this.timestamp,
    this.saleId,
    this.purchaseId,
  });

  Map<String, dynamic> toMap() => {
    'date': date, 'type': type, 'amount': amount,
    'note': note, 'timestamp': timestamp,
    'saleId': saleId, 'purchaseId': purchaseId,
  };

  factory AppTransaction.fromMap(Map<String, dynamic> m) => AppTransaction(
    date: (m['date'] as String?) ?? '',
    type: (m['type'] as String?) ?? '',
    amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
    note: (m['note'] as String?) ?? '',
    timestamp: (m['timestamp'] as int?) ?? 0,
    saleId: m['saleId'] as int?,
    purchaseId: m['purchaseId'] as int?,
  );
}

class Customer {
  final int id;
  String name;
  String phone;
  String address;
  double balance;
  List<AppTransaction> transactions;
  final String createdAt;

  Customer({
    required this.id, required this.name, required this.phone,
    required this.address, required this.balance,
    required this.transactions, required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'name': name, 'phone': phone,
    'address': address, 'balance': balance, 'createdAt': createdAt,
  };

  factory Customer.fromMap(Map<String, dynamic> m) => Customer(
    id: (m['id'] as int?) ?? 0,
    name: (m['name'] as String?) ?? '',
    phone: (m['phone'] as String?) ?? '',
    address: (m['address'] as String?) ?? '',
    balance: (m['balance'] as num?)?.toDouble() ?? 0.0,
    transactions: [],
    createdAt: (m['createdAt'] as String?) ?? DateTime.now().toIso8601String(),
  );

  Customer copyWith({String? name, String? phone, String? address,
      double? balance, List<AppTransaction>? transactions}) =>
    Customer(id: id, name: name ?? this.name, phone: phone ?? this.phone,
      address: address ?? this.address, balance: balance ?? this.balance,
      transactions: transactions ?? this.transactions, createdAt: createdAt);
}

class Supplier {
  final int id;
  String name;
  String phone;
  String address;
  double balance;
  List<AppTransaction> transactions;
  final String createdAt;

  Supplier({
    required this.id, required this.name, required this.phone,
    required this.address, required this.balance,
    required this.transactions, required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'name': name, 'phone': phone,
    'address': address, 'balance': balance, 'createdAt': createdAt,
  };

  factory Supplier.fromMap(Map<String, dynamic> m) => Supplier(
    id: (m['id'] as int?) ?? 0,
    name: (m['name'] as String?) ?? '',
    phone: (m['phone'] as String?) ?? '',
    address: (m['address'] as String?) ?? '',
    balance: (m['balance'] as num?)?.toDouble() ?? 0.0,
    transactions: [],
    createdAt: (m['createdAt'] as String?) ?? DateTime.now().toIso8601String(),
  );

  Supplier copyWith({String? name, String? phone, String? address,
      double? balance, List<AppTransaction>? transactions}) =>
    Supplier(id: id, name: name ?? this.name, phone: phone ?? this.phone,
      address: address ?? this.address, balance: balance ?? this.balance,
      transactions: transactions ?? this.transactions, createdAt: createdAt);
}

class UdharPerson {
  final int id;
  String name;
  String phone;
  String address;
  double balance;
  List<AppTransaction> transactions;
  final String createdAt;

  UdharPerson({
    required this.id, required this.name, required this.phone,
    required this.address, required this.balance,
    required this.transactions, required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'name': name, 'phone': phone,
    'address': address, 'balance': balance, 'createdAt': createdAt,
  };

  factory UdharPerson.fromMap(Map<String, dynamic> m) => UdharPerson(
    id: (m['id'] as int?) ?? 0,
    name: (m['name'] as String?) ?? '',
    phone: (m['phone'] as String?) ?? '',
    address: (m['address'] as String?) ?? '',
    balance: (m['balance'] as num?)?.toDouble() ?? 0.0,
    transactions: [],
    createdAt: (m['createdAt'] as String?) ?? DateTime.now().toIso8601String(),
  );

  UdharPerson copyWith({String? name, String? phone, String? address,
      double? balance, List<AppTransaction>? transactions}) =>
    UdharPerson(id: id, name: name ?? this.name, phone: phone ?? this.phone,
      address: address ?? this.address, balance: balance ?? this.balance,
      transactions: transactions ?? this.transactions, createdAt: createdAt);
}

class PurchaseHistory {
  final int supplierId;
  final double rate;
  final double quantity;
  final String date;
  final int? purchaseId;
  final int timestamp;

  const PurchaseHistory({
    required this.supplierId, required this.rate,
    required this.quantity, required this.date,
    this.purchaseId, required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
    'supplierId': supplierId, 'rate': rate, 'quantity': quantity,
    'date': date, 'purchaseId': purchaseId, 'timestamp': timestamp,
  };

  factory PurchaseHistory.fromMap(Map<String, dynamic> m) => PurchaseHistory(
    supplierId: (m['supplierId'] as int?) ?? 0,
    rate: (m['rate'] as num?)?.toDouble() ?? 0.0,
    quantity: (m['quantity'] as num?)?.toDouble() ?? 0.0,
    date: (m['date'] as String?) ?? '',
    purchaseId: m['purchaseId'] as int?,
    timestamp: (m['timestamp'] as int?) ?? 0,
  );
}

class StockItem {
  final int id;
  String name;
  String category;
  double purchaseRate;
  double quantity;
  double alertLimit;
  int? lastSupplierId;
  List<PurchaseHistory> purchaseHistory;
  final String createdAt;
  String unit;

  StockItem({
    required this.id, required this.name, required this.category,
    required this.purchaseRate, required this.quantity,
    required this.alertLimit, this.lastSupplierId,
    required this.purchaseHistory, required this.createdAt,
    this.unit = 'KG',
  });

  bool get isLowStock => quantity <= alertLimit && alertLimit > 0;

  Map<String, dynamic> toMap() => {
    'id': id, 'name': name, 'category': category,
    'purchaseRate': purchaseRate, 'quantity': quantity,
    'alertLimit': alertLimit, 'lastSupplierId': lastSupplierId,
    'createdAt': createdAt, 'unit': unit,
  };

  factory StockItem.fromMap(Map<String, dynamic> m) => StockItem(
    id: (m['id'] as int?) ?? 0,
    name: (m['name'] as String?) ?? '',
    category: (m['category'] as String?) ?? '',
    purchaseRate: (m['purchaseRate'] as num?)?.toDouble() ?? 0.0,
    quantity: (m['quantity'] as num?)?.toDouble() ?? 0.0,
    alertLimit: (m['alertLimit'] as num?)?.toDouble() ?? 0.0,
    lastSupplierId: m['lastSupplierId'] as int?,
    purchaseHistory: [],
    createdAt: (m['createdAt'] as String?) ?? DateTime.now().toIso8601String(),
    unit: (m['unit'] as String?) ?? 'KG',
  );

  StockItem copyWith({String? name, String? category, double? purchaseRate,
      double? quantity, double? alertLimit, int? lastSupplierId,
      List<PurchaseHistory>? purchaseHistory, String? unit}) =>
    StockItem(
      id: id, name: name ?? this.name, category: category ?? this.category,
      purchaseRate: purchaseRate ?? this.purchaseRate,
      quantity: quantity ?? this.quantity,
      alertLimit: alertLimit ?? this.alertLimit,
      lastSupplierId: lastSupplierId ?? this.lastSupplierId,
      purchaseHistory: purchaseHistory ?? this.purchaseHistory,
      createdAt: createdAt, unit: unit ?? this.unit,
    );
}

class SaleItem {
  final int itemId;
  final double qty;
  final double rate;
  final double total;
  final double costRate;

  const SaleItem({
    required this.itemId, required this.qty, required this.rate,
    required this.total, required this.costRate,
  });

  double get profit => total - (costRate * qty);

  Map<String, dynamic> toMap() => {
    'itemId': itemId, 'qty': qty, 'rate': rate,
    'total': total, 'costRate': costRate,
  };

  factory SaleItem.fromMap(Map<String, dynamic> m) => SaleItem(
    itemId: (m['itemId'] as int?) ?? 0,
    qty: (m['qty'] as num?)?.toDouble() ?? 0.0,
    rate: (m['rate'] as num?)?.toDouble() ?? 0.0,
    total: (m['total'] as num?)?.toDouble() ?? 0.0,
    costRate: (m['costRate'] as num?)?.toDouble() ?? 0.0,
  );
}

class Sale {
  final int id;
  final int customerId;
  List<SaleItem> items;
  final double total;
  final double discount;
  final double fee;
  final double cashReceived;
  final double creditAmount;
  final String date;
  final int timestamp;
  final String note;

  Sale({
    required this.id, required this.customerId, required this.items,
    required this.total, required this.discount, required this.fee,
    required this.cashReceived, required this.creditAmount,
    required this.date, required this.timestamp, this.note = '',
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'customerId': customerId, 'total': total,
    'discount': discount, 'fee': fee, 'cashReceived': cashReceived,
    'creditAmount': creditAmount, 'date': date,
    'timestamp': timestamp, 'note': note,
  };

  factory Sale.fromMap(Map<String, dynamic> m) => Sale(
    id: (m['id'] as int?) ?? 0,
    customerId: (m['customerId'] as int?) ?? 0,
    items: [],
    total: (m['total'] as num?)?.toDouble() ?? 0.0,
    discount: (m['discount'] as num?)?.toDouble() ?? 0.0,
    fee: (m['fee'] as num?)?.toDouble() ?? 0.0,
    cashReceived: (m['cashReceived'] as num?)?.toDouble() ?? 0.0,
    creditAmount: (m['creditAmount'] as num?)?.toDouble() ?? 0.0,
    date: (m['date'] as String?) ?? '',
    timestamp: (m['timestamp'] as int?) ?? 0,
    note: (m['note'] as String?) ?? '',
  );
}

class PurchaseItem {
  final int itemId;
  final double qty;
  final double rate;
  final double total;

  const PurchaseItem({
    required this.itemId, required this.qty,
    required this.rate, required this.total,
  });

  Map<String, dynamic> toMap() => {
    'itemId': itemId, 'qty': qty, 'rate': rate, 'total': total,
  };

  factory PurchaseItem.fromMap(Map<String, dynamic> m) => PurchaseItem(
    itemId: (m['itemId'] as int?) ?? 0,
    qty: (m['qty'] as num?)?.toDouble() ?? 0.0,
    rate: (m['rate'] as num?)?.toDouble() ?? 0.0,
    total: (m['total'] as num?)?.toDouble() ?? 0.0,
  );
}

class Purchase {
  final int id;
  final int supplierId;
  List<PurchaseItem> items;
  final double total;
  final double discount;
  final double fee;
  final double cashPaid;
  final double creditAmount;
  final String date;
  final int timestamp;
  final String note;

  Purchase({
    required this.id, required this.supplierId, required this.items,
    required this.total, required this.discount, required this.fee,
    required this.cashPaid, required this.creditAmount,
    required this.date, required this.timestamp, this.note = '',
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'supplierId': supplierId, 'total': total,
    'discount': discount, 'fee': fee, 'cashPaid': cashPaid,
    'creditAmount': creditAmount, 'date': date,
    'timestamp': timestamp, 'note': note,
  };

  factory Purchase.fromMap(Map<String, dynamic> m) => Purchase(
    id: (m['id'] as int?) ?? 0,
    supplierId: (m['supplierId'] as int?) ?? 0,
    items: [],
    total: (m['total'] as num?)?.toDouble() ?? 0.0,
    discount: (m['discount'] as num?)?.toDouble() ?? 0.0,
    fee: (m['fee'] as num?)?.toDouble() ?? 0.0,
    cashPaid: (m['cashPaid'] as num?)?.toDouble() ?? 0.0,
    creditAmount: (m['creditAmount'] as num?)?.toDouble() ?? 0.0,
    date: (m['date'] as String?) ?? '',
    timestamp: (m['timestamp'] as int?) ?? 0,
    note: (m['note'] as String?) ?? '',
  );
}

class Expense {
  final int id;
  String category;
  double amount;
  String note;
  final String date;
  final int timestamp;
  final int? linkedSupplierId;

  Expense({
    required this.id, required this.category, required this.amount,
    this.note = '', required this.date, required this.timestamp,
    this.linkedSupplierId,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'category': category, 'amount': amount,
    'note': note, 'date': date, 'timestamp': timestamp,
    'linkedSupplierId': linkedSupplierId,
  };

  factory Expense.fromMap(Map<String, dynamic> m) => Expense(
    id: (m['id'] as int?) ?? 0,
    category: (m['category'] as String?) ?? '',
    amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
    note: (m['note'] as String?) ?? '',
    date: (m['date'] as String?) ?? '',
    timestamp: (m['timestamp'] as int?) ?? 0,
    linkedSupplierId: m['linkedSupplierId'] as int?,
  );
}

class CashInOutEntry {
  final int id;
  final String type;
  final double amount;
  final String note;
  final String date;
  final int timestamp;

  const CashInOutEntry({
    required this.id, required this.type, required this.amount,
    this.note = '', required this.date, required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'type': type, 'amount': amount,
    'note': note, 'date': date, 'timestamp': timestamp,
  };

  factory CashInOutEntry.fromMap(Map<String, dynamic> m) => CashInOutEntry(
    id: (m['id'] as int?) ?? 0,
    type: (m['type'] as String?) ?? '',
    amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
    note: (m['note'] as String?) ?? '',
    date: (m['date'] as String?) ?? '',
    timestamp: (m['timestamp'] as int?) ?? 0,
  );
}

class CashLedgerEntry {
  final int id;
  final String date;
  final String type;
  final double amount;
  final double balance;
  final String note;

  const CashLedgerEntry({
    required this.id, required this.date, required this.type,
    required this.amount, required this.balance, this.note = '',
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'date': date, 'type': type,
    'amount': amount, 'balance': balance, 'note': note,
  };

  factory CashLedgerEntry.fromMap(Map<String, dynamic> m) => CashLedgerEntry(
    id: (m['id'] as int?) ?? 0,
    date: (m['date'] as String?) ?? '',
    type: (m['type'] as String?) ?? '',
    amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
    balance: (m['balance'] as num?)?.toDouble() ?? 0.0,
    note: (m['note'] as String?) ?? '',
  );
}

class StockAdjustment {
  final int id;
  final int itemId;
  final String itemName;
  final String adjType;
  final double qty;
  final double rate;
  final double amount;
  final String unit;
  final String date;
  final String note;
  final int timestamp;

  const StockAdjustment({
    required this.id, required this.itemId, required this.itemName,
    required this.adjType, required this.qty, required this.rate,
    required this.amount, required this.unit, required this.date,
    this.note = '', required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'itemId': itemId, 'itemName': itemName,
    'adjType': adjType, 'qty': qty, 'rate': rate,
    'amount': amount, 'unit': unit, 'date': date,
    'note': note, 'timestamp': timestamp,
  };

  factory StockAdjustment.fromMap(Map<String, dynamic> m) => StockAdjustment(
    id: (m['id'] as int?) ?? 0,
    itemId: (m['itemId'] as int?) ?? 0,
    itemName: (m['itemName'] as String?) ?? '',
    adjType: (m['adjType'] as String?) ?? 'loss',
    qty: (m['qty'] as num?)?.toDouble() ?? 0.0,
    rate: (m['rate'] as num?)?.toDouble() ?? 0.0,
    amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
    unit: (m['unit'] as String?) ?? 'KG',
    date: (m['date'] as String?) ?? '',
    note: (m['note'] as String?) ?? '',
    timestamp: (m['timestamp'] as int?) ?? 0,
  );
}

class Partner {
  final int id;
  String name;
  double sharePercent;
  double totalWithdrawal;
  List<Map<String, dynamic>> withdrawals;

  Partner({
    required this.id, required this.name, required this.sharePercent,
    required this.totalWithdrawal, required this.withdrawals,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'name': name,
    'sharePercent': sharePercent, 'totalWithdrawal': totalWithdrawal,
  };

  factory Partner.fromMap(Map<String, dynamic> m) => Partner(
    id: (m['id'] as int?) ?? 0,
    name: (m['name'] as String?) ?? '',
    sharePercent: (m['sharePercent'] as num?)?.toDouble() ?? 0.0,
    totalWithdrawal: (m['totalWithdrawal'] as num?)?.toDouble() ?? 0.0,
    withdrawals: [],
  );

  Partner copyWith({String? name, double? sharePercent,
      double? totalWithdrawal, List<Map<String, dynamic>>? withdrawals}) =>
    Partner(id: id, name: name ?? this.name,
      sharePercent: sharePercent ?? this.sharePercent,
      totalWithdrawal: totalWithdrawal ?? this.totalWithdrawal,
      withdrawals: withdrawals ?? this.withdrawals);
}

class UndoAction {
  final String type;
  final Map<String, dynamic> data;
  const UndoAction({required this.type, required this.data});
}
