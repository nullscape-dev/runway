import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:runway/components/content_sheet.dart';
import 'package:runway/components/money_form_field.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/components/runway_scaffold.dart';
import 'package:runway/components/schedule_input.dart';
import 'package:runway/components/settings_group.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/app_settings.dart';
import 'package:runway/models/database.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/dialogs.dart';

class AccountView extends StatefulWidget {
  final Account account;
  final bool isNewAccount;
  final Future<int> Function()? countAccounts;

  const AccountView({
    super.key,
    required this.account,
    this.isNewAccount = false,
    this.countAccounts,
  });

  @override
  State<AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<AccountView> {
  final _formKey = GlobalKey<FormState>();
  late final Account _account;
  late final TextEditingController _nameController;
  late final TextEditingController _incomeController;
  late final TextEditingController _bufferController;
  late final Future<int> _accountCountFuture;
  bool _isSaving = false;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _account = _copyAccount(widget.account);
    _accountCountFuture = Future<int>.sync(
      () => widget.countAccounts?.call() ?? Database.accounts.count(),
    );
    _nameController = TextEditingController(text: _account.name);
    _incomeController = TextEditingController(
      text: _account.income.toStringAsFixed(2),
    );
    _bufferController = TextEditingController(
      text: _account.buffer.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _incomeController.dispose();
    _bufferController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !_isDeleting) _save();
      },
      child: RunwayScaffold(
        view: RunwayView.accounts,
        navigationButton: NavigationButton.back,
        title: _account.name,
        background: context.accents.positive,
        isLoading: _isSaving || _isDeleting,
        body: Padding(
          padding: const EdgeInsets.only(top: AppTheme.spacingS),
          child: ContentSheet(
            child: Column(
              children: [
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppTheme.spacingL),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SettingsGroup(
                            header: 'ACCOUNT',
                            children: [
                              TextFormField(
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                decoration: AppTheme.buildInputDecoration(
                                  context,
                                  labelText: 'Account Name',
                                  prefixIcon: Icon(
                                    Icons.account_balance,
                                    color: context.colors.secondary,
                                  ),
                                ),
                                validator: (value) =>
                                    value == null || value.trim().isEmpty
                                    ? 'Enter an account name'
                                    : null,
                              ),
                            ],
                          ),
                          SettingsGroup(
                            header: 'PAYCHECK',
                            children: [
                              ScheduleInput(
                                value: _account.paySchedule,
                                onChanged: (value) => setState(() {
                                  _account.paySchedule = value;
                                }),
                              ),
                              const SizedBox(height: AppTheme.spacingM),
                              MoneyFormField(
                                controller: _incomeController,
                                label: 'Expected Income',
                              ),
                            ],
                          ),
                          SettingsGroup(
                            header: 'TARGET BALANCE',
                            children: [
                              MoneyFormField(
                                controller: _bufferController,
                                label: 'Minimum Balance',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (!widget.isNewAccount)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.spacingL,
                      0,
                      AppTheme.spacingL,
                      AppTheme.spacingL,
                    ),
                    child: FutureBuilder<int>(
                      future: _accountCountFuture,
                      builder: (context, snapshot) {
                        final canDelete = (snapshot.data ?? 0) > 1;
                        return SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: canDelete && !_isSaving && !_isDeleting
                                ? _delete
                                : null,
                            style: AppTheme.buildButtonStyle(
                              color: canDelete
                                  ? context.accents.negative
                                  : context.colors.tertiary,
                            ),
                            child: Text(
                              'Delete Account',
                              style: TextStyle(
                                color: canDelete
                                    ? context.accents.onNegative
                                    : context.colors.secondary,
                                fontSize: AppTheme.fontSizeM,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    _account
      ..name = _nameController.text.trim()
      ..income = double.tryParse(_incomeController.text) ?? 0
      ..buffer = double.tryParse(_bufferController.text) ?? 0;

    try {
      final accountState = context.read<AccountState>();
      await Database.accounts.save(_account);
      if (!widget.isNewAccount && accountState.current.id == _account.id) {
        accountState.swap(_account, force: true);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Could not save this account.'),
            backgroundColor: context.accents.negative,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await Dialogs.confirmDeletion(
      context,
      _account.name,
      message: 'This will also delete all bills in this account.',
    );
    if (!confirmed || !mounted) return;

    final accountState = context.read<AccountState>();
    final accounts = await Database.accounts.all();
    if (accounts.length <= 1) {
      if (mounted) {
        await Dialogs.alert(
          context,
          'Cannot delete account',
          'Runway needs at least one account.',
        );
      }
      return;
    }
    final isCurrent = accountState.current.id == _account.id;
    setState(() => _isDeleting = true);
    try {
      await Database.accounts.delete(_account.id);
      if (isCurrent) {
        final replacement = accounts.firstWhere(
          (account) => account.id != _account.id,
        );
        accountState.swap(replacement, force: true);
        AppSettings.defaultAccountId = replacement.id;
        await AppSettings.save();
      }
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: const Text('Could not delete this account.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  Account _copyAccount(Account source) {
    final schedule = RecurringDate()
      ..origin = source.paySchedule.origin
      ..period = source.paySchedule.period;
    return Account(buffer: source.buffer, income: source.income)
      ..id = source.id
      ..name = source.name
      ..paySchedule = schedule;
  }
}
