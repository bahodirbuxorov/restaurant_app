import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../domain/patterns/command/kitchen_command.dart';

class KitchenCommandTile extends StatelessWidget {
  const KitchenCommandTile({
    super.key,
    required this.command,
    required this.onMarkServed,
  });

  final KitchenCommand command;
  final VoidCallback onMarkServed;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.local_fire_department_outlined),
        title: Text(command.label),
        subtitle: Text(
          'Issued at ${Formatters.time(command.issuedAt)} • '
          '${command.order.items.length} items • '
          'Status: ${command.order.status.label}',
        ),
        trailing: IconButton(
          tooltip: 'Mark served',
          icon: const Icon(Icons.check_circle_outline),
          onPressed: onMarkServed,
        ),
      ),
    );
  }
}
