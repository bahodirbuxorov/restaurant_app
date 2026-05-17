import 'package:flutter/foundation.dart';

import '../../core/utils/id_generator.dart';
import '../../data/order_history_log.dart';
import '../../domain/entities/bill.dart';
import '../../domain/entities/order.dart';
import '../../domain/patterns/strategy/pricing_strategy.dart';
import '../../domain/patterns/strategy/standard_pricing.dart';
import 'restaurant_provider.dart';

class BillingProvider extends ChangeNotifier {
  BillingProvider({required RestaurantProvider restaurant})
      : _restaurant = restaurant;

  final RestaurantProvider _restaurant;

  PricingStrategy _activeStrategy = const StandardPricing();
  PricingStrategy get activeStrategy => _activeStrategy;

  void setStrategy(PricingStrategy next) {
    _activeStrategy = next;
    notifyListeners();
  }

  Bill buildBill(Order order, {double tipPercent = 0.0}) {
    return Bill(
      id: IdGenerator.instance.next('BILL'),
      order: order,
      strategy: _activeStrategy,
      tipPercent: tipPercent,
    );
  }

  /// Settles the bill and appends the order to the Singleton log.
  void settle(Bill bill, {required String cashierId}) {
    OrderHistoryLog.instance.append(
      order: bill.order,
      staffId: cashierId,
      total: bill.grandTotal,
      pricingStrategy: bill.strategy.name,
    );
    _restaurant.markOrderBilled(bill.order);
    notifyListeners();
  }
}
