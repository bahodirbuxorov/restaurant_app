import 'menu_item.dart';

/// COMPOSITE pattern.
///
/// A combo (e.g. "Burger + Fries + Drink") behaves exactly like a single
/// [MenuItem] — clients call `.price`, `.category`, `.allergens` without
/// caring whether they hold a leaf or a composite.
class ComboMeal extends MenuItem {
  ComboMeal({
    required super.id,
    required super.name,
    required this.children,
    this.discount = 0.0,
  }) : super(
          basePrice: 0,
          allergens: _mergeAllergens(children),
        );

  final List<MenuItem> children;

  /// A fixed monetary discount applied to the sum of children, e.g. £2 off.
  final double discount;

  @override
  double get price {
    final raw = children.fold<double>(0, (sum, child) => sum + child.price);
    final discounted = raw - discount;
    return discounted < 0 ? 0 : discounted;
  }

  /// Combos are routed by their constituent items, not as a unit. The
  /// "primary" station is the one most items belong to — handy for the
  /// kitchen master view.
  @override
  String get kitchenStation {
    final counts = <String, int>{};
    for (final child in children) {
      counts.update(child.kitchenStation, (v) => v + 1, ifAbsent: () => 1);
    }
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  @override
  String get category => 'Combo';

  static List<String> _mergeAllergens(List<MenuItem> items) {
    final set = <String>{};
    for (final item in items) {
      set.addAll(item.allergens);
    }
    return set.toList(growable: false);
  }
}
