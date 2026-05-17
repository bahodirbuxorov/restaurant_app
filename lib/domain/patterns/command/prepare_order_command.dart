import '../../enums/order_status.dart';
import 'kitchen_command.dart';

class PrepareOrderCommand extends KitchenCommand {
  PrepareOrderCommand(super.order);

  OrderStatus _previous = OrderStatus.draft;

  @override
  String get label => 'Prepare order ${order.id}';

  @override
  void execute() {
    _previous = order.status;
    order.updateStatus(OrderStatus.inPreparation);
  }

  @override
  void undo() {
    order.updateStatus(_previous);
  }
}
