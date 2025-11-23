import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:runway/components/schedule_input.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/expenses.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';

class ExpenseView extends StatefulWidget {
  final Expense expense;

  const ExpenseView({super.key, required this.expense});

  @override
  State<ExpenseView> createState() => _ExpenseViewState();
}

class _ExpenseViewState extends State<ExpenseView> {
  late TextEditingController _nameController;
  late TextEditingController _amountController;
  late RecurringDate _schedule;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.expense.name);
    _amountController = TextEditingController(
      text: widget.expense.amount > 0 ? widget.expense.amount.toString() : '',
    );
    _schedule = widget.expense.schedule;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<({bool valid, String message})> _saveExpense() async {
    // Validate
    final isNew = widget.expense.id == Isar.autoIncrement;
    if (_nameController.text.trim().isEmpty) {
      return (valid: isNew, message: isNew ? '' : 'Please enter a valid name.');
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      return (
        valid: isNew,
        message: isNew ? '' : 'Please enter a valid amount',
      );
    }

    // Update expense
    widget.expense.name = _nameController.text.trim();
    widget.expense.amount = amount;
    widget.expense.schedule = _schedule;

    // Save to database
    await Expenses.save(widget.expense);
    return (valid: true, message: 'Saved your expense.');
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
                style: TextStyle(color: AppColors.negative),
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
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;

        final result = await _saveExpense();
        if (context.mounted) {
          if (result.message.isNotEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  result.message,
                  style: TextStyle(color: AppColorsDark.primary),
                ),
                backgroundColor: result.valid
                    ? AppColors.positive
                    : AppColors.negative,
                duration: Duration(milliseconds: result.valid ? 1500 : 2000),
              ),
            );
          }

          if (result.valid) {
            Navigator.pop(context);
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.expense.name.isEmpty ? 'New Expense' : widget.expense.name,
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          child: Column(
            children: [
              TextField(
                controller: _nameController,
                decoration: AppTheme.buildInputDecoration(
                  context,
                  labelText: 'Expense Name',
                  prefixIcon: Icon(
                    Icons.wallet,
                    color: AppColors.of(context).textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingM),
              TextField(
                controller: _amountController,
                decoration: AppTheme.buildInputDecoration(
                  context,
                  labelText: 'Amount',
                  prefixIcon: Icon(
                    Icons.attach_money,
                    color: AppColors.of(context).textSecondary,
                  ),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: AppTheme.spacingM),
              ScheduleInput(
                value: _schedule,
                onChanged: (value) => setState(() {
                  _schedule = value;
                }),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _deleteExpense,
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all<Color>(
                        AppColors.negative,
                      ),
                    ),
                    child: const Text(
                      'Delete',
                      style: TextStyle(color: AppColorsDark.textPrimary),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
