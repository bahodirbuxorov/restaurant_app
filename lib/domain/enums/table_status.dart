enum TableStatus {
  free('Free'),
  reserved('Reserved'),
  occupied('Occupied'),
  awaitingBill('Awaiting bill'),
  cleared('Cleared');

  const TableStatus(this.label);

  final String label;
}
