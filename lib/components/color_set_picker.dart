import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/style/color_set.dart';

class ColorSetPicker extends StatelessWidget {
  final int pickedIndex;
  final Function(int index) onPicked;

  const ColorSetPicker({
    super.key,
    required this.pickedIndex,
    required this.onPicked,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < ColorSet.values.length; i++) ...[
          if (i > 0) SizedBox(width: AppTheme.spacingM),
          Expanded(
            child: GestureDetector(
              onTap: () {
                SystemSound.play(SystemSoundType.click);
                onPicked(i);
              },
              child: Container(
                height: AppTheme.spacingXXL,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppTheme.spacingXXS),
                  border: i == pickedIndex
                      ? BoxBorder.all(color: context.colors.primary, width: 2)
                      : null,
                  gradient: ColorSet.values[i].gradient,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
