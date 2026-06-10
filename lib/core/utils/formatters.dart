import 'package:ecommerce/core/constants/app_constants.dart';
import 'package:intl/intl.dart';

/// Helpers for formatting money and dates consistently across the UI.
class Formatters {
  const Formatters._();

  static final NumberFormat _currency = NumberFormat.currency(
    symbol: AppConstants.currencySymbol,
    decimalDigits: 2,
  );

  static String price(num value) => _currency.format(value);

  static String date(DateTime date) =>
      DateFormat('MMM d, yyyy').format(date.toLocal());

  static String dateTime(DateTime date) =>
      DateFormat('MMM d, yyyy • h:mm a').format(date.toLocal());

  /// Short order reference derived from a UUID.
  static String orderRef(String id) =>
      '#${id.replaceAll('-', '').substring(0, 8).toUpperCase()}';
}
