import 'package:intl/intl.dart';

class RupiahFormatter {
  static final NumberFormat _decimal = NumberFormat.decimalPattern('id_ID');
  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String format(int amount, {bool withSymbol = true}) {
    return withSymbol ? _currency.format(amount) : _decimal.format(amount);
  }
}