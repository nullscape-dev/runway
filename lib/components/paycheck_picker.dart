import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/formats.dart';

class PaycheckPicker extends StatelessWidget {
  static const int paycheckCount = 5;

  final Account account;
  final int selected;
  final Function(int value) onChanged;

  const PaycheckPicker({
    super.key,
    required this.account,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < paycheckCount; i++) ...[
          _buildItem(
            context,
            label: i == 0
                ? 'Today'
                : Formats.date(getPaycheckStart(account, i)),
            index: i,
          ),
          if (i < paycheckCount - 1) _buildDivider(context),
        ],
      ],
    );
  }

  Widget _buildItem(
    BuildContext context, {
    required String label,
    required int index,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        SystemSound.play(SystemSoundType.click);
        if (selected != index) {
          onChanged(index);
        }
      },
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: AppTheme.fontSizeS,
              color: context.accents.onPositiveSecondary,
            ),
          ),
          SizedBox(height: AppTheme.spacingXXS),
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected == index ? context.accents.onPositive : null,
              border: Border.all(color: context.accents.onPositive, width: 2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          const SizedBox(height: 20.0),
          Container(
            width: double.infinity,
            height: 2,
            decoration: BoxDecoration(color: context.accents.onPositive),
          ),
        ],
      ),
    );
  }

  static DateTime getPaycheckStart(Account account, int index) {
    DateTime today = DateTimeExt.today();
    if (index == 0) {
      return today;
    } else {
      DateTime date = account.paySchedule.findAfter(today);
      date = account.paySchedule.period.step(date, index - 1);
      return date;
    }
  }

  static DateTime getPaycheckEnd(Account account, int index) {
    return getPaycheckStart(account, index + 1);
  }
}
