import '../../entities/order.dart';
import '../../enums/order_status.dart';
import 'notification_log.dart';
import 'order_observer.dart';

class ManagerDashboardNotifier implements OrderObserver {
  @override
  void onOrderStatusChanged(Order order) {
    // Manager only cares about cancellations + completions.
    if (order.status == OrderStatus.cancelled ||
        order.status == OrderStatus.billed) {
      NotificationLog.instance.publish(
        'Manager',
        'Order ${order.id} closed as ${order.status.label}',
      );
    }
  }
}
