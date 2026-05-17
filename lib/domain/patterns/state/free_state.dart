import '../../entities/restaurant_table.dart';
import '../../enums/table_status.dart';
import 'occupied_state.dart';
import 'reserved_state.dart';
import 'table_state.dart';

class FreeState extends TableState {
  @override
  TableStatus get status => TableStatus.free;

  @override
  void reserve(RestaurantTable table, String partyName) {
    table.setReservation(partyName);
    table.setState(ReservedState());
  }

  @override
  void seat(RestaurantTable table, String partyName) {
    table.setOccupant(partyName);
    table.setState(OccupiedState());
  }
}
