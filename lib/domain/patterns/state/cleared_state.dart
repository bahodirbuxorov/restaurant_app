import '../../entities/restaurant_table.dart';
import '../../enums/table_status.dart';
import 'free_state.dart';
import 'table_state.dart';

class ClearedState extends TableState {
  @override
  TableStatus get status => TableStatus.cleared;

  @override
  void clear(RestaurantTable table) {
    // Final wipe-down: ready to seat the next party.
    table.setState(FreeState());
  }
}
