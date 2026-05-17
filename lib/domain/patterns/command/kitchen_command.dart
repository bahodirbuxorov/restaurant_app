import '../../entities/order.dart';

/// COMMAND pattern.
///
/// Encapsulates a kitchen action so the [KitchenQueue] invoker can store,
/// execute, undo, and (in future) re-order them without knowing the
/// concrete operation. Each command holds the receiver — the [Order].
abstract class KitchenCommand {
  KitchenCommand(this.order) : issuedAt = DateTime.now();

  final Order order;
  final DateTime issuedAt;

  String get label;

  void execute();
  void undo();
}
