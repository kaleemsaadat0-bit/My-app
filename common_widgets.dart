import 'package:flutter/material.dart';
import '../app/theme.dart';
import 'package:intl/intl.dart';

// ============================================================
// IQBAL TRADERS - Reusable Widgets
// ============================================================

// سمری کارڈ (Dashboard)
class SummaryCard extends StatelessWidget {
  final String title;
  final String amount;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final String? subtitle;
  final VoidCallback? onTap;

  const SummaryCard({
    super.key,
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
    required this.bgColor,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                Icon(icon, color: color, size: 22),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              amount,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: TextStyle(
                  color: color.withOpacity(0.7),
                  fontSize: 11,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// گریڈینٹ سمری باکس
class GradientSummaryBox extends StatelessWidget {
  final String title;
  final String amount;
  final IconData icon;
  final List<Color> colors;
  final String? subtitle;
  final VoidCallback? onTap;

  const GradientSummaryBox({
    super.key,
    required this.title,
    required this.amount,
    required this.icon,
    required this.colors,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.white, size: 22),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              amount,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 24,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// کارڈ ہیڈر
class AppCardHeader extends StatelessWidget {
  final String title;
  final List<Widget>? actions;
  final IconData? icon;

  const AppCardHeader({
    super.key,
    required this.title,
    this.actions,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, color: AppTheme.primary, size: 20),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        if (actions != null) ...actions!,
      ],
    );
  }
}

// اسٹیٹس بیج
class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const StatusBadge({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// بٹن گروپ
class ActionButtonRow extends StatelessWidget {
  final List<_ActionButtonData> buttons;

  const ActionButtonRow({super.key, required this.buttons});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: buttons
          .map((b) => ElevatedButton.icon(
                onPressed: b.onPressed,
                icon: Icon(b.icon, size: 16),
                label: Text(b.label, style: const TextStyle(fontSize: 13)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: b.color,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ))
          .toList(),
    );
  }
}

class _ActionButtonData {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  _ActionButtonData({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });
}

ActionButtonRow buildActionButtons(List<_ActionButtonData> buttons) =>
    ActionButtonRow(buttons: buttons);

// سرچ باکس
class AppSearchBox extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  const AppSearchBox({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 14),
        prefixIcon: const Icon(Icons.search, color: AppTheme.primary),
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
              )
            : null,
        filled: true,
        fillColor: AppTheme.lightBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppTheme.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppTheme.primary, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}

// خالی حالت
class EmptyState extends StatelessWidget {
  final String message;
  final IconData icon;
  final String? buttonLabel;
  final VoidCallback? onButtonPress;

  const EmptyState({
    super.key,
    required this.message,
    required this.icon,
    this.buttonLabel,
    this.onButtonPress,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.bold),
            ),
            if (buttonLabel != null && onButtonPress != null) ...[
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: onButtonPress,
                icon: const Icon(Icons.add),
                label: Text(buttonLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// کنفرم ڈائیلاگ
Future<bool> showConfirmDialog(
    BuildContext context, String title, String message,
    {Color? confirmColor}) async {
  return await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          content: Text(message),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('نہیں')),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                  backgroundColor: confirmColor ?? AppTheme.danger,
                  foregroundColor: Colors.white),
              child: const Text('ہاں'),
            ),
          ],
        ),
      ) ??
      false;
}

// اسنیک بار
void showSnackBar(BuildContext context, String message,
    {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(message),
    backgroundColor: isError ? AppTheme.danger : AppTheme.success,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  ));
}

// لوڈنگ انڈیکیٹر
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black26,
      child: const Center(
        child: CircularProgressIndicator(color: AppTheme.primary),
      ),
    );
  }
}

// ٹرانزیکشن ٹائل
class TransactionTile extends StatelessWidget {
  final String date;
  final String type;
  final double amount;
  final String? note;
  final bool isPositive;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const TransactionTile({
    super.key,
    required this.date,
    required this.type,
    required this.amount,
    this.note,
    required this.isPositive,
    this.onDelete,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isPositive
            ? AppTheme.success.withOpacity(0.05)
            : AppTheme.danger.withOpacity(0.05),
        border: Border(
          bottom: BorderSide(color: AppTheme.cardBorder.withOpacity(0.5)),
          right: BorderSide(
              color: isPositive ? AppTheme.success : AppTheme.danger,
              width: 3),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      type,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      date,
                      style: TextStyle(
                          fontSize: 11, color: Colors.grey.shade600),
                    ),
                  ],
                ),
                if (note != null && note!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    note!,
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ],
            ),
          ),
          Text(
            '${isPositive ? '+' : '-'}Rs. ${amount.abs().toStringAsFixed(2)}',
            style: TextStyle(
              color: isPositive ? AppTheme.success : AppTheme.danger,
              fontWeight: FontWeight.w900,
              fontSize: 14,
            ),
          ),
          if (onDelete != null || onEdit != null) ...[
            const SizedBox(width: 8),
            if (onEdit != null)
              IconButton(
                icon: const Icon(Icons.edit,
                    size: 16, color: AppTheme.orange),
                onPressed: onEdit,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete,
                    size: 16, color: AppTheme.danger),
                onPressed: onDelete,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
          ],
        ],
      ),
    );
  }
}

