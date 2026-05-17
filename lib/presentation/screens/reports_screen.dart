import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/order_history_log.dart';
import '../providers/billing_provider.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Subscribe so the dashboard re-queries after `settle()`.
    context.watch<BillingProvider>();
    final log = OrderHistoryLog.instance;
    final now = DateTime.now();
    final last30 = log.inDateRange(now.subtract(const Duration(days: 30)), now);
    final topItems = log.mostOrderedItems();
    final revenueByCategory = log.revenueByCategory();

    final totalRevenue = last30.fold<double>(0, (sum, r) => sum + r.total);
    final tableSpend = <String, double>{};
    for (final r in last30) {
      tableSpend.update(r.tableId, (v) => v + r.total,
          ifAbsent: () => r.total);
    }
    final avgSpendPerTable = tableSpend.isEmpty
        ? 0.0
        : tableSpend.values.reduce((a, b) => a + b) / tableSpend.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Section(
          title: 'Last 30 days',
          children: [
            _stat('Orders settled', '${last30.length}'),
            _stat('Total revenue', Formatters.money(totalRevenue)),
            _stat('Avg spend / table', Formatters.money(avgSpendPerTable)),
          ],
        ),
        const SizedBox(height: 16),
        _Section(
          title: 'Top 10 most ordered items',
          children: topItems.isEmpty
              ? const [Padding(padding: EdgeInsets.all(8), child: Text('—'))]
              : [
                  for (final entry in topItems)
                    ListTile(
                      dense: true,
                      title: Text(entry.key),
                      trailing: Text('${entry.value}'),
                    )
                ],
        ),
        const SizedBox(height: 16),
        _Section(
          title: 'Revenue by category',
          children: revenueByCategory.isEmpty
              ? const [Padding(padding: EdgeInsets.all(8), child: Text('—'))]
              : [
                  for (final entry in revenueByCategory.entries)
                    ListTile(
                      dense: true,
                      title: Text(entry.key),
                      trailing: Text(Formatters.money(entry.value)),
                    )
                ],
        ),
      ],
    );
  }

  Widget _stat(String label, String value) => ListTile(
        dense: true,
        title: Text(label),
        trailing: Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold)),
      );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(title, style: Theme.of(context).textTheme.titleMedium),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}
