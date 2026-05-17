import '../../entities/order.dart';
import 'pricing_strategy.dart';

class StandardPricing extends PricingStrategy {
  const StandardPricing();

  @override
  String get name => 'Standard';

  @override
  double calculateTotal(Order order) => order.subtotal;
}
