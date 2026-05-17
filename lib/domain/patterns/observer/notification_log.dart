import 'dart:collection';

/// Tiny in-memory feed shared by every observer so the UI can render
/// a unified "live activity" stream. The Provider layer wraps this and
/// pumps `ChangeNotifier` updates from it.
class NotificationLog {
  NotificationLog._();

  static final NotificationLog instance = NotificationLog._();

  final List<NotificationEntry> _entries = [];
  final List<void Function()> _listeners = [];

  UnmodifiableListView<NotificationEntry> get entries =>
      UnmodifiableListView(_entries.reversed.toList(growable: false));

  void publish(String channel, String message) {
    _entries.add(NotificationEntry(
      channel: channel,
      message: message,
      at: DateTime.now(),
    ));
    for (final l in List.of(_listeners)) {
      l();
    }
  }

  void addListener(void Function() listener) => _listeners.add(listener);
  void removeListener(void Function() listener) => _listeners.remove(listener);
}

class NotificationEntry {
  NotificationEntry({
    required this.channel,
    required this.message,
    required this.at,
  });

  final String channel;
  final String message;
  final DateTime at;
}
