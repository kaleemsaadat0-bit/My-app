import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../providers/business_provider.dart';
import '../../../app/theme.dart';
import '../../../widgets/common_widgets.dart';

// ============================================================
// سیٹنگز اسکرین — بیک اپ، ریسٹور، پاسورڈ، ریسیٹ
// ============================================================

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BusinessProvider>(builder: (context, bp, _) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('⚙️ سیٹنگز'),
          backgroundColor: const Color(0xFF343a40),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ====== شاپ سیٹنگز ======
              _sectionHeader('🏪 دکان کی سیٹنگز'),
              Card(child: Column(children: [
                _settingTile(
                  icon: Icons.store,
                  color: AppTheme.primary,
                  title: 'دکان کا نام',
                  subtitle: bp.shopName,
                  onTap: () => _changeShopName(context, bp),
                ),
                const Divider(height: 1),
                _settingTile(
                  icon: Icons.lock,
                  color: AppTheme.warning,
                  title: 'پاسورڈ تبدیل کریں',
                  subtitle: '****',
                  onTap: () => _changePassword(context, bp),
                ),
                const Divider(height: 1),
                _settingTile(
                  icon: Icons.account_balance_wallet,
                  color: AppTheme.success,
                  title: 'ابتدائی کیش بیلنس',
                  subtitle: 'Rs. ${bp.cashInHand.toStringAsFixed(2)}',
                  onTap: () => _setOpeningBalance(context, bp),
                ),
              ])),
              const SizedBox(height: 16),

              // ====== بیک اپ ======
              _sectionHeader('💾 بیک اپ اور ریسٹور'),
              Card(child: Column(children: [
                _settingTile(
                  icon: Icons.backup,
                  color: AppTheme.success,
                  title: '📤 بیک اپ بنائیں',
                  subtitle: 'مکمل ڈیٹا JSON فائل میں محفوظ کریں',
                  onTap: () => _exportBackup(context, bp),
                ),
                const Divider(height: 1),
                _settingTile(
                  icon: Icons.restore,
                  color: AppTheme.info,
                  title: '📥 بیک اپ ریسٹور کریں',
                  subtitle: 'JSON فائل سے ڈیٹا واپس لائیں',
                  onTap: () => _importBackup(context, bp),
                ),
              ])),
              const SizedBox(height: 16),

              // ====== ڈیٹا ======
              _sectionHeader('🗄️ ڈیٹا مینجمنٹ'),
              Card(child: Column(children: [
                _settingTile(
                  icon: Icons.cleaning_services,
                  color: AppTheme.warning,
                  title: '🧹 ٹرانزیکشنز صاف کریں',
                  subtitle: 'تمام فروخت، خریداری، اخراجات صاف (اسٹاک/کسٹمر باقی)',
                  onTap: () => _clearTransactions(context, bp),
                  trailing: const Icon(Icons.warning, color: AppTheme.warning, size: 18),
                ),
                const Divider(height: 1),
                _settingTile(
                  icon: Icons.delete_forever,
                  color: AppTheme.danger,
                  title: '⚠️ مکمل ریسیٹ',
                  subtitle: 'تمام ڈیٹا ہمیشہ کے لیے حذف',
                  onTap: () => _fullReset(context, bp),
                  trailing: const Icon(Icons.dangerous, color: AppTheme.danger, size: 18),
                ),
              ])),
              const SizedBox(height: 16),

              // ====== معلومات ======
              _sectionHeader('ℹ️ معلومات'),
              Card(child: Column(children: [
                _settingTile(
                  icon: Icons.info_outline,
                  color: AppTheme.info,
                  title: 'ایپ ورژن',
                  subtitle: 'IQBAL TRADERS v1.0.0',
                ),
                const Divider(height: 1),
                _settingTile(
                  icon: Icons.people,
                  color: AppTheme.purple,
                  title: 'کسٹمرز',
                  subtitle: '${bp.customers.length} رجسٹرڈ',
                ),
                const Divider(height: 1),
                _settingTile(
                  icon: Icons.local_shipping,
                  color: AppTheme.warning,
                  title: 'سپلائرز',
                  subtitle: '${bp.suppliers.length} رجسٹرڈ',
                ),
                const Divider(height: 1),
                _settingTile(
                  icon: Icons.inventory_2,
                  color: AppTheme.info,
                  title: 'اسٹاک آئٹمز',
                  subtitle: '${bp.stockItems.length} آئٹمز | مالیت: Rs. ${bp.totalStockValue.toStringAsFixed(0)}',
                ),
                const Divider(height: 1),
                _settingTile(
                  icon: Icons.shopping_cart,
                  color: AppTheme.success,
                  title: 'کل فروخت',
                  subtitle: '${bp.sales.length} ٹرانزیکشن',
                ),
                const Divider(height: 1),
                _settingTile(
                  icon: Icons.receipt_long,
                  color: AppTheme.danger,
                  title: 'کل اخراجات',
                  subtitle: 'Rs. ${bp.totalExpenses.toStringAsFixed(2)}',
                ),
              ])),
              const SizedBox(height: 16),

              // ====== لاگ آؤٹ ======
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _logout(context),
                  icon: const Icon(Icons.logout),
                  label: const Text('🚪 لاگ آؤٹ'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.danger,
                    side: const BorderSide(color: AppTheme.danger),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              const Center(
                child: Text(
                  '© IQBAL TRADERS — Built with Flutter',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _sectionHeader(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 4),
    child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.textPrimary)),
  );

  Widget _settingTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right, color: Colors.grey) : null),
      onTap: onTap,
    );
  }

  // ====== دکان کا نام ======
  void _changeShopName(BuildContext context, BusinessProvider bp) {
    final ctrl = TextEditingController(text: bp.shopName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('🏪 دکان کا نام تبدیل کریں'),
        content: TextFormField(
          controller: ctrl,
          textAlign: TextAlign.right,
          decoration: const InputDecoration(hintText: 'دکان کا نام'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('منسوخ')),
          ElevatedButton(
            onPressed: () async {
              if (ctrl.text.trim().isNotEmpty) {
                await bp.saveShopName(ctrl.text.trim());
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) showSnackBar(context, '✅ نام تبدیل!');
              }
            },
            child: const Text('💾 محفوظ'),
          ),
        ],
      ),
    );
  }

  // ====== پاسورڈ ======
  void _changePassword(BuildContext context, BusinessProvider bp) {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final key = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('🔐 پاسورڈ تبدیل کریں'),
        content: Form(
          key: key,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              controller: oldCtrl, obscureText: true,
              textAlign: TextAlign.right,
              decoration: const InputDecoration(labelText: '🔑 پرانا پاسورڈ'),
              validator: (v) => v == null || v.isEmpty ? 'پرانا پاسورڈ درج کریں' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: newCtrl, obscureText: true,
              textAlign: TextAlign.right,
              decoration: const InputDecoration(labelText: '🆕 نیا پاسورڈ'),
              validator: (v) => v == null || v.length < 4 ? 'کم از کم 4 حروف' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: confirmCtrl, obscureText: true,
              textAlign: TextAlign.right,
              decoration: const InputDecoration(labelText: '✅ تصدیق'),
              validator: (v) => v != newCtrl.text ? 'پاسورڈ مماثل نہیں' : null,
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('منسوخ')),
          ElevatedButton(
            onPressed: () async {
              if (!key.currentState!.validate()) return;
              final valid = await bp.verifyPassword(oldCtrl.text);
              if (!valid) {
                if (ctx.mounted) showSnackBar(ctx, '❌ پرانا پاسورڈ غلط!', isError: true);
                return;
              }
              await bp.changePassword(newCtrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) showSnackBar(context, '✅ پاسورڈ تبدیل ہو گیا!');
            },
            child: const Text('💾 محفوظ'),
          ),
        ],
      ),
    );
  }

  // ====== ابتدائی بیلنس ======
  void _setOpeningBalance(BuildContext context, BusinessProvider bp) {
    final ctrl = TextEditingController(text: bp.cashInHand.toStringAsFixed(2));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('💰 کیش ان ہینڈ سیٹ کریں'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('⚠️ یہ براہ راست کیش بیلنس تبدیل کرے گا',
              style: TextStyle(color: AppTheme.warning, fontSize: 12)),
          const SizedBox(height: 10),
          TextFormField(
            controller: ctrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.right,
            decoration: const InputDecoration(labelText: '💰 رقم (Rs.)', border: OutlineInputBorder()),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('منسوخ')),
          ElevatedButton(
            onPressed: () async {
              final amount = double.tryParse(ctrl.text) ?? 0;
              await bp.setOpeningBalance(amount);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) showSnackBar(context, '✅ کیش بیلنس: Rs. ${amount.toStringAsFixed(2)}');
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.success),
            child: const Text('💾 محفوظ'),
          ),
        ],
      ),
    );
  }

  // ====== بیک اپ ======
  Future<void> _exportBackup(BuildContext context, BusinessProvider bp) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const AlertDialog(
          content: Row(children: [
            CircularProgressIndicator(color: AppTheme.primary),
            SizedBox(width: 16),
            Text('بیک اپ بن رہا ہے...'),
          ]),
        ),
      );
      final path = await bp.exportBackup();
      if (!context.mounted) return;
      if (context.mounted) {
        Navigator.pop(context);
        await Share.shareXFiles([XFile(path)], text: 'IQBAL TRADERS بیک اپ');
        showSnackBar(context, '✅ بیک اپ تیار: $path');
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        showSnackBar(context, '❌ بیک اپ میں خرابی: $e', isError: true);
      }
    }
  }

  // ====== ریسٹور ======
  Future<void> _importBackup(BuildContext context, BusinessProvider bp) async {
    final ok = await showConfirmDialog(
        context, '📥 بیک اپ ریسٹور کریں؟',
        '⚠️ موجودہ تمام ڈیٹا حذف ہو کر بیک اپ سے بحال ہو گا!',
        confirmColor: AppTheme.info);
    if (!ok) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const AlertDialog(
          content: Row(children: [
            CircularProgressIndicator(color: AppTheme.info),
            SizedBox(width: 16),
            Text('ریسٹور ہو رہا ہے...'),
          ]),
        ),
      );
      final success = await bp.importBackup();
      if (!context.mounted) return;
      Navigator.pop(context);
      if (context.mounted) {
        if (success) {
          showSnackBar(context, '✅ ڈیٹا کامیابی سے بحال ہو گیا!');
        } else {
          showSnackBar(context, '❌ فائل منتخب نہیں کی', isError: true);
        }
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        showSnackBar(context, '❌ ریسٹور میں خرابی: $e', isError: true);
      }
    }
  }

  // ====== ٹرانزیکشنز صاف ======
  Future<void> _clearTransactions(BuildContext context, BusinessProvider bp) async {
    final ok = await showConfirmDialog(
        context, '🧹 ٹرانزیکشنز صاف کریں؟',
        'تمام فروخت، خریداری، اخراجات، اور ادھار کی تاریخچہ حذف ہو گا۔ کسٹمرز اور اسٹاک باقی رہیں گے۔',
        confirmColor: AppTheme.warning);
    if (!ok) return;

    // دوبارہ تصدیق
    final ok2 = await showConfirmDialog(
        context, '⚠️ آخری تصدیق',
        'کیا آپ واقعی یقین سے تمام ٹرانزیکشنز حذف کرنا چاہتے ہیں؟ یہ عمل واپس نہیں ہو سکتا!',
        confirmColor: AppTheme.danger);
    if (!ok2) return;

    try {
      await bp.clearTransactions();
      if (context.mounted) showSnackBar(context, '✅ تمام ٹرانزیکشنز صاف!');
    } catch (e) {
      if (context.mounted) showSnackBar(context, '❌ خرابی: $e', isError: true);
    }
  }

  // ====== مکمل ریسیٹ ======
  Future<void> _fullReset(BuildContext context, BusinessProvider bp) async {
    final passCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('⚠️ مکمل ریسیٹ', style: TextStyle(color: AppTheme.danger, fontWeight: FontWeight.bold)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('تمام ڈیٹا (کسٹمرز، سپلائرز، اسٹاک، فروخت، خریداری) ہمیشہ کے لیے حذف ہو جائے گا!',
              style: TextStyle(color: AppTheme.danger)),
          const SizedBox(height: 12),
          const Text('تصدیق کے لیے پاسورڈ درج کریں:'),
          const SizedBox(height: 8),
          TextField(
            controller: passCtrl, obscureText: true,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'پاسورڈ'),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('منسوخ')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            child: const Text('ریسیٹ کریں', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ) ?? false;

    if (!confirmed) return;
    final valid = await bp.verifyPassword(passCtrl.text);
    if (!valid) {
      if (context.mounted) showSnackBar(context, '❌ غلط پاسورڈ!', isError: true);
      return;
    }
    await bp.fullReset();
    if (context.mounted) {
      showSnackBar(context, '✅ تمام ڈیٹا حذف!');
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    }
  }

  // ====== لاگ آؤٹ ======
  void _logout(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }
}
