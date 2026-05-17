import 'package:flutter/foundation.dart';

import '../../core/errors/restaurant_exceptions.dart';
import '../../core/utils/id_generator.dart';
import '../../data/menu_repository.dart';
import '../../data/table_repository.dart';
import '../../domain/entities/menu_item.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/order_item.dart';
import '../../domain/entities/restaurant_table.dart';
import '../../domain/enums/order_status.dart';
import '../../domain/patterns/observer/kitchen_display_notifier.dart';
import '../../domain/patterns/observer/manager_dashboard_notifier.dart';
import '../../domain/patterns/observer/waiter_notifier.dart';

class RestaurantProvider extends ChangeNotifier {
  RestaurantProvider({
    required MenuRepository menuRepo,
    required TableRepository tableRepo,
  })  : _menuRepo = menuRepo,
        _tableRepo = tableRepo;

  final MenuRepository _menuRepo;
  final TableRepository _tableRepo;

  final List<Order> _orders = [];

  MenuRepository get menu => _menuRepo;
  List<RestaurantTable> get tables => _tableRepo.all;
  List<Order> get activeOrders =>
      _orders.where((o) => o.status != OrderStatus.billed).toList();

  // ---- Table lifecycle (delegates to State pattern) ----------------------

  void seatParty(RestaurantTable table, String partyName) {
    if (partyName.trim().isEmpty) {
      throw InvalidOrderException('Party name cannot be empty.');
    }
    table.seat(partyName.trim());
    notifyListeners();
  }

  void reserveTable(RestaurantTable table, String partyName) {
    if (partyName.trim().isEmpty) {
      throw InvalidOrderException('Party name cannot be empty.');
    }
    table.reserve(partyName.trim());
    notifyListeners();
  }

  void requestBill(RestaurantTable table) {
    table.requestBill();
    notifyListeners();
  }

  void clearTable(RestaurantTable table) {
    table.clear();
    notifyListeners();
  }

  // ---- Order lifecycle ---------------------------------------------------

  Order startOrder({
    required RestaurantTable table,
    required String waiterId,
  }) {
    final order = Order(
      id: IdGenerator.instance.next('ORD'),
      tableId: table.id,
      waiterId: waiterId,
    );
    // Attach default observers (Open/Closed: add new types here only).
    order.attach(WaiterNotifier());
    order.attach(ManagerDashboardNotifier());
    order.attach(KitchenDisplayNotifier());
    _orders.add(order);
    notifyListeners();
    return order;
  }

  void addItemToOrder(Order order, MenuItem item, {int quantity = 1, String note = ''}) {
    if (quantity <= 0) {
      throw InvalidOrderException('Quantity must be greater than zero.');
    }
    order.addItem(OrderItem(
      id: IdGenerator.instance.next('OLI'),
      menuItem: item,
      quantity: quantity,
      note: note,
    ));
    notifyListeners();
  }

  void removeItemFromOrder(Order order, String itemId) {
    order.removeItem(itemId);
    notifyListeners();
  }

  Order orderById(String id) => _orders.firstWhere((o) => o.id == id);

  List<Order> ordersForTable(String tableId) =>
      _orders.where((o) => o.tableId == tableId).toList();

  /// Called by the BillingProvider after a bill is settled — keeps
  /// state-mutation responsibility in the domain provider.
  void markOrderBilled(Order order) {
    order.updateStatus(OrderStatus.billed);
    notifyListeners();
  }
}
