import 'package:intl/intl.dart';

class Formatters {
  static final _currency = NumberFormat('#,##0.00', 'en_US');
  static final _dateShort = DateFormat('dd MMM yyyy');
  static final _dateFull = DateFormat('EEEE, dd MMMM yyyy');
  static final _monthYear = DateFormat('MMM yyyy');

  static String currency(double amount) => 'Rs ${_currency.format(amount)}';
  static String dateShort(DateTime d) => _dateShort.format(d);
  static String dateFull(DateTime d) => _dateFull.format(d);
  static String monthYear(DateTime d) => _monthYear.format(d);

  static String relativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    final diff = today.difference(d).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return '$diff days ago';
    return dateShort(date);
  }
}
