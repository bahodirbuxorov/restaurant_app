import '../../core/utils/formatters.dart';

/// Abstract root of the menu hierarchy. Acts as the COMPONENT in the
/// Composite pattern (see [combo_meal.dart]) and as the wrapped type
/// of the Decorator pattern (see [menu_item_decorator.dart]).
abstract class MenuItem {
  MenuItem({
    required this.id,
    required this.name,
    required this.basePrice,
    this.allergens = const [],
  });

  final String id;
  final String name;
  final double basePrice;
  final List<String> allergens;

  /// Polymorphic price hook — overridden by Decorator wrappers and the
  /// Composite ComboMeal.
  double get price => basePrice;

  /// Polymorphic kitchen routing — used by Scenario E (multi-screen kitchen).
  String get kitchenStation;

  /// Human-readable category label (used by reports for the revenue split).
  String get category;

  String get displayLine => '$name  ${Formatters.money(price)}';

  /// Encapsulated, read-only summary used by the Singleton order log.
  Map<String, Object?> toLogEntry() => {
        'id': id,
        'name': name,
        'category': category,
        'price': price,
      };
}

class Starter extends MenuItem {
  Starter({required super.id, required super.name, required super.basePrice, super.allergens});

  @override
  String get kitchenStation => 'cold';
  @override
  String get category => 'Starter';
}

class MainCourse extends MenuItem {
  MainCourse({required super.id, required super.name, required super.basePrice, super.allergens});

  @override
  String get kitchenStation => 'hot';
  @override
  String get category => 'Main';
}

class Dessert extends MenuItem {
  Dessert({required super.id, required super.name, required super.basePrice, super.allergens});

  @override
  String get kitchenStation => 'dessert';
  @override
  String get category => 'Dessert';
}

class Beverage extends MenuItem {
  Beverage({required super.id, required super.name, required super.basePrice, super.allergens});

  @override
  String get kitchenStation => 'bar';
  @override
  String get category => 'Beverage';
}
