import '../domain/entities/staff.dart';
import '../domain/enums/staff_role.dart';

class StaffRepository {
  StaffRepository();

  final List<Staff> _staff = [
    Manager(id: 'U-01', name: 'Aisha Manager'),
    Waiter(id: 'U-02', name: 'Bilal Waiter'),
    Chef(id: 'U-03', name: 'Carlos HeadChef'),
    Cashier(id: 'U-04', name: 'Dina Cashier'),
  ];

  List<Staff> get all => List.unmodifiable(_staff);

  Staff byRole(StaffRole role) => _staff.firstWhere((s) => s.role == role);
}
