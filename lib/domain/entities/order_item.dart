import 'menu_item.dart';

class OrderItem {
  OrderItem({
    required this.id,
    required this.menuItem,
    this.quantity = 1,
    this.note = '',
  });

  final String id;

  /// May be a leaf [MenuItem], a [ComboMeal] (Composite), or a wrapped
  /// item via a [MenuItemDecorator] — clients don't need to know which.
  final MenuItem menuItem;
  final int quantity;
  final String note;

  double get lineTotal => menuItem.price * quantity;

  OrderItem copyWith({int? quantity, String? note}) => OrderItem(
        id: id,
        menuItem: menuItem,
        quantity: quantity ?? this.quantity,
        note: note ?? this.note,
      );
}
