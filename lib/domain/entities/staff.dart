import '../enums/staff_role.dart';

/// Generalisation: every concrete role inherits the common [Staff]
/// contract but exposes role-specific permission helpers via [StaffRole].
abstract class Staff {
  Staff({required this.id, required this.name, required this.role});

  final String id;
  final String name;
  final StaffRole role;
}

class Manager extends Staff {
  Manager({required super.id, required super.name}) : super(role: StaffRole.manager);
}

class Waiter extends Staff {
  Waiter({required super.id, required super.name}) : super(role: StaffRole.waiter);
}

class Chef extends Staff {
  Chef({required super.id, required super.name}) : super(role: StaffRole.headChef);
}

class Cashier extends Staff {
  Cashier({required super.id, required super.name}) : super(role: StaffRole.cashier);
}
