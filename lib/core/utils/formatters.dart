import 'package:intl/intl.dart';

class Formatters {
  const Formatters._();

  static final _money = NumberFormat.currency(locale: 'en_GB', symbol: '£');
  static final _dateTime = DateFormat('dd MMM yyyy, HH:mm');
  static final _time = DateFormat('HH:mm');

  static String money(num value) => _money.format(value);
  static String dateTime(DateTime value) => _dateTime.format(value);
  static String time(DateTime value) => _time.format(value);
}
