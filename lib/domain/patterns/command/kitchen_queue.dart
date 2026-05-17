import 'dart:collection';

import '../../../core/errors/restaurant_exceptions.dart';
import 'kitchen_command.dart';

/// COMMAND pattern — Invoker.
///
/// Holds an ordered list of pending commands and a history stack used
/// for one-step (or full) undo. The waiter, kitchen UI, and chef screens
/// all push commands here without touching the receiver directly.
class KitchenQueue {
  final List<KitchenCommand> _pending = [];
  final List<KitchenCommand> _history = [];

  UnmodifiableListView<KitchenCommand> get pending =>
      UnmodifiableListView(_pending);
  UnmodifiableListView<KitchenCommand> get history =>
      UnmodifiableListView(_history);

  /// Submit a command. Executes immediately and appends to the history
  /// stack so it can be undone.
  void submit(KitchenCommand command) {
    command.execute();
    _pending.add(command);
    _history.add(command);
  }

  /// Reorder a pending command (Scenario E / brief).
  void reprioritise(KitchenCommand command, {required int toIndex}) {
    final from = _pending.indexOf(command);
    if (from == -1) return;
    _pending.removeAt(from);
    final clamped = toIndex.clamp(0, _pending.length);
    _pending.insert(clamped, command);
  }

  void markComplete(KitchenCommand command) => _pending.remove(command);

  /// Undo the most recently submitted command and remove it from pending.
  KitchenCommand undoLast() {
    if (_history.isEmpty) {
      throw EmptyKitchenQueueException();
    }
    final last = _history.removeLast();
    last.undo();
    _pending.remove(last);
    return last;
  }
}
