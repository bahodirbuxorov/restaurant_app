enum OrderStatus {
  draft('Draft'),
  sentToKitchen('Sent to kitchen'),
  inPreparation('In preparation'),
  ready('Ready to serve'),
  served('Served'),
  cancelled('Cancelled'),
  billed('Billed');

  const OrderStatus(this.label);

  final String label;
}
