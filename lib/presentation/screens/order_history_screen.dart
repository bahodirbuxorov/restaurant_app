import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/order_history_log.dart';
import '../providers/billing_provider.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Subscribe to billing so the list refreshes after `settle()`.
    context.watch<BillingProvider>();

    // Iterate the Singleton via its iterator (brief 3b Pattern 2).
    final records = <OrderHistoryRecord>[
      for (final record in OrderHistoryLog.instance) record,
    ].reversed.toList(growable: false);

    if (records.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.receipt_long_outlined,
                  size: 56, color: Theme.of(context).colorScheme.outline),
              const SizedBox(height: 12),
              const Text('No orders logged yet.',
                  style: TextStyle(fontSize: 16)),
              const SizedBox(height: 4),
              Text('Settle a bill to start populating the history.',
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(8),
      itemCount: records.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final r = records[i];
        return ExpansionTile(
          leading: const Icon(Icons.receipt_long_outlined),
          title: Text(
              '${r.orderId} • Table ${r.tableId} • ${Formatters.money(r.total)}'),
          subtitle: Text(
            '${Formatters.dateTime(r.timestamp)} • '
            '${r.itemSummaries.length} items • '
            '${r.pricingStrategy}',
          ),
          children: r.itemSummaries
              .map((item) => ListTile(
                    dense: true,
                    title: Text('${item.quantity} × ${item.name}'),
                    subtitle: Text(item.category),
                    trailing: Text(Formatters.money(item.lineTotal)),
                  ))
              .toList(),
        );
      },
    );
  }
}
