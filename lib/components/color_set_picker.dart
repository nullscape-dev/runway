import 'package:material_ui/material_ui.dart';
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
    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        crossAxisSpacing: AppTheme.spacingM,
        mainAxisSpacing: AppTheme.spacingM,
        childAspectRatio: 1.0,
      ),
      itemCount: ColorSet.values.length,
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () {
            SystemSound.play(SystemSoundType.click);
            onPicked(index);
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.spacingXXS),
              border: index == pickedIndex
                  ? Border.all(color: context.colors.primary, width: 2)
                  : null,
              gradient: ColorSet.values[index].gradient,
            ),
          ),
        );
      },
    );
  }
}
