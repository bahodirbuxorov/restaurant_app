class BillLineItem {
  BillLineItem({
    required this.description,
    required this.unitPrice,
    required this.quantity,
  });

  final String description;
  final double unitPrice;
  final int quantity;

  double get lineTotal => unitPrice * quantity;
}
