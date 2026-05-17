import 'package:flutter/foundation.dart';

import '../../core/errors/restaurant_exceptions.dart';
import '../../domain/entities/order.dart';
import '../../domain/enums/order_status.dart';
import '../../domain/patterns/command/cancel_order_command.dart';
import '../../domain/patterns/command/expedite_order_command.dart';
import '../../domain/patterns/command/kitchen_command.dart';
import '../../domain/patterns/command/kitchen_queue.dart';
import '../../domain/patterns/command/prepare_order_command.dart';

/// Thin Provider wrapper around the [KitchenQueue] invoker. The widget
/// layer only ever sees this provider — never the Command classes
/// directly, which keeps the UI loosely coupled to the pattern.
class KitchenProvider extends ChangeNotifier {
  final KitchenQueue _queue = KitchenQueue();

  List<KitchenCommand> get pending => _queue.pending;
  List<KitchenCommand> get history => _queue.history;

  void sendToKitchen(Order order) {
    if (order.isEmpty) {
      throw InvalidOrderException('Cannot send an empty order to the kitchen.');
    }
    order.updateStatus(OrderStatus.sentToKitchen);
    _queue.submit(PrepareOrderCommand(order));
    notifyListeners();
  }

  void cancel(Order order) {
    _queue.submit(CancelOrderCommand(order));
    notifyListeners();
  }

  void expedite(Order order) {
    _queue.submit(ExpediteOrderCommand(order));
    notifyListeners();
  }

  /// Marks the command as completed and serves the order.
  void markServed(KitchenCommand command) {
    _queue.markComplete(command);
    command.order.updateStatus(OrderStatus.served);
    notifyListeners();
  }

  void reprioritise(KitchenCommand command, int toIndex) {
    _queue.reprioritise(command, toIndex: toIndex);
    notifyListeners();
  }

  /// Brief 3b Pattern 1: undo last submitted command.
  KitchenCommand undoLast() {
    final undone = _queue.undoLast();
    notifyListeners();
    return undone;
  }
}
