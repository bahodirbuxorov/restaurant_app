import '../../entities/restaurant_table.dart';
import '../../enums/table_status.dart';

/// STATE pattern.
///
/// Each subclass models one phase of the table lifecycle:
/// Free → Reserved → Occupied → AwaitingBill → Cleared → Free.
/// The [RestaurantTable] delegates every lifecycle call to the current
/// state, eliminating the if/switch ladders that usually accompany
/// lifecycle logic.
abstract class TableState {
  TableStatus get status;

  /// Default action: throw, then concrete subclasses opt-in to the ones
  /// that are legal for them. Keeps illegal transitions out of the UI.
  void reserve(RestaurantTable table, String partyName) => _illegal('reserve');
  void seat(RestaurantTable table, String partyName) => _illegal('seat');
  void requestBill(RestaurantTable table) => _illegal('requestBill');
  void clear(RestaurantTable table) => _illegal('clear');

  Never _illegal(String action) {
    throw StateError('Illegal action "$action" while $status.');
  }
}
