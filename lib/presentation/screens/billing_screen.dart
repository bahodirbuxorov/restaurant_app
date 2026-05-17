import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/bill.dart';
import '../../domain/entities/order.dart';
import '../../domain/enums/order_status.dart';
import '../../domain/patterns/strategy/group_discount_pricing.dart';
import '../../domain/patterns/strategy/happy_hour_pricing.dart';
import '../../domain/patterns/strategy/loyalty_card_pricing.dart';
import '../../domain/patterns/strategy/pricing_strategy.dart';
import '../../domain/patterns/strategy/standard_pricing.dart';
import '../providers/billing_provider.dart';
import '../providers/restaurant_provider.dart';
import '../providers/session_provider.dart';
import '../widgets/bill_preview.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  Order? _selectedOrder;
  int _splitGuests = 1;
  double _tipPercent = 0.0;

  static const List<_StrategyOption> _options = [
    _StrategyOption('Standard', Icons.tag_outlined, StandardPricing()),
    _StrategyOption('Happy Hour', Icons.local_bar_outlined, HappyHourPricing()),
    _StrategyOption(
        'Loyalty', Icons.card_membership_outlined, LoyaltyCardPricing()),
    _StrategyOption(
        'Group (6+)', Icons.groups_outlined, GroupDiscountPricing(partySize: 6)),
  ];

  @override
  Widget build(BuildContext context) {
    final restaurant = context.watch<RestaurantProvider>();
    final billing = context.watch<BillingProvider>();

    final billableOrders = restaurant.activeOrders
        .where((o) =>
            o.status == OrderStatus.served ||
            o.status == OrderStatus.ready ||
            o.status == OrderStatus.sentToKitchen ||
            o.status == OrderStatus.inPreparation)
        .toList();

    if (_selectedOrder == null && billableOrders.isNotEmpty) {
      _selectedOrder = billableOrders.first;
    } else if (_selectedOrder != null &&
        !billableOrders.contains(_selectedOrder)) {
      _selectedOrder = billableOrders.isEmpty ? null : billableOrders.first;
    }

    if (billableOrders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.receipt_outlined,
                  size: 56, color: Theme.of(context).colorScheme.outline),
              const SizedBox(height: 12),
              const Text('No orders awaiting billing.',
                  style: TextStyle(fontSize: 16)),
              const SizedBox(height: 4),
              Text('Waiters need to send an order to the kitchen first.',
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720;
        final controls = _buildControls(context, billableOrders, billing);
        final preview = Card(
          child: _selectedOrder == null
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Select an order to preview the bill.'),
                )
              : BillPreview(
                  bill: billing.buildBill(_selectedOrder!,
                      tipPercent: _tipPercent),
                  splitGuests: _splitGuests,
                ),
        );
        return Padding(
          padding: const EdgeInsets.all(16),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: controls),
                    const SizedBox(width: 16),
                    Expanded(flex: 3, child: preview),
                  ],
                )
              : ListView(
                  children: [
                    controls,
                    const SizedBox(height: 16),
                    preview,
                  ],
                ),
        );
      },
    );
  }

  Widget _buildControls(
    BuildContext context,
    List<Order> billableOrders,
    BillingProvider billing,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('1 · Choose order',
            style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        DropdownButtonFormField<Order>(
          initialValue: _selectedOrder,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.receipt_long_outlined),
          ),
          items: billableOrders
              .map((o) => DropdownMenuItem(
                    value: o,
                    child: Text('${o.id} • Table ${o.tableId} • '
                        '${o.items.length} items'),
                  ))
              .toList(),
          onChanged: (o) => setState(() => _selectedOrder = o),
        ),
        const SizedBox(height: 16),
        Text('2 · Pricing strategy',
            style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _options.map((opt) {
            final active =
                opt.value.runtimeType == billing.activeStrategy.runtimeType;
            return ChoiceChip(
              avatar: Icon(opt.icon, size: 18),
              label: Text(opt.label),
              selected: active,
              onSelected: (_) => billing.setStrategy(opt.value),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Text('3 · Tip & split',
            style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: _splitGuests.toString(),
                decoration: const InputDecoration(
                  labelText: 'Split between',
                  helperText: 'guests',
                  prefixIcon: Icon(Icons.people_outline),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (v) {
                  final n = int.tryParse(v);
                  if (n != null && n > 0) {
                    setState(() => _splitGuests = n);
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                initialValue: (_tipPercent * 100).toStringAsFixed(0),
                decoration: const InputDecoration(
                  labelText: 'Tip',
                  helperText: 'percent',
                  prefixIcon: Icon(Icons.volunteer_activism_outlined),
                  suffixText: '%',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (v) {
                  final n = double.tryParse(v);
                  if (n != null && n >= 0 && n <= 100) {
                    setState(() => _tipPercent = n / 100);
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          icon: const Icon(Icons.lock_outline),
          label: const Text('Settle bill'),
          onPressed: _selectedOrder == null ? null : () => _settle(context),
        ),
      ],
    );
  }

  void _settle(BuildContext context) {
    final billing = context.read<BillingProvider>();
    final session = context.read<SessionProvider>();
    final user = session.current;
    if (user == null || _selectedOrder == null) return;
    final Bill bill =
        billing.buildBill(_selectedOrder!, tipPercent: _tipPercent);
    billing.settle(bill, cashierId: user.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Settled ${bill.id} — appended to OrderHistoryLog'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    setState(() => _selectedOrder = null);
  }
}

class _StrategyOption {
  const _StrategyOption(this.label, this.icon, this.value);
  final String label;
  final IconData icon;
  final PricingStrategy value;
}
