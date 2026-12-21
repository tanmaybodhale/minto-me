import 'package:intl/intl.dart';

class Formatters {
  const Formatters._();

  static final _currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
  static final _date = DateFormat('d MMM yyyy');
  static final _dateTime = DateFormat('d MMM yyyy, h:mm a');

  static String currency(num amount) => _currency.format(amount);
  static String date(DateTime date) => _date.format(date);
  static String dateTime(DateTime date) => _dateTime.format(date);

  static String discountPercent(num mrp, num price) {
    if (mrp <= 0 || price >= mrp) return '';
    final pct = ((mrp - price) / mrp * 100).round();
    return '$pct% OFF';
  }
}
