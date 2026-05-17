import 'menu_item_decorator.dart';

class ExtraToppingDecorator extends MenuItemDecorator {
  ExtraToppingDecorator(
    super.wrapped, {
    required this.topping,
    required double price,
  }) : super(suffix: '+ $topping', extra: price);

  final String topping;
}
