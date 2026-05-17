enum StaffRole {
  manager('Manager'),
  waiter('Waiter'),
  headChef('Head Chef'),
  cashier('Cashier');

  const StaffRole(this.label);

  final String label;

  bool get canManageTables => this == waiter || this == manager;
  bool get canBuildOrders => this == waiter || this == manager;
  bool get canWorkKitchen => this == headChef || this == manager;
  bool get canBill => this == cashier || this == manager;
  bool get canViewReports => this == manager;
  bool get canViewHistory => this == manager || this == cashier;
}
