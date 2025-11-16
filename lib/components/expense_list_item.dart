import 'package:flutter/material.dart';
import 'package:runway/utils/date_util.dart';

class ExpenseListItem extends StatelessWidget {
  final String name;
  final double accruedAmount;
  final double totalAmount;
  final bool isDueToday;
  final DateTime nextDue;
  final VoidCallback onTap;

  const ExpenseListItem({
    super.key,
    required this.name,
    required this.accruedAmount,
    required this.totalAmount,
    required this.isDueToday,
    required this.nextDue,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: isDueToday
          ? Icon(Icons.warning, color: Colors.deepOrange.shade400)
          : Icon(Icons.attach_money, color: Colors.teal.shade400),
      title: Text(name.isEmpty ? '(Unnamed)' : name),
      subtitle: Text(
        '\$${accruedAmount.toStringAsFixed(2)} / \$${totalAmount.toStringAsFixed(2)}',
      ),
      trailing: Text(
        _getDueDateText(),
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: isDueToday
              ? Colors.deepOrange.shade400
              : Colors.white70, // Changed from Colors.black54
        ),
      ),
      onTap: onTap,
    );
  }

  String _getDueDateText() {
    final today = DateUtil.today();
    final tomorrow = today.add(const Duration(days: 1));

    if (nextDue == today) {
      return 'Today';
    } else if (nextDue == tomorrow) {
      return 'Tomorrow';
    } else {
      return '${nextDue.month}/${nextDue.day}';
    }
  }
}
