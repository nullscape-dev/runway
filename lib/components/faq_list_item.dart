import 'package:material_ui/material_ui.dart';
import 'package:runway/style/app_theme.dart';

class FaqListItem extends StatefulWidget {
  final String question;
  final String answer;
  final bool isFirst;

  const FaqListItem({
    super.key,
    required this.question,
    required this.answer,
    this.isFirst = false,
  });

  @override
  State<FaqListItem> createState() => _FaqListItemState();
}

class _FaqListItemState extends State<FaqListItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingL,
        vertical: AppTheme.spacingM,
      ).copyWith(top: widget.isFirst ? AppTheme.spacingL : AppTheme.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.question,
                    style: TextStyle(
                      fontSize: AppTheme.fontSizeXL,
                      fontWeight: AppTheme.fontWeightBold,
                    ),
                  ),
                ),
                Icon(
                  _isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                ),
              ],
            ),
          ),
          if (_isExpanded)
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppTheme.spacingM),
              child: Text(
                widget.answer,
                style: TextStyle(fontSize: AppTheme.fontSizeL),
              ),
            ),
        ],
      ),
    );
  }
}
