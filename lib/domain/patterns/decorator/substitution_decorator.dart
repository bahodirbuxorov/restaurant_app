import 'menu_item_decorator.dart';

class SubstitutionDecorator extends MenuItemDecorator {
  SubstitutionDecorator(
    super.wrapped, {
    required this.original,
    required this.replacement,
    double priceDelta = 0,
  }) : super(suffix: '$original → $replacement', extra: priceDelta);

  final String original;
  final String replacement;
}
