enum Category {
  none,
  housing,
  utilities,
  transport,
  health,
  food,
  shopping,
  pets,
  entertainment,
  subscriptions,
  debt,
  savings;

  String get displayName => name[0].toUpperCase() + name.substring(1);

  static Category parse(String? str, {Category fallback = Category.none}) {
    if (str == null) return fallback;
    return Category.values.firstWhere(
      (e) => e.name == str.toLowerCase(),
      orElse: () => fallback,
    );
  }
}
