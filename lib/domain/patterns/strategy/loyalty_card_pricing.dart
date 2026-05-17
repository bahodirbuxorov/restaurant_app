import '../../entities/order.dart';
import 'pricing_strategy.dart';

/// 10% off the subtotal AND the cheapest beverage is free.
class LoyaltyCardPricing extends PricingStrategy {
  const LoyaltyCardPricing();

  @override
  String get name => 'Loyalty Card (-10% + free drink)';

  @override
  double calculateTotal(Order order) {
    final discounted = order.subtotal * 0.90;

    // Find the cheapest beverage line to comp.
    final beverages = order.items
        .where((i) => i.menuItem.category == 'Beverage')
        .map((i) => i.menuItem.price)
        .toList();
    if (beverages.isEmpty) return discounted;
    beverages.sort();
    final freeDrink = beverages.first;
    final total = discounted - freeDrink;
    return total < 0 ? 0 : total;
  }
}
