import '../../entities/order.dart';

/// STRATEGY pattern.
///
/// Interface for runtime-swappable pricing algorithms. Concrete strategies
/// (StandardPricing, HappyHourPricing, LoyaltyCardPricing, GroupDiscountPricing)
/// can be added without modifying the [Bill] class — satisfies Open/Closed.
abstract class PricingStrategy {
  const PricingStrategy();

  /// Short label shown in dropdowns/receipts.
  String get name;

  /// Returns the discounted subtotal for [order] before tax + tip.
  double calculateTotal(Order order);
}
