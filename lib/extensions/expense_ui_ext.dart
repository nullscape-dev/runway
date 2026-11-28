import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:runway/models/category.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/premium.dart';

extension ExpenseUiExt on Expense {
  /// Returns this expense's category for premium users, or the default.
  Category tryGetCategory(BuildContext context) {
    if (context.watch<Premium>().isActiveLazy()) return category;
    return Category.none;
  }
}
