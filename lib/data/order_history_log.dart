import 'dart:collection';

import '../domain/entities/order.dart';

/// SINGLETON pattern (brief 3b Pattern 2).
///
/// Globally accessible, single instance audit log of every confirmed
/// order. The Dart factory constructor + private `_internal` makes it
/// impossible to instantiate a second one. Also implements [Iterable]
/// so callers can `for (final record in OrderHistoryLog.instance)`
/// (ITERATOR pattern — brief 3b last sentence + Section 3 reference).
class OrderHistoryLog with IterableMixin<OrderHistoryRecord> {
  OrderHistoryLog._internal();

  static final OrderHistoryLog _singleton = OrderHistoryLog._internal();

  /// The one-and-only access point. Repeated reads return the same ref.
  static OrderHistoryLog get instance => _singleton;

  final List<OrderHistoryRecord> _records = [];

  @override
  Iterator<OrderHistoryRecord> get iterator => _records.iterator;

  void append({
    required Order order,
    required String staffId,
    required double total,
    required String pricingStrategy,
  }) {
    _records.add(OrderHistoryRecord(
      orderId: order.id,
      tableId: order.tableId,
      staffId: staffId,
      timestamp: DateTime.now(),
      total: total,
      pricingStrategy: pricingStrategy,
      itemSummaries: order.items
          .map((i) => OrderHistoryItem(
                name: i.menuItem.name,
                category: i.menuItem.category,
                quantity: i.quantity,
                lineTotal: i.lineTotal,
              ))
          .toList(growable: false),
    ));
  }

  // ---- Queries required by brief 3b Pattern 2 ----------------------------

  UnmodifiableListView<OrderHistoryRecord> inDateRange(
    DateTime from,
    DateTime to,
  ) {
    return UnmodifiableListView(_records
        .where((r) =>
            !r.timestamp.isBefore(from) && !r.timestamp.isAfter(to))
        .toList(growable: false));
  }

  UnmodifiableListView<OrderHistoryRecord> forTable(String tableId) {
    return UnmodifiableListView(
        _records.where((r) => r.tableId == tableId).toList(growable: false));
  }

  /// Top-N most ordered item names (default top 10). Returns an ordered
  /// list of `(name, totalQuantity)` pairs.
  List<MapEntry<String, int>> mostOrderedItems({int limit = 10}) {
    final counts = <String, int>{};
    for (final record in _records) {
      for (final item in record.itemSummaries) {
        counts.update(item.name, (v) => v + item.quantity,
            ifAbsent: () => item.quantity);
      }
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(limit).toList(growable: false);
  }

  /// Revenue split by category — used by the end-of-night report.
  Map<String, double> revenueByCategory() {
    final totals = <String, double>{};
    for (final record in _records) {
      for (final item in record.itemSummaries) {
        totals.update(item.category, (v) => v + item.lineTotal,
            ifAbsent: () => item.lineTotal);
      }
    }
    return totals;
  }
}

class OrderHistoryRecord {
  OrderHistoryRecord({
    required this.orderId,
    required this.tableId,
    required this.staffId,
    required this.timestamp,
    required this.total,
    required this.pricingStrategy,
    required this.itemSummaries,
  });

  final String orderId;
  final String tableId;
  final String staffId;
  final DateTime timestamp;
  final double total;
  final String pricingStrategy;
  final List<OrderHistoryItem> itemSummaries;
}

class OrderHistoryItem {
  OrderHistoryItem({
    required this.name,
    required this.category,
    required this.quantity,
    required this.lineTotal,
  });

  final String name;
  final String category;
  final int quantity;
  final double lineTotal;
}
