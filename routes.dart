import 'package:flutter/material.dart';
import '../features/login/screens/login_screen.dart';
import '../features/dashboard/screens/main_navigation_screen.dart';
import '../features/customers/screens/customers_screen.dart';
import '../features/customers/screens/customer_detail_screen.dart';
import '../features/suppliers/screens/suppliers_screen.dart';
import '../features/udhar/screens/udhar_screen.dart';
import '../features/stock/screens/stock_screen.dart';
import '../features/sales/screens/transactions_screen.dart';
import '../features/sales/screens/add_sale_screen.dart';
import '../features/expenses/screens/expenses_screen.dart';
import '../features/reports/screens/reports_screen.dart';
import '../features/profit/screens/profit_screen.dart';
import '../features/profit/screens/profit_cash_screen.dart';
import '../features/cash_in_out/screens/cash_in_out_screen.dart';
import '../features/partners/screens/partners_screen.dart';
import '../features/settings/screens/settings_screen.dart';

class AppRoutes {
  static const login        = '/login';
  static const dashboard    = '/dashboard';
  static const customers    = '/customers';
  static const customerDetail = '/customer-detail';
  static const suppliers    = '/suppliers';
  static const udhar        = '/udhar';
  static const stock        = '/stock';
  static const transactions = '/transactions';
  static const addSale      = '/add-sale';
  static const expenses     = '/expenses';
  static const reports      = '/reports';
  static const profit       = '/profit';
  static const profitCash   = '/profit-cash';
  static const cashInOut    = '/cash-in-out';
  static const partners     = '/partners';
  static const settings     = '/settings';

  static Map<String, WidgetBuilder> get routes => {
    login:        (_) => const LoginScreen(),
    dashboard:    (_) => const MainNavigationScreen(),
    customers:    (_) => const CustomersScreen(),
    suppliers:    (_) => const SuppliersScreen(),
    udhar:        (_) => const UdharScreen(),
    stock:        (_) => const StockScreen(),
    transactions: (_) => const TransactionsScreen(),
    expenses:     (_) => const ExpensesScreen(),
    reports:      (_) => const ReportsScreen(),
    profit:       (_) => const ProfitScreen(),
    profitCash:   (_) => const ProfitCashScreen(),
    cashInOut:    (_) => const CashInOutScreen(),
    partners:     (_) => const PartnersScreen(),
    settings:     (_) => const SettingsScreen(),
  };
}
