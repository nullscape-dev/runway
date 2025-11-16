import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/expenses.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/date_util.dart';

class ExpenseView extends StatefulWidget {
  final Expense expense;

  const ExpenseView({super.key, required this.expense});

  @override
  State<ExpenseView> createState() => _ExpenseViewState();
}

class _ExpenseViewState extends State<ExpenseView> {
  late TextEditingController _nameController;
  late TextEditingController _amountController;
  late DateTime _startDate;
  late Frequency _frequency;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.expense.name);
    _amountController = TextEditingController(
      text: widget.expense.amount > 0 ? widget.expense.amount.toString() : '',
    );
    _startDate = widget.expense.startDate;
    _frequency = widget.expense.frequency;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _saveExpense() async {
    // Validate
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a name')));
      return;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    // Update expense
    widget.expense.name = _nameController.text.trim();
    widget.expense.amount = amount;
    widget.expense.startDate = _startDate;
    widget.expense.frequency = _frequency;

    // Save to database
    await Expenses.save(widget.expense);

    // Go back
    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _deleteExpense() async {
    // Only delete if it has an ID (was previously saved)
    if (widget.expense.id != Isar.autoIncrement) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete Expense'),
          content: const Text('Are you sure you want to delete this expense?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                'Delete',
                style: TextStyle(color: AppColors.accentRed),
              ),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        await Expenses.delete(widget.expense.id);
        if (mounted) {
          Navigator.pop(context);
        }
      }
    } else {
      // Just go back if never saved
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.expense.name.isEmpty ? 'New Expense' : widget.expense.name,
        ),
        actions: [
          IconButton(icon: const Icon(Icons.delete), onPressed: _deleteExpense),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Expense Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppTheme.spacingM),
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Amount',
                border: OutlineInputBorder(),
                prefixText: '\$',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            const SizedBox(height: AppTheme.spacingM),
            ListTile(
              title: const Text('Start Date'),
              subtitle: Text(
                '${_startDate.month}/${_startDate.day}/${_startDate.year}',
              ),
              trailing: const Icon(Icons.calendar_today),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
                side: BorderSide(color: AppColors.of(context).primary),
              ),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _startDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
                if (picked != null) {
                  setState(() {
                    _startDate = picked;
                  });
                }
              },
            ),
            const SizedBox(height: AppTheme.spacingM),
            DropdownButtonFormField<Frequency>(
              initialValue: _frequency,
              decoration: const InputDecoration(
                labelText: 'Frequency',
                border: OutlineInputBorder(),
              ),
              items: Frequency.values
                  .map(
                    (freq) => DropdownMenuItem(
                      value: freq,
                      child: Text(
                        freq.name[0].toUpperCase() + freq.name.substring(1),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _frequency = value;
                  });
                }
              },
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveExpense,
                  child: const Text('Save'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
