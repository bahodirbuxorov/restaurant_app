import '../enums/table_status.dart';
import '../patterns/state/free_state.dart';
import '../patterns/state/table_state.dart';

/// Represents a physical table. Holds the current [TableState] (State
/// pattern) and delegates all lifecycle behaviour to it.
class RestaurantTable {
  RestaurantTable({
    required this.id,
    required this.number,
    required this.seats,
  }) : _state = FreeState();

  final String id;
  final int number;
  final int seats;

  TableState _state;
  String? _reservedFor;
  String? _occupyingPartyName;

  TableState get state => _state;
  TableStatus get status => _state.status;
  String? get reservedFor => _reservedFor;
  String? get occupyingPartyName => _occupyingPartyName;

  // The state objects call back into the table via these package-private
  // setters so the State classes stay stateless and re-usable.
  void setState(TableState next) => _state = next;
  void setReservation(String? partyName) => _reservedFor = partyName;
  void setOccupant(String? partyName) => _occupyingPartyName = partyName;

  // ---- Public lifecycle API — all delegated to the current state ---------

  void reserve(String partyName) => _state.reserve(this, partyName);
  void seat(String partyName) => _state.seat(this, partyName);
  void requestBill() => _state.requestBill(this);
  void clear() => _state.clear(this);
}
