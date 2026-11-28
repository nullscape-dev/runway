import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:runway/extensions/premium_context_ext.dart';
import 'package:runway/components/color_set_picker.dart';
import 'package:runway/components/content_sheet.dart';
import 'package:runway/components/privacy_and_terms.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/components/runway_scaffold.dart';
import 'package:runway/components/settings_group.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/app_settings.dart';
import 'package:runway/models/color_set_provider.dart';
import 'package:runway/models/database.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  @override
  Widget build(BuildContext context) {
    final colors = context.watch<ColorSetProvider>();

    return RunwayScaffold(
      view: RunwayView.settings,
      navigationButton: NavigationButton.back,
      title: 'Settings',
      background: context.accents.positive,
      body: Padding(
        padding: const EdgeInsets.only(top: AppTheme.spacingS),
        child: ContentSheet(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(AppTheme.spacingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (context.premium.isActiveLazy())
                  SettingsGroup(
                    header: 'COLORS',
                    children: [
                      ColorSetPicker(
                        pickedIndex: colors.index,
                        onPicked: (index) async {
                          colors.swap(index);
                          await colors.save();
                        },
                      ),
                    ],
                  ),
                SettingsGroup(
                  header: 'DATA',
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _export,
                        style: AppTheme.buildButtonStyle(
                          color: context.accents.positive,
                        ),
                        child: Text(
                          'Export',
                          style: TextStyle(
                            color: context.accents.onPositive,
                            fontSize: AppTheme.fontSizeM,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: AppTheme.spacingM),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _import,
                        style: AppTheme.buildButtonStyle(
                          color: context.accents.positive,
                        ),
                        child: Text(
                          'Import',
                          style: TextStyle(
                            color: context.accents.onPositive,
                            fontSize: AppTheme.fontSizeM,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                PrivacyAndTerms(color: context.colors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _export() async {
    try {
      final timestamp = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final filename = 'backup.$timestamp.runway';
      final bytes = utf8.encode(await Database.exportJson());

      final path = await FilePicker.saveFile(
        dialogTitle: 'Export Backup',
        fileName: filename,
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
              style: TextStyle(color: context.accents.onNegative),
            ),
            backgroundColor: context.accents.negative,
          ),
        );
      }
    }
  }

  Future<void> _import() async {
    final accountState = context.read<AccountState>();
    try {
      final file = await FilePicker.pickFile(
        dialogTitle: 'Import Backup',
        type: FileType.custom,
        allowedExtensions: ['runway'],
      );
      if (file == null) return;

      final json = utf8.decode(await file.readAsBytes());
      await Database.importJson(json);

      accountState.swap(await AppSettings.findDefaultAccount(), force: true);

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
              style: TextStyle(color: context.accents.onNegative),
            ),
            backgroundColor: context.accents.negative,
          ),
        );
      }
    }
  }
}
