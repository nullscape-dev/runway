import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:runway/components/content_sheet.dart';
import 'package:runway/components/privacy_and_terms.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/components/runway_scaffold.dart';
import 'package:runway/components/schedule_input.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/app_settings.dart';
import 'package:runway/models/database.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  late TextEditingController _bufferController;
  bool _reload = true;

  @override
  void initState() {
    _bufferController = TextEditingController();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AccountState>();

    if (_reload) {
      _bufferController.text = state.current.buffer.toStringAsFixed(2);
      _reload = false;
    }

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) return;
        await _save(state);
      },
      child: RunwayScaffold(
        view: RunwayView.settings,
        navigationButton: NavigationButton.back,
        title: 'Settings',
        background: AppColors.positive,
        body: Padding(
          padding: const EdgeInsets.only(top: AppTheme.spacingS),
          child: ContentSheet(
            child: Padding(
              padding: EdgeInsets.all(AppTheme.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildGroup(state, 'PAYCHECK', [
                    ScheduleInput(
                      value: state.current.paySchedule,
                      onChanged: (value) => setState(() {
                        state.current.paySchedule = value;
                      }),
                    ),
                  ]),
                  _buildGroup(state, 'TARGET BALANCE', [
                    TextFormField(
                      controller: _bufferController,
                      decoration: AppTheme.buildInputDecoration(
                        context,
                        labelText: 'Minimum Balance',
                        prefixIcon: Icon(
                          Icons.attach_money,
                          color: AppColors.of(context).textSecondary,
                        ),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (value) {
                        final amount = double.tryParse(value ?? '0');
                        if ((amount == null || amount <= 0)) {
                          return 'Enter a valid amount.';
                        }
                        return null;
                      },
                    ),
                  ]),
                  _buildGroup(state, 'DATA', [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _export(state),
                        style: ButtonStyle(
                          backgroundColor: WidgetStateProperty.all<Color>(
                            AppColors.positive,
                          ),
                        ),
                        child: const Text(
                          'Export',
                          style: TextStyle(
                            color: AppColorsDark.textPrimary,
                            fontSize: AppTheme.fontSizeM,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: AppTheme.spacingM),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _import(state),
                        style: ButtonStyle(
                          backgroundColor: WidgetStateProperty.all<Color>(
                            AppColors.positive,
                          ),
                        ),
                        child: const Text(
                          'Import',
                          style: TextStyle(
                            color: AppColorsDark.textPrimary,
                            fontSize: AppTheme.fontSizeM,
                          ),
                        ),
                      ),
                    ),
                  ]),
                  Spacer(),
                  PrivacyAndTerms(color: AppColors.of(context).textPrimary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGroup(AccountState state, String header, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          header,
          style: TextStyle(
            fontSize: AppTheme.fontSizeM,
            fontWeight: AppTheme.fontWeightMedium,
            letterSpacing: 1.5,
            color: AppColors.positive,
          ),
        ),
        SizedBox(height: AppTheme.spacingM),
        ...children,
        SizedBox(height: AppTheme.spacingXL),
      ],
    );
  }

  Future<void> _save(AccountState state) async {
    state.current.buffer = double.tryParse(_bufferController.text) ?? 0;
    await state.save();
  }

  Future<void> _export(AccountState state) async {
    try {
      await _save(state);

      final timestamp = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final filename = 'backup.$timestamp.runway';
      final bytes = utf8.encode(await Database.exportJson());

      String? path = await FilePicker.platform.saveFile(
        dialogTitle: 'Export Backup',
        fileName: filename,
        type: FileType.custom,
        allowedExtensions: ['runway'],
        bytes: bytes,
      );

      if (path != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exported your data successfully.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to export your data.',
              style: TextStyle(color: AppColorsDark.textPrimary),
            ),
            backgroundColor: AppColors.negative,
          ),
        );
      }
    }
  }

  Future<void> _import(AccountState state) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        dialogTitle: 'Import Backup',
        type: FileType.custom,
        allowedExtensions: ['runway'],
      );
      if (result == null) return;

      final file = File(result.files.single.path!);
      final json = await file.readAsString(encoding: utf8);
      await Database.importJson(json);

      _reload = true;
      state.swap(await AppSettings.findDefaultAccount(), force: true);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Restored your data successfully.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to restore your data.',
              style: TextStyle(color: AppColorsDark.textPrimary),
            ),
            backgroundColor: AppColors.negative,
          ),
        );
      }
    }
  }
}
