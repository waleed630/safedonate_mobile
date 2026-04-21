import 'package:intl/intl.dart';

class Formatters {
  static final _money = NumberFormat.currency(symbol: r'$');

  static String money(num amount) => _money.format(amount);

  static String date(DateTime? d) {
    if (d == null) return '';
    return DateFormat.yMMMd().format(d.toLocal());
  }
}
