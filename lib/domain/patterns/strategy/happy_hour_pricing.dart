import '../../entities/order.dart';
import 'pricing_strategy.dart';

class HappyHourPricing extends PricingStrategy {
  const HappyHourPricing({this.discountFraction = 0.20});

  final double discountFraction;

  @override
  String get name => 'Happy Hour (-20%)';

  @override
  double calculateTotal(Order order) =>
      order.subtotal * (1 - discountFraction);
}
