import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/errors/restaurant_exceptions.dart';
import '../../domain/entities/menu_item.dart';
import '../../domain/entities/order.dart';
import '../../domain/patterns/decorator/allergen_flag_decorator.dart';
import '../../domain/patterns/decorator/extra_topping_decorator.dart';
import '../../domain/patterns/decorator/substitution_decorator.dart';
import '../providers/kitchen_provider.dart';
import '../providers/restaurant_provider.dart';
import '../widgets/menu_item_tile.dart';
import '../widgets/order_summary.dart';

class OrderBuilderScreen extends StatelessWidget {
  const OrderBuilderScreen({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Order ${order.id} • Table ${order.tableId}'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Starters'),
              Tab(text: 'Mains'),
              Tab(text: 'Desserts'),
              Tab(text: 'Beverages'),
              Tab(text: 'Combos'),
            ],
          ),
        ),
        body: Consumer<RestaurantProvider>(
          builder: (context, restaurant, _) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 720;
                final menuPane = TabBarView(
                  children: [
                    _MenuList(items: restaurant.menu.starters, order: order),
                    _MenuList(items: restaurant.menu.mains, order: order),
                    _MenuList(items: restaurant.menu.desserts, order: order),
                    _MenuList(items: restaurant.menu.beverages, order: order),
                    _MenuList(items: restaurant.menu.combos, order: order),
                  ],
                );
                final orderPane = _OrderPanel(order: order);
                return wide
                    ? Row(
                        children: [
                          Expanded(flex: 3, child: menuPane),
                          const VerticalDivider(width: 1),
                          Expanded(flex: 2, child: orderPane),
                        ],
                      )
                    : Column(
                        children: [
                          Expanded(flex: 3, child: menuPane),
                          const Divider(height: 1),
                          SizedBox(height: 280, child: orderPane),
                        ],
                      );
              },
            );
          },
        ),
      ),
    );
  }
}

class _MenuList extends StatelessWidget {
  const _MenuList({required this.items, required this.order});

  final List<MenuItem> items;
  final Order order;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final item = items[i];
        return MenuItemTile(
          item: item,
          onAdd: () => _addItem(context, item),
        );
      },
    );
  }

  Future<void> _addItem(BuildContext context, MenuItem base) async {
    final choice = await showModalBottomSheet<MenuItem>(
      context: context,
      builder: (_) => _DecorateSheet(base: base),
    );
    if (choice == null || !context.mounted) return;
    try {
      context.read<RestaurantProvider>().addItemToOrder(order, choice);
    } on RestaurantException catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}

class _DecorateSheet extends StatefulWidget {
  const _DecorateSheet({required this.base});

  final MenuItem base;

  @override
  State<_DecorateSheet> createState() => _DecorateSheetState();
}

class _DecorateSheetState extends State<_DecorateSheet> {
  bool _extraCheese = false;
  bool _allergenFlag = false;
  bool _substitution = false;

  MenuItem _build() {
    MenuItem item = widget.base;
    if (_extraCheese) {
      item = ExtraToppingDecorator(item, topping: 'extra cheese', price: 1.50);
    }
    if (_substitution) {
      item = SubstitutionDecorator(item,
          original: 'chips', replacement: 'side salad', priceDelta: 0.50);
    }
    if (_allergenFlag) {
      item = AllergenFlagDecorator(item, allergen: 'Nuts');
    }
    return item;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Customise: ${widget.base.name}',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SwitchListTile(
              value: _extraCheese,
              title: const Text('Extra cheese (+£1.50)'),
              onChanged: (v) => setState(() => _extraCheese = v),
            ),
            SwitchListTile(
              value: _substitution,
              title: const Text('Swap chips → salad (+£0.50)'),
              onChanged: (v) => setState(() => _substitution = v),
            ),
            SwitchListTile(
              value: _allergenFlag,
              title: const Text('Flag: contains nuts'),
              onChanged: (v) => setState(() => _allergenFlag = v),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => Navigator.pop(context, _build()),
              child: const Text('Add to order'),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderPanel extends StatelessWidget {
  const _OrderPanel({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final restaurant = context.watch<RestaurantProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text('Current order',
              style: Theme.of(context).textTheme.titleMedium),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: OrderSummary(
              order: order,
              onRemove: (id) => restaurant.removeItemFromOrder(order, id),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            icon: const Icon(Icons.send),
            label: const Text('Send to kitchen'),
            onPressed: () => _send(context),
          ),
        ),
      ],
    );
  }

  void _send(BuildContext context) {
    try {
      context.read<KitchenProvider>().sendToKitchen(order);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order queued in kitchen.')));
    } on RestaurantException catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}
