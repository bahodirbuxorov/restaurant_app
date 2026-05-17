import '../domain/entities/restaurant_table.dart';

class TableRepository {
  TableRepository() {
    _tables = List.generate(
      8,
      (i) => RestaurantTable(
        id: 'T-${(i + 1).toString().padLeft(2, '0')}',
        number: i + 1,
        seats: [2, 2, 4, 4, 4, 6, 6, 8][i],
      ),
    );
  }

  late final List<RestaurantTable> _tables;

  List<RestaurantTable> get all => List.unmodifiable(_tables);

  RestaurantTable byId(String id) => _tables.firstWhere((t) => t.id == id);
}
