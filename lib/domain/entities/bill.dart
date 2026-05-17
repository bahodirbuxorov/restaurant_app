import '../patterns/strategy/pricing_strategy.dart';
import 'bill_line_item.dart';
import 'order.dart';
import 'order_item.dart';

/// Itemised bill produced from an [Order]. The pricing maths lives in
/// the injected [PricingStrategy] — the `Bill` class itself doesn't
/// change when new strategies are added (Open/Closed).
class Bill {
  Bill({
    required this.id,
    required this.order,
    required PricingStrategy strategy,
    this.tipPercent = 0.0,
    this.taxRate = 0.20,
  }) : _strategy = strategy;

  final String id;
  final Order order;
  final double tipPercent;
  final double taxRate;

  PricingStrategy _strategy;

  PricingStrategy get strategy => _strategy;

  /// Runtime strategy swap (brief 3b Pattern 3 requirement).
  void setStrategy(PricingStrategy next) => _strategy = next;

  List<BillLineItem> get lineItems => order.items
      .map((OrderItem i) => BillLineItem(
            description: i.menuItem.name + (i.note.isEmpty ? '' : ' (${i.note})'),
            unitPrice: i.menuItem.price,
            quantity: i.quantity,
          ))
      .toList(growable: false);

  double get discountedSubtotal => _strategy.calculateTotal(order);
  double get tax => discountedSubtotal * taxRate;
  double get tip => discountedSubtotal * tipPercent;
  double get grandTotal => discountedSubtotal + tax + tip;

  /// Splits the grand total evenly across [guests] guests. Tax/tip stay
  /// proportional — matches the brief's "split bills between guests".
  double perGuest(int guests) {
    if (guests <= 0) {
      throw ArgumentError('Guests must be greater than zero.');
    }
    return grandTotal / guests;
  }
}
