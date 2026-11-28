import 'package:material_ui/material_ui.dart';
import 'package:runway/extensions/premium_context_ext.dart';
import 'package:runway/components/money_form_field.dart';
import 'package:runway/components/schedule_input.dart';
import 'package:runway/models/category.dart';
import 'package:runway/models/database.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/dialogs.dart';

class ExpenseModal extends StatefulWidget {
  final Expense expense;
  final Future<void> Function() onDelete;
  final Future<void> Function() onClear;
  final Future<void> Function() onUnclear;

  const ExpenseModal({
    super.key,
    required this.expense,
    required this.onDelete,
    required this.onClear,
    required this.onUnclear,
  });

  @override
  State<ExpenseModal> createState() => _ExpenseModalState();
}

class _ExpenseModalState extends State<ExpenseModal> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _amountController;
  late bool _isClearedManually;
  late Category _category;
  RecurringDate? _schedule;

  late AppLifecycleListener _lifecycleListener;
  bool _isDirty = false;
  bool _resetClear = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.expense.name);
    _amountController = TextEditingController(
      text: widget.expense.amount.toStringAsFixed(2),
    );
    _schedule = widget.expense.schedule;
    _isClearedManually = widget.expense.isClearedManually;
    _category = widget.expense.category;

    _lifecycleListener = AppLifecycleListener(
      onInactive: _onLeave,
      onPause: _onLeave,
      onDetach: _onLeave,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _lifecycleListener.dispose();
    super.dispose();
  }

  Future<bool> _submit() async {
    if (!_isDirty) return true;
    if (!_formKey.currentState!.validate()) return false;

    // Update expense
    widget.expense.name = _nameController.text.trim();
    widget.expense.amount = double.parse(_amountController.text.trim());
    widget.expense.schedule = _schedule;
    widget.expense.isClearedManually = _isClearedManually;
    widget.expense.category = _category;

    // Reset lastClearedIndex if schedule changed
    if (_resetClear) {
      widget.expense.resetCleared();
    }

    // Save to database
    await Database.expenses.save(widget.expense);
    return true;
  }

  Future<void> _delete() async {
    if (await Dialogs.confirmDeletion(context, widget.expense.name)) {
      await widget.onDelete();
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  Future<void> _unclear() async {
    await widget.onUnclear();
    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _clear() async {
    await widget.onClear();
    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _onLeave() async {
    if (!mounted) return;
    await _submit();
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
                    color: context.colors.secondary,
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
              MoneyFormField(
                controller: _amountController,
                label: 'Amount',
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
              if (widget.expense.isOverdue) ..._buildOverdue(),
              if (!widget.expense.isOverdue) ..._buildExpense(context),
              Text(
                'Saves on close',
                style: TextStyle(
                  color: context.colors.tertiary,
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

  List<Widget> _buildOverdue() {
    return [
      const SizedBox(height: AppTheme.fontSizeXS),
      SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _clear,
          style: AppTheme.buildButtonStyle(color: context.accents.positive),
          child: Icon(
            Icons.paid_outlined,
            size: AppTheme.fontSizeL,
            color: context.accents.onPositive,
          ),
        ),
      ),
      const SizedBox(height: AppTheme.fontSizeL),
    ];
  }

  List<Widget> _buildExpense(BuildContext context) {
    return [..._buildFields(context), ..._buildActions()];
  }

  List<Widget> _buildFields(BuildContext context) {
    final isActive = context.premium.isActiveLazy();
    return [
      if (isActive)
        DropdownButtonFormField<Category>(
          initialValue: widget.expense.category,
          decoration: AppTheme.buildInputDecoration(
            context,
            labelText: 'Category',
            prefixIcon: Icon(Icons.schedule, color: context.colors.secondary),
          ),
          items: Category.values
              .map(
                (e) => DropdownMenuItem(value: e, child: Text(e.displayName)),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _isDirty = true;
                _category = value;
              });
            }
          },
        ),
      if (isActive) const SizedBox(height: AppTheme.spacingM),
      ScheduleInput(
        value: _schedule!,
        onChanged: (value) => setState(() {
          _isDirty = true;
          _resetClear = true;
          _schedule = value;
        }),
      ),
      const SizedBox(height: AppTheme.spacingM),
      DropdownButtonFormField<bool>(
        initialValue: widget.expense.isClearedManually,
        decoration: AppTheme.buildInputDecoration(
          context,
          labelText: 'Pay Mode',
          prefixIcon: Icon(
            Icons.check_circle_outline,
            color: context.colors.secondary,
          ),
        ),
        items: [
          DropdownMenuItem(value: false, child: Text('Automatic')),
          DropdownMenuItem(value: true, child: Text('Manual')),
        ],
        onChanged: (value) {
          if (value != null) {
            setState(() {
              _isDirty = true;
              _resetClear = true;
              _isClearedManually = value;
            });
          }
        },
      ),
      const SizedBox(height: AppTheme.spacingXL),
    ];
  }

  List<Widget> _buildActions() {
    if (widget.expense.isSaved) {
      return [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.spacingL),
          child: Opacity(
            opacity: _resetClear ? 0.15 : 1.0,
            child: Material(
              color: context.accents.positive,
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _resetClear ? null : _unclear,
                      child: SizedBox(
                        height: 40,
                        child: Icon(
                          Icons.replay,
                          size: AppTheme.fontSizeL,
                          color: context.accents.onPositive,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 2,
                    height: 40,
                    color: context.accents.onPositive.withValues(alpha: 0.1),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: _resetClear ? null : _clear,
                      child: SizedBox(
                        height: 40,
                        child: Icon(
                          Icons.paid_outlined,
                          size: AppTheme.fontSizeL,
                          color: context.accents.onPositive,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppTheme.spacingM),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _delete,
            style: AppTheme.buildButtonStyle(color: context.accents.negative),
            child: Text(
              'Delete',
              style: TextStyle(
                color: context.accents.onNegative,
                fontSize: AppTheme.fontSizeM,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppTheme.spacingL),
      ];
    } else {
      return [];
    }
  }
}
