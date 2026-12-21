import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:runway/models/account.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/formats.dart';

class PaycheckPicker extends StatelessWidget {
  static const int paycheckCount = 5;
  static const double _markerSize = 20;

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
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        _buildDividers(context),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (int i = 0; i < paycheckCount; i++)
              Expanded(
                child: _buildItem(
                  context,
                  label: i == 0
                      ? 'Today'
                      : Formats.date(account.getPaycheckStart(i)),
                  index: i,
                ),
              ),
          ],
        ),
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
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppTheme.fontSizeS,
              color: context.accents.onPositiveSecondary,
            ),
          ),
          SizedBox(height: AppTheme.spacingXXS),
          Container(
            width: _markerSize,
            height: _markerSize,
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

  Widget _buildDividers(BuildContext context) {
    return SizedBox(
      height: _markerSize,
      child: Row(
        children: [
          // Each divider spans two marker centers, leaving half a slot at each edge.
          const Spacer(),
          for (int i = 1; i < paycheckCount; i++)
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacingM,
                ),
                child: Container(height: 2, color: context.accents.onPositive),
              ),
            ),
          const Spacer(),
        ],
      ),
    );
  }
}
