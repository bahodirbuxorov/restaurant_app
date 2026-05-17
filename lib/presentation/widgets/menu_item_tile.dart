import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../domain/entities/menu_item.dart';

class MenuItemTile extends StatelessWidget {
  const MenuItemTile({
    super.key,
    required this.item,
    required this.onAdd,
    this.trailing,
  });

  final MenuItem item;
  final VoidCallback onAdd;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(item.name),
      subtitle: Text(
        [
          item.category,
          if (item.allergens.isNotEmpty)
            'Allergens: ${item.allergens.join(', ')}',
        ].join(' • '),
      ),
      trailing: trailing ??
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(Formatters.money(item.price),
                  style: Theme.of(context).textTheme.titleMedium),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: onAdd,
              ),
            ],
          ),
    );
  }
}
