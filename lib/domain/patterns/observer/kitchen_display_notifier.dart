import '../../entities/order.dart';
import '../../enums/order_status.dart';
import 'notification_log.dart';
import 'order_observer.dart';

class KitchenDisplayNotifier implements OrderObserver {
  @override
  void onOrderStatusChanged(Order order) {
    if (order.status == OrderStatus.sentToKitchen ||
        order.status == OrderStatus.inPreparation ||
        order.status == OrderStatus.ready) {
      NotificationLog.instance.publish(
        'Kitchen',
        'Order ${order.id} now ${order.status.label}',
      );
    }
  }
}
