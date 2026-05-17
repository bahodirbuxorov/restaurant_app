import 'package:flutter/material.dart';

import '../../domain/entities/restaurant_table.dart';
import '../../domain/enums/table_status.dart';

class TableCard extends StatelessWidget {
  const TableCard({super.key, required this.table, required this.onTap});

  final RestaurantTable table;
  final VoidCallback onTap;

  static const _styles = {
    TableStatus.free: _StatusStyle(
      bg: Color(0xFFE7F5EC),
      fg: Color(0xFF1B5E20),
      icon: Icons.check_circle_outline,
    ),
    TableStatus.reserved: _StatusStyle(
      bg: Color(0xFFFFF4D6),
      fg: Color(0xFF8A6D00),
      icon: Icons.event_available_outlined,
    ),
    TableStatus.occupied: _StatusStyle(
      bg: Color(0xFFFCE7E9),
      fg: Color(0xFFB23A48),
      icon: Icons.people_alt_outlined,
    ),
    TableStatus.awaitingBill: _StatusStyle(
      bg: Color(0xFFFFE5D0),
      fg: Color(0xFFA84300),
      icon: Icons.request_quote_outlined,
    ),
    TableStatus.cleared: _StatusStyle(
      bg: Color(0xFFE4ECF1),
      fg: Color(0xFF37474F),
      icon: Icons.cleaning_services_outlined,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final style = _styles[table.status]!;
    final partyLine = table.occupyingPartyName ?? table.reservedFor;
    return Card(
      color: style.bg,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'T${table.number}',
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                              color: style.fg,
                              fontWeight: FontWeight.bold,
                              height: 1.0),
                    ),
                  ),
                  Icon(style.icon, color: style.fg, size: 18),
                ],
              ),
              const SizedBox(height: 4),
              // Seats inline meta
              Row(
                children: [
                  Icon(Icons.event_seat_outlined,
                      size: 12, color: style.fg.withValues(alpha: 0.7)),
                  const SizedBox(width: 3),
                  Flexible(
                    child: Text(
                      '${table.seats} seats',
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(
                              color: style.fg.withValues(alpha: 0.9),
                              fontSize: 11,
                              height: 1.0),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // Status pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: style.fg.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  table.status.label,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: TextStyle(
                    color: style.fg,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                    height: 1.1,
                  ),
                ),
              ),
              if (partyLine != null) ...[
                const SizedBox(height: 4),
                Text(
                  partyLine,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: style.fg,
                    fontSize: 11,
                    height: 1.1,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusStyle {
  const _StatusStyle({required this.bg, required this.fg, required this.icon});
  final Color bg;
  final Color fg;
  final IconData icon;
}
