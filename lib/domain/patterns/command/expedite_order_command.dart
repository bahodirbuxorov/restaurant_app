import '../../enums/order_status.dart';
import 'kitchen_command.dart';

class ExpediteOrderCommand extends KitchenCommand {
  ExpediteOrderCommand(super.order);

  OrderStatus _previous = OrderStatus.draft;

  @override
  String get label => 'Expedite order ${order.id} (ready now)';

  @override
  void execute() {
    _previous = order.status;
    order.updateStatus(OrderStatus.ready);
  }

  @override
  void undo() {
    order.updateStatus(_previous);
  }
}
