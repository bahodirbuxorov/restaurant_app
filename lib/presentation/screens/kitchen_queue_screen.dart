import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/errors/restaurant_exceptions.dart';
import '../../core/utils/formatters.dart';
import '../../domain/patterns/observer/notification_log.dart';
import '../providers/kitchen_provider.dart';
import '../widgets/kitchen_command_tile.dart';

class KitchenQueueScreen extends StatefulWidget {
  const KitchenQueueScreen({super.key});

  @override
  State<KitchenQueueScreen> createState() => _KitchenQueueScreenState();
}

class _KitchenQueueScreenState extends State<KitchenQueueScreen> {
  @override
  void initState() {
    super.initState();
    NotificationLog.instance.addListener(_onFeed);
  }

  @override
  void dispose() {
    NotificationLog.instance.removeListener(_onFeed);
    super.dispose();
  }

  void _onFeed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final kitchen = context.watch<KitchenProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _KitchenHeader(
          pending: kitchen.pending.length,
          total: kitchen.history.length,
          onUndo: () => _undo(context),
        ),
        Expanded(
          flex: 3,
          child: kitchen.pending.isEmpty
              ? _emptyState(
                  context,
                  Icons.outdoor_grill,
                  'Queue is empty.',
                  'Waiters send orders here via the Tables tab.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: kitchen.pending.length,
                  itemBuilder: (context, i) {
                    final c = kitchen.pending[i];
                    return KitchenCommandTile(
                      command: c,
                      onMarkServed: () => kitchen.markServed(c),
                    );
                  },
                ),
        ),
        const Divider(height: 1),
        _FeedHeader(),
        Expanded(
          flex: 2,
          child: _FeedList(),
        ),
      ],
    );
  }

  Widget _emptyState(
      BuildContext context, IconData icon, String title, String hint) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 40, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 4),
            Text(hint,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  void _undo(BuildContext context) {
    final kitchen = context.read<KitchenProvider>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final undone = kitchen.undoLast();
      messenger.showSnackBar(
        SnackBar(content: Text('Undone: ${undone.label}')),
      );
    } on EmptyKitchenQueueException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}

class _KitchenHeader extends StatelessWidget {
  const _KitchenHeader({
    required this.pending,
    required this.total,
    required this.onUndo,
  });

  final int pending;
  final int total;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        child: Row(
          children: [
            Icon(Icons.local_fire_department, color: scheme.primary, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Kitchen queue',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall),
                  Text('$pending pending • $total today',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            // Icon-only undo button keeps the header short even at 360px.
            IconButton.outlined(
              tooltip: 'Undo last action',
              icon: const Icon(Icons.undo),
              onPressed: onUndo,
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            Icon(Icons.notifications_active_outlined,
                color: scheme.primary, size: 18),
            const SizedBox(width: 8),
            Flexible(
              child: Text('Live observer feed',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedList extends StatelessWidget {
  static const _channelColors = {
    'Waiter': Color(0xFF1565C0),
    'Manager': Color(0xFF6A1B9A),
    'Kitchen': Color(0xFFB23A48),
  };

  @override
  Widget build(BuildContext context) {
    final entries = NotificationLog.instance.entries;
    if (entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Text('No observer events yet.',
              style: Theme.of(context).textTheme.bodySmall),
        ),
      );
    }
    return ListView.separated(
      itemCount: entries.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final entry = entries[i];
        final color = _channelColors[entry.channel] ??
            Theme.of(context).colorScheme.primary;
        return ListTile(
          dense: true,
          leading: CircleAvatar(
            radius: 12,
            backgroundColor: color,
            child: Text(entry.channel[0],
                style: const TextStyle(fontSize: 11, color: Colors.white)),
          ),
          title: Text(entry.message,
              maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Text(entry.channel,
              style: TextStyle(color: color, fontSize: 11)),
          trailing: Text(Formatters.time(entry.at),
              style: const TextStyle(fontSize: 11)),
        );
      },
    );
  }
}
