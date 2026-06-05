import 'package:intl/intl.dart';

String formatCurrency(num value) {
  return NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  ).format(value);
}

String formatDate(DateTime value) {
  return DateFormat('dd/MM/yyyy').format(value);
}

String formatDateTime(DateTime value) {
  return DateFormat('dd/MM/yyyy HH:mm').format(value);
}
