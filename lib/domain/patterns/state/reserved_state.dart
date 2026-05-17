import '../../entities/restaurant_table.dart';
import '../../enums/table_status.dart';
import 'free_state.dart';
import 'occupied_state.dart';
import 'table_state.dart';

class ReservedState extends TableState {
  @override
  TableStatus get status => TableStatus.reserved;

  @override
  void seat(RestaurantTable table, String partyName) {
    table.setOccupant(partyName);
    table.setReservation(null);
    table.setState(OccupiedState());
  }

  @override
  void clear(RestaurantTable table) {
    // Cancel reservation, return to free.
    table.setReservation(null);
    table.setState(FreeState());
  }
}
