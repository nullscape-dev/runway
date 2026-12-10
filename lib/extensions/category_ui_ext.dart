import 'package:material_ui/material_ui.dart';
import 'package:runway/models/category.dart';

extension CategoryUiExt on Category {
  IconData get icon => switch (this) {
    Category.none => Icons.attach_money,
    Category.housing => Icons.home,
    Category.utilities => Icons.bolt,
    Category.transport => Icons.directions_car,
    Category.health => Icons.medication,
    Category.food => Icons.fastfood,
    Category.shopping => Icons.shopping_cart,
    Category.pets => Icons.pets,
    Category.entertainment => Icons.live_tv,
    Category.subscriptions => Icons.subscriptions,
    Category.debt => Icons.credit_card,
    Category.savings => Icons.savings,
  };
}
