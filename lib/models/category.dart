import 'package:material_ui/material_ui.dart';

enum Category {
  none(Icons.attach_money),
  housing(Icons.home),
  utilities(Icons.bolt),
  transport(Icons.directions_car),
  health(Icons.medication),
  food(Icons.fastfood),
  shopping(Icons.store),
  pets(Icons.pets),
  entertainment(Icons.live_tv),
  subscriptions(Icons.subscriptions),
  debt(Icons.credit_card),
  savings(Icons.savings);

  final IconData icon;
  String get displayName => name[0].toUpperCase() + name.substring(1);

  const Category(this.icon);

  static Category parse(String? str, {Category fallback = Category.none}) {
    if (str == null) return fallback;
    return Category.values.firstWhere(
      (e) => e.name == str.toLowerCase(),
      orElse: () => fallback,
    );
  }
}
