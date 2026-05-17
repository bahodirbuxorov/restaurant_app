import '../../entities/menu_item.dart';

/// DECORATOR pattern.
///
/// Wraps a [MenuItem] and adds behaviour (extra cost, allergen flag,
/// substitution note) without subclassing the menu hierarchy.
/// Decorators can be nested: AllergenFlag(ExtraTopping(SideSub(Burger))).
abstract class MenuItemDecorator extends MenuItem {
  MenuItemDecorator(this.wrapped, {required String suffix, double extra = 0})
      : _extra = extra,
        super(
          id: '${wrapped.id}+${wrapped.id.hashCode ^ suffix.hashCode}',
          name: '${wrapped.name} • $suffix',
          basePrice: wrapped.basePrice,
          allergens: wrapped.allergens,
        );

  final MenuItem wrapped;
  final double _extra;

  @override
  double get price => wrapped.price + _extra;

  @override
  String get kitchenStation => wrapped.kitchenStation;

  @override
  String get category => wrapped.category;
}
