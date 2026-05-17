class IdGenerator {
  IdGenerator._();

  static final IdGenerator instance = IdGenerator._();

  final Map<String, int> _counters = {};

  String next(String namespace) {
    final n = (_counters[namespace] ?? 0) + 1;
    _counters[namespace] = n;
    return '$namespace-${n.toString().padLeft(4, '0')}';
  }
}
