import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/errors/restaurant_exceptions.dart';
import '../../domain/entities/restaurant_table.dart';
import '../../domain/enums/order_status.dart';
import '../../domain/enums/table_status.dart';
import '../providers/restaurant_provider.dart';
import '../providers/session_provider.dart';
import '../widgets/table_card.dart';
import 'order_builder_screen.dart';

class TablesScreen extends StatelessWidget {
  const TablesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final restaurant = context.watch<RestaurantProvider>();
    return Column(
      children: [
        _StatusLegend(tables: restaurant.tables),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 170,
              childAspectRatio: 0.85,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            itemCount: restaurant.tables.length,
            itemBuilder: (context, i) {
              final table = restaurant.tables[i];
              return TableCard(
                  table: table, onTap: () => _onTap(context, table));
            },
          ),
        ),
      ],
    );
  }

  void _onTap(BuildContext context, RestaurantTable table) {
    showModalBottomSheet(
      context: context,
      builder: (_) => _TableActionsSheet(table: table),
    );
  }
}

class _TableActionsSheet extends StatelessWidget {
  const _TableActionsSheet({required this.table});

  final RestaurantTable table;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Table ${table.number} • ${table.status.label}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (table.status == TableStatus.free) ...[
              FilledButton.icon(
                icon: const Icon(Icons.event_available_outlined),
                label: const Text('Reserve table'),
                onPressed: () => _promptParty(context, mode: _Mode.reserve),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                icon: const Icon(Icons.chair_alt_outlined),
                label: const Text('Seat customer'),
                onPressed: () => _promptParty(context, mode: _Mode.seat),
              ),
            ],
            if (table.status == TableStatus.reserved)
              FilledButton.icon(
                icon: const Icon(Icons.chair_alt_outlined),
                label: const Text('Seat reserved party'),
                onPressed: () => _promptParty(context, mode: _Mode.seat),
              ),
            if (table.status == TableStatus.occupied) ...[
              FilledButton.icon(
                icon: const Icon(Icons.menu_book_outlined),
                label: const Text('Build / view order'),
                onPressed: () => _openOrderBuilder(context),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.receipt_outlined),
                label: const Text('Request bill'),
                onPressed: () => _requestBill(context),
              ),
            ],
            if (table.status == TableStatus.awaitingBill ||
                table.status == TableStatus.cleared)
              FilledButton.icon(
                icon: const Icon(Icons.cleaning_services_outlined),
                label: Text(table.status == TableStatus.awaitingBill
                    ? 'Mark cleared (after bill)'
                    : 'Wipe down & free table'),
                onPressed: () => _clear(context),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _promptParty(BuildContext context, {required _Mode mode}) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(mode == _Mode.seat ? 'Seat party' : 'Reserve table'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Party name'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Confirm')),
        ],
      ),
    );
    if (name == null || !context.mounted) return;
    final restaurant = context.read<RestaurantProvider>();
    try {
      if (mode == _Mode.seat) {
        restaurant.seatParty(table, name);
      } else {
        restaurant.reserveTable(table, name);
      }
      if (context.mounted) Navigator.pop(context);
    } on RestaurantException catch (e) {
      _toast(context, e.message);
    }
  }

  void _openOrderBuilder(BuildContext context) {
    final restaurant = context.read<RestaurantProvider>();
    final session = context.read<SessionProvider>();
    final user = session.current;
    if (user == null) return;
    // Reuse only an OPEN order — never reopen a billed one.
    final active = restaurant
        .ordersForTable(table.id)
        .where((o) => o.status != OrderStatus.billed)
        .toList();
    final order = active.isNotEmpty
        ? active.last
        : restaurant.startOrder(table: table, waiterId: user.id);
    final navigator = Navigator.of(context);
    Navigator.pop(context);
    navigator.push(MaterialPageRoute(
      builder: (_) => OrderBuilderScreen(order: order),
    ));
  }

  void _requestBill(BuildContext context) {
    try {
      context.read<RestaurantProvider>().requestBill(table);
      Navigator.pop(context);
    } on RestaurantException catch (e) {
      _toast(context, e.message);
    }
  }

  void _clear(BuildContext context) {
    try {
      context.read<RestaurantProvider>().clearTable(table);
      Navigator.pop(context);
    } on RestaurantException catch (e) {
      _toast(context, e.message);
    }
  }

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

enum _Mode { reserve, seat }

class _StatusLegend extends StatelessWidget {
  const _StatusLegend({required this.tables});

  final List<RestaurantTable> tables;

  @override
  Widget build(BuildContext context) {
    final counts = <TableStatus, int>{};
    for (final t in tables) {
      counts.update(t.status, (v) => v + 1, ifAbsent: () => 1);
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 0.5,
          ),
        ),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: TableStatus.values
            .map((s) => Chip(
                  label: Text('${s.label} • ${counts[s] ?? 0}'),
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ))
            .toList(),
      ),
    );
  }
}
