import '../../entities/restaurant_table.dart';
import '../../enums/table_status.dart';
import 'cleared_state.dart';
import 'table_state.dart';

class AwaitingBillState extends TableState {
  @override
  TableStatus get status => TableStatus.awaitingBill;

  @override
  void clear(RestaurantTable table) {
    table.setOccupant(null);
    table.setState(ClearedState());
  }
}
