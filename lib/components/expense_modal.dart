import 'package:flutter/material.dart';
import 'package:runway/components/schedule_input.dart';
import 'package:runway/models/database.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/dialogs.dart';

class ExpenseModal extends StatefulWidget {
  final Expense expense;
  final Future<void> Function()? onDelete;

  const ExpenseModal({super.key, required this.expense, this.onDelete});

  @override
  State<ExpenseModal> createState() => _ExpenseModalState();
}

class _ExpenseModalState extends State<ExpenseModal> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _amountController;
  late RecurringDate _schedule;

  bool _isDirty = false;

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

  Future<bool> _submit() async {
    if (!_isDirty) return true;
    if (!_formKey.currentState!.validate()) return false;

    // Update expense
    widget.expense.name = _nameController.text.trim();
    widget.expense.amount = double.parse(_amountController.text.trim());
    widget.expense.schedule = _schedule;

    // Save to database
    await Database.expenses.save(widget.expense);
    return true;
  }

  Future<void> _delete() async {
    if (await Dialogs.confirmDeletion(context, widget.expense.name)) {
      await widget.onDelete!();
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _submit() && context.mounted) {
          Navigator.pop(context);
          return;
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingL).add(
          EdgeInsets.only(
            bottom: media.viewPadding.bottom + media.viewInsets.bottom,
          ),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: _nameController.text.isEmpty,
                decoration: AppTheme.buildInputDecoration(
                  context,
                  labelText: 'Name',
                  prefixIcon: Icon(
                    Icons.wallet,
                    color: AppColors.of(context).textSecondary,
                  ),
                ),
                onChanged: (_) => _isDirty = true,
                validator: (value) {
                  if (_isDirty && (value == null || value.isEmpty)) {
                    return 'You must enter a name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppTheme.spacingM),
              TextFormField(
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
                onChanged: (_) => _isDirty = true,
                validator: (value) {
                  final amount = double.tryParse(value ?? '0');
                  if (_isDirty && (amount == null || amount <= 0)) {
                    return 'Enter a valid amount.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppTheme.spacingM),
              ScheduleInput(
                value: _schedule,
                onChanged: (value) => setState(() {
                  _isDirty = true;
                  _schedule = value;
                }),
              ),
              if (widget.onDelete != null)
                const SizedBox(height: AppTheme.spacingM),
              if (widget.onDelete != null)
                TextButton(
                  onPressed: _delete,
                  child: Text(
                    'Delete',
                    style: TextStyle(
                      color: AppColors.negative,
                      fontSize: AppTheme.fontSizeL,
                    ),
                  ),
                ),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'Saves on close',
                style: TextStyle(
                  color: AppColors.of(context).textTertiary,
                  fontSize: AppTheme.fontSizeM,
                  fontWeight: AppTheme.fontWeightMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
