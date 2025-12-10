import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:runway/models/window.dart';
import 'package:runway/style/app_theme.dart';

class WindowPills extends StatelessWidget {
  final Window initialValue;
  final Window value;
  final ValueChanged<Window> onChanged;

  const WindowPills({
    super.key,
    required this.initialValue,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildPill(Window.current, 'Today'),
        SizedBox(width: AppTheme.spacingS),
        _buildPill(Window.nextPaycheck, 'Next Paycheck'),
        SizedBox(width: AppTheme.spacingS),
        _buildPill(Window.thisMonth, 'This Month'),
      ],
    );
  }

  Widget _buildPill(Window window, String label) {
    final isSelected = value == window;

    return GestureDetector(
      onTap: () {
        SystemSound.play(SystemSoundType.click);
        if (!isSelected) {
          onChanged(window);
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppTheme.spacingM,
          vertical: AppTheme.spacingXS,
        ),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          border: Border.all(color: Colors.white, width: 1.4),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white,
            fontSize: AppTheme.fontSizeM,
            fontWeight: AppTheme.fontWeightMedium,
          ),
        ),
      ),
    );
  }
}
