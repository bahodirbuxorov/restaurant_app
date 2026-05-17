import '../enums/order_status.dart';
import '../patterns/observer/order_observer.dart';
import 'order_item.dart';

/// Domain order. Also serves as the SUBJECT in the Observer pattern: when
/// its status changes, all attached [OrderObserver]s are notified.
class Order {
  Order({
    required this.id,
    required this.tableId,
    required this.waiterId,
    DateTime? createdAt,
    List<OrderItem>? items,
    OrderStatus status = OrderStatus.draft,
  })  : createdAt = createdAt ?? DateTime.now(),
        _items = List.of(items ?? const []),
        _status = status;

  final String id;
  final String tableId;
  final String waiterId;
  final DateTime createdAt;

  final List<OrderItem> _items;
  OrderStatus _status;

  // ---- Encapsulated mutators ---------------------------------------------

  List<OrderItem> get items => List.unmodifiable(_items);
  OrderStatus get status => _status;
  double get subtotal => _items.fold(0.0, (s, i) => s + i.lineTotal);
  bool get isEmpty => _items.isEmpty;

  void addItem(OrderItem item) {
    _assertModifiable();
    _items.add(item);
  }

  void removeItem(String itemId) {
    _assertModifiable();
    _items.removeWhere((i) => i.id == itemId);
  }

  /// Status transitions go through this single mutator so the Observer
  /// notification fires exactly once per change.
  void updateStatus(OrderStatus next) {
    if (_status == next) return;
    _status = next;
    _notify();
  }

  void _assertModifiable() {
    // Orders can only be modified before preparation begins (brief 1.3).
    final locked = _status != OrderStatus.draft && _status != OrderStatus.sentToKitchen;
    if (locked) {
      throw StateError('Order $id is locked in state ${_status.label}.');
    }
  }

  // ---- Observer pattern --------------------------------------------------

  final List<OrderObserver> _observers = [];

  void attach(OrderObserver observer) => _observers.add(observer);
  void detach(OrderObserver observer) => _observers.remove(observer);

  void _notify() {
    for (final observer in List<OrderObserver>.of(_observers)) {
      observer.onOrderStatusChanged(this);
    }
  }
}
