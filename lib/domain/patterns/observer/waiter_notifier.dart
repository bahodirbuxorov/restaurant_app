import '../../entities/order.dart';
import 'notification_log.dart';
import 'order_observer.dart';

class WaiterNotifier implements OrderObserver {
  @override
  void onOrderStatusChanged(Order order) {
    NotificationLog.instance.publish(
      'Waiter',
      'Order ${order.id} → ${order.status.label} (Table ${order.tableId})',
    );
  }
}
