import 'package:flutter/material.dart';

import '../../domain/enums/staff_role.dart';

class RoleBadge extends StatelessWidget {
  const RoleBadge({super.key, required this.role, this.name});

  final StaffRole role;

  /// Optional staff display name. When supplied the chip becomes
  /// "👤 Name • Role", so the AppBar doesn't need its own name slot.
  final String? name;

  IconData get _icon {
    switch (role) {
      case StaffRole.manager:
        return Icons.shield_outlined;
      case StaffRole.waiter:
        return Icons.room_service_outlined;
      case StaffRole.headChef:
        return Icons.restaurant_menu_outlined;
      case StaffRole.cashier:
        return Icons.point_of_sale_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Chip(
      avatar: Icon(_icon, size: 16, color: scheme.onPrimaryContainer),
      label: ConstrainedBox(
        // Cap the chip so it can never push the AppBar past its width.
        constraints: const BoxConstraints(maxWidth: 180),
        child: Text(
          name == null ? role.label : '${name!} • ${role.label}',
          overflow: TextOverflow.ellipsis,
          softWrap: false,
          style: TextStyle(color: scheme.onPrimaryContainer),
        ),
      ),
      backgroundColor: scheme.primaryContainer,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
    );
  }
}
