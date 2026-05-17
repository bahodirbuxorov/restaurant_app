import '../../entities/restaurant_table.dart';
import '../../enums/table_status.dart';
import 'awaiting_bill_state.dart';
import 'table_state.dart';

class OccupiedState extends TableState {
  @override
  TableStatus get status => TableStatus.occupied;

  @override
  void requestBill(RestaurantTable table) {
    table.setState(AwaitingBillState());
  }
}