// فارم فیلڈ
class AppFormField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final String? hint;
  final bool required;
  final String? Function(String?)? validator;
  final int maxLines;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffix;

  const AppFormField({
    super.key,
    required this.label,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.hint,
    this.required = false,
    this.validator,
    this.maxLines = 1,
    this.readOnly = false,
    this.onTap,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label${required ? ' *' : ''}',
          style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: AppTheme.textPrimary),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textAlign: TextAlign.right,
          maxLines: maxLines,
          readOnly: readOnly,
          onTap: onTap,
          validator: validator ??
              (required
                  ? (v) =>
                      (v == null || v.trim().isEmpty) ? '$label ضروری ہے' : null
                  : null),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 13),
            suffixIcon: suffix,
          ),
        ),
      ],
    );
  }
}

// ڈیٹ پکر فیلڈ
class DatePickerField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool required;

  const DatePickerField({
    super.key,
    required this.label,
    required this.controller,
    this.required = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppFormField(
      label: label,
      controller: controller,
      required: required,
      readOnly: true,
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
          builder: (ctx, child) => Theme(
            data: Theme.of(ctx).copyWith(
              colorScheme: const ColorScheme.light(
                  primary: AppTheme.primary),
            ),
            child: child!,
          ),
        );
        if (picked != null) {
          controller.text =
              picked.toIso8601String().split('T')[0];
        }
      },
      suffix: const Icon(Icons.calendar_today, color: AppTheme.primary),
    );
  }
}

// بیلنس ڈسپلے
class BalanceDisplay extends StatelessWidget {
  final double balance;
  final String positiveLabel;
  final String negativeLabel;
  final String zeroLabel;

  const BalanceDisplay({
    super.key,
    required this.balance,
    this.positiveLabel = 'واجب الادا',
    this.negativeLabel = 'اضافی ادائیگی',
    this.zeroLabel = 'برابر',
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    if (balance > 0) {
      color = AppTheme.danger;
      label = positiveLabel;
    } else if (balance < 0) {
      color = AppTheme.success;
      label = negativeLabel;
    } else {
      color = Colors.grey;
      label = zeroLabel;
    }
    return Column(
      children: [
        Text(
          'Rs. ${balance.abs().toStringAsFixed(2)}',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w900,
            fontSize: 28,
          ),
        ),
        const SizedBox(height: 4),
        StatusBadge(label: label, color: color),
      ],
    );
  }
}

// آئٹم سیلیکشن کارڈ (فروخت/خریداری)
class ItemSelectionCard extends StatelessWidget {
  final int itemId;
  final String itemName;
  final String unit;
  final double availableQty;
  final double rate;
  final double qty;
  final double total;
  final ValueChanged<double> onQtyChanged;
  final ValueChanged<double> onRateChanged;
  final VoidCallback onRemove;

  const ItemSelectionCard({
    super.key,
    required this.itemId,
    required this.itemName,
    required this.unit,
    required this.availableQty,
    required this.rate,
    required this.qty,
    required this.total,
    required this.onQtyChanged,
    required this.onRateChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    itemName,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
                Text(
                  'دستیاب: $availableQty $unit',
                  style: TextStyle(
                      fontSize: 11, color: Colors.grey.shade600),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppTheme.danger),
                  onPressed: onRemove,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _miniField(
                    label: 'مقدار ($unit)',
                    initialValue: qty.toString(),
                    onChanged: (v) =>
                        onQtyChanged(double.tryParse(v) ?? 0),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _miniField(
                    label: 'ریٹ (Rs.)',
                    initialValue: rate.toStringAsFixed(2),
                    onChanged: (v) =>
                        onRateChanged(double.tryParse(v) ?? 0),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('کل',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Rs. ${total.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: AppTheme.primary,
                              fontSize: 13),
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
    );
  }

  Widget _miniField(
      {required String label,
      required String initialValue,
      required ValueChanged<String> onChanged}) {
    final controller = TextEditingController(text: initialValue);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 11, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
          textAlign: TextAlign.right,
          onChanged: onChanged,
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6)),
            isDense: true,
          ),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
