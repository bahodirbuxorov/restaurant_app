import '../../enums/order_status.dart';
import 'kitchen_command.dart';

class CancelOrderCommand extends KitchenCommand {
  CancelOrderCommand(super.order);

  OrderStatus _previous = OrderStatus.draft;

  @override
  String get label => 'Cancel order ${order.id}';

  @override
  void execute() {
    _previous = order.status;
    order.updateStatus(OrderStatus.cancelled);
  }

  @override
  void undo() {
    order.updateStatus(_previous);
  }
}
