import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'en_PH',
    symbol: '₱',
    decimalDigits: 2,
  );

  static final NumberFormat _compactCurrency = NumberFormat.compactCurrency(
    locale: 'en_PH',
    symbol: '₱',
  );

  static final DateFormat _dateFormat = DateFormat('MMM d, yyyy');
  static final DateFormat _dateTimeFormat = DateFormat('MMM d, yyyy • h:mm a');
  static final DateFormat _timeFormat = DateFormat('h:mm a');
  static final DateFormat _shortDate = DateFormat('MM/dd/yyyy');

  /// Format number as Philippine Peso currency
  static String currency(double amount) {
    return _currencyFormat.format(amount);
  }

  /// Compact currency format (e.g. ₱1.2K)
  static String compactCurrency(double amount) {
    return _compactCurrency.format(amount);
  }

  /// Format date as "Jan 1, 2024"
  static String date(DateTime date) {
    return _dateFormat.format(date);
  }

  /// Format date and time as "Jan 1, 2024 • 2:30 PM"
  static String dateTime(DateTime date) {
    return _dateTimeFormat.format(date);
  }

  /// Format time as "2:30 PM"
  static String time(DateTime date) {
    return _timeFormat.format(date);
  }

  /// Format weight in kg with 1 decimal place
  static String weight(double kg) {
    return '${kg.toStringAsFixed(1)} kg';
  }

  /// Format duration in minutes to readable string
  static String duration(int minutes) {
    if (minutes < 60) {
      return '$minutes min';
    }
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (mins == 0) return '$hours hr';
    return '$hours hr $mins min';
  }

  /// Format percentage with 1 decimal place
  static String percentage(double value) {
    return '${value.toStringAsFixed(1)}%';
  }

  /// Format phone number to +63 format
  static String phoneNumber(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('09') && digits.length == 11) {
      return '+63${digits.substring(1)}';
    }
    if (digits.startsWith('63') && digits.length == 12) {
      return '+$digits';
    }
    if (digits.startsWith('9') && digits.length == 10) {
      return '+63$digits';
    }
    return raw;
  }

  /// Short date format MM/dd/yyyy
  static String shortDate(DateTime date) {
    return _shortDate.format(date);
  }
}

