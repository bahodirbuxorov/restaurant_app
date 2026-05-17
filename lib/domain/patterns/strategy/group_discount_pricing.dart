import '../../entities/order.dart';
import 'pricing_strategy.dart';

/// 15% off when the party is 6+ people.
class GroupDiscountPricing extends PricingStrategy {
  const GroupDiscountPricing({required this.partySize});

  final int partySize;

  @override
  String get name => 'Group (-15%)';

  @override
  double calculateTotal(Order order) {
    if (partySize < 6) return order.subtotal;
    return order.subtotal * 0.85;
  }
}
