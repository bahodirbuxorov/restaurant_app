import 'menu_item_decorator.dart';

/// Tags a dish with an allergen warning visible to the kitchen and waiter.
/// No price change — pure annotation.
class AllergenFlagDecorator extends MenuItemDecorator {
  AllergenFlagDecorator(super.wrapped, {required this.allergen})
      : super(suffix: '⚠ contains $allergen');

  final String allergen;

  @override
  List<String> get allergens => [...wrapped.allergens, allergen];
}
