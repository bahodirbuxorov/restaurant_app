import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../domain/entities/order.dart';

class OrderSummary extends StatelessWidget {
  const OrderSummary({
    super.key,
    required this.order,
    this.onRemove,
  });

  final Order order;
  final void Function(String itemId)? onRemove;

  @override
  Widget build(BuildContext context) {
    if (order.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('No items yet.'),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...order.items.map((item) => ListTile(
              dense: true,
              title: Text('${item.quantity} × ${item.menuItem.name}'),
              subtitle: item.note.isEmpty ? null : Text(item.note),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(Formatters.money(item.lineTotal)),
                  if (onRemove != null)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20),
                      onPressed: () => onRemove!(item.id),
                    ),
                ],
              ),
            )),
        const Divider(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subtotal',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              Text(Formatters.money(order.subtotal),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}
