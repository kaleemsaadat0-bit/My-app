import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import 'dashboard/dashboard_screen.dart';
import 'customers/customers_screen.dart';
import 'suppliers/suppliers_screen.dart';
import 'stock/stock_screen.dart';
import 'transactions/transactions_screen.dart';
import 'expenses/expenses_screen.dart';
import 'reports/reports_screen.dart';
import 'profit/profit_screen.dart';
import 'cash_in_out/cash_in_out_screen.dart';
import 'partners/partners_screen.dart';
import 'udhar/udhar_screen.dart';
import 'settings/settings_screen.dart';

// ============================================================
// مین نیویگیشن اسکرین — ڈرائر + بٹم نیو
// ============================================================

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<_NavItem> _navItems = const [
    _NavItem(screen: DashboardScreen(), label: 'ڈیش بورڈ', icon: Icons.dashboard),
    _NavItem(screen: TransactionsScreen(), label: 'ٹرانزیکشن', icon: Icons.swap_horiz),
    _NavItem(screen: StockScreen(), label: 'اسٹاک', icon: Icons.inventory_2),
    _NavItem(screen: ReportsScreen(), label: 'رپورٹس', icon: Icons.bar_chart),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _navItems.map((i) => i.screen).toList(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 11,
        unselectedFontSize: 10,
        items: _navItems
            .map((i) => BottomNavigationBarItem(icon: Icon(i.icon), label: i.label))
            .toList(),
      ),
      drawer: _buildDrawer(context),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.store, color: Colors.white, size: 30),
                ),
                const SizedBox(height: 10),
                const Text('IQBAL TRADERS',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                Text(DateTime.now().toIso8601String().split('T')[0],
                    style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),

          // مینیو آئٹمز
          _drawerItem(context, Icons.dashboard, 'ڈیش بورڈ', AppTheme.primary,
              () { _closeAndNavigate(context); setState(() => _currentIndex = 0); }),
          _drawerItem(context, Icons.swap_horiz, 'ٹرانزیکشنز', const Color(0xFF343a40),
              () { _closeAndNavigate(context); setState(() => _currentIndex = 1); }),
          _drawerItem(context, Icons.inventory_2, 'اسٹاک', AppTheme.info,
              () { _closeAndNavigate(context); setState(() => _currentIndex = 2); }),
          _drawerItem(context, Icons.bar_chart, 'رپورٹس', AppTheme.purple,
              () { _closeAndNavigate(context); setState(() => _currentIndex = 3); }),

          const Divider(),

          _drawerItem(context, Icons.people, 'کسٹمرز', AppTheme.primary,
              () => _navigate(context, const CustomersScreen())),
          _drawerItem(context, Icons.local_shipping, 'سپلائرز', AppTheme.warning,
              () => _navigate(context, const SuppliersScreen())),
          _drawerItem(context, Icons.handshake, 'ادھار', AppTheme.purple,
              () => _navigate(context, const UdharScreen())),
          _drawerItem(context, Icons.money_off, 'اخراجات', AppTheme.danger,
              () => _navigate(context, const ExpensesScreen())),
          _drawerItem(context, Icons.trending_up, 'منافع تجزیہ', AppTheme.success,
              () => _navigate(context, const ProfitScreen())),
          _drawerItem(context, Icons.account_balance_wallet, 'کیش ان/آؤٹ', AppTheme.primary,
              () => _navigate(context, const CashInOutScreen())),
          _drawerItem(context, Icons.group, 'پارٹنرز', AppTheme.purple,
              () => _navigate(context, const PartnersScreen())),

          const Divider(),

          _drawerItem(context, Icons.settings, 'سیٹنگز', const Color(0xFF343a40),
              () => _navigate(context, const SettingsScreen())),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.logout, color: AppTheme.danger),
            title: const Text('🚪 لاگ آؤٹ',
                style: TextStyle(color: AppTheme.danger, fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
            },
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(
      BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: color, size: 22),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      onTap: onTap,
    );
  }

  void _closeAndNavigate(BuildContext context) {
    if (Navigator.canPop(context)) Navigator.pop(context);
  }

  void _navigate(BuildContext context, Widget screen) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}

class _NavItem {
  final Widget screen;
  final String label;
  final IconData icon;
  const _NavItem({required this.screen, required this.label, required this.icon});
}
