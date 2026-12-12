import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final _full = NumberFormat.decimalPattern('es');
  static final _compact = NumberFormat.compact(locale: 'es');
  static final _oneDecimal = NumberFormat('#,##0.0', 'es');
  static final _date = DateFormat('dd/MM/yyyy');

  static String count(int value) => _full.format(value);

  // intl escribe "18,1 mil M" para miles de millones; ese caso se arma aparte.
  static String compactCount(int value) {
    if (value >= 1000000000) {
      return '${_oneDecimal.format(value / 1000000000)} mil millones';
    }
    return _compact.format(value);
  }

  static String date(DateTime? value) =>
      value == null ? 'Sin fecha' : _date.format(value);
}
