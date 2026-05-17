import '../../entities/order.dart';

/// OBSERVER pattern.
///
/// Anything that wants to react to an order's status change implements
/// this interface and attaches itself to an [Order]. New observer types
/// can be added with zero changes to [Order] (Open/Closed).
abstract class OrderObserver {
  void onOrderStatusChanged(Order order);
}
