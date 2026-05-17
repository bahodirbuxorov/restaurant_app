import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../domain/entities/bill.dart';

class BillPreview extends StatelessWidget {
  const BillPreview({super.key, required this.bill, this.splitGuests = 1});

  final Bill bill;
  final int splitGuests;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Bill ${bill.id}',
              style: Theme.of(context).textTheme.titleMedium),
          Text('Pricing strategy: ${bill.strategy.name}',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          ...bill.lineItems.map((line) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${line.quantity} × ${line.description}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(Formatters.money(line.lineTotal)),
                  ],
                ),
              )),
          const Divider(),
          _row(context, 'Discounted subtotal', bill.discountedSubtotal),
          _row(context, 'Tax (20%)', bill.tax),
          if (bill.tipPercent > 0)
            _row(context, 'Tip (${(bill.tipPercent * 100).toStringAsFixed(0)}%)',
                bill.tip),
          const Divider(),
          _row(context, 'Grand total', bill.grandTotal, bold: true),
          if (splitGuests > 1)
            _row(context, 'Per guest ($splitGuests)',
                bill.perGuest(splitGuests)),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, double amount,
      {bool bold = false}) {
    final style = bold
        ? Theme.of(context)
            .textTheme
            .titleMedium!
            .copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.bodyMedium!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(Formatters.money(amount), style: style),
        ],
      ),
    );
  }
}
