import 'package:flutter/foundation.dart';

import '../../core/errors/restaurant_exceptions.dart';
import '../../data/staff_repository.dart';
import '../../domain/entities/staff.dart';
import '../../domain/enums/staff_role.dart';

class SessionProvider extends ChangeNotifier {
  SessionProvider(this._repo);

  final StaffRepository _repo;
  Staff? _current;

  Staff? get current => _current;
  bool get isSignedIn => _current != null;

  void signInAs(StaffRole role) {
    _current = _repo.byRole(role);
    notifyListeners();
  }

  void signOut() {
    _current = null;
    notifyListeners();
  }

  /// Centralised permission guard. Screens call this in build() to assert
  /// the active role is allowed — keeps role logic out of the widgets.
  void assertCan(bool Function(StaffRole r) check, String action) {
    final role = _current?.role;
    if (role == null || !check(role)) {
      throw UnauthorisedActionException(
        '${role?.label ?? 'No role'} cannot $action.',
      );
    }
  }
}
