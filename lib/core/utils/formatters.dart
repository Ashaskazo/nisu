import 'package:intl/intl.dart';

/// Indian Rupee formatting matching `new Intl.NumberFormat('en-IN', {style:'currency',currency:'INR',maximumFractionDigits:0})`.
abstract final class Formatters {
  static final NumberFormat _inr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final DateFormat _orderDate = DateFormat('d MMM yyyy, h:mm a');
  static final DateFormat _shortDate = DateFormat('d MMM yyyy');

  static String inr(int rupees) => _inr.format(rupees);

  static String orderDate(DateTime dt) => _orderDate.format(dt);

  static String shortDate(DateTime dt) => _shortDate.format(dt);
}
