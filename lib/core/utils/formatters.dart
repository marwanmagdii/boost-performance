import 'package:intl/intl.dart';

/// Postel's Law utilities: accept Arabic/Latin digits, flexible plates, phones with or without +20.
/// Always display normalized Latin digits in both Arabic and English.
abstract final class AppFormatters {
  static const Map<String, String> _arabicDigits = {
    '٠': '0',
    '١': '1',
    '٢': '2',
    '٣': '3',
    '٤': '4',
    '٥': '5',
    '٦': '6',
    '٧': '7',
    '٨': '8',
    '٩': '9',
    '۰': '0',
    '۱': '1',
    '۲': '2',
    '۳': '3',
    '۴': '4',
    '۵': '5',
    '۶': '6',
    '۷': '7',
    '۸': '8',
    '۹': '9',
  };

  /// Converts Arabic-Indic digits to Latin digits and strips commas/spaces.
  static String normalizeDigits(String input) {
    final buffer = StringBuffer();
    for (final char in input.split('')) {
      buffer.write(_arabicDigits[char] ?? char);
    }
    return buffer.toString();
  }

  /// Parses an integer from Arabic or Latin digits (ignoring commas and whitespace).
  static int? parseInt(String input) {
    final clean = normalizeDigits(input).replaceAll(RegExp(r'[\s,]'), '');
    return int.tryParse(clean);
  }

  /// Parses a double from Arabic or Latin digits.
  static double? parseDouble(String input) {
    final clean = normalizeDigits(input).replaceAll(RegExp(r'[\s,]'), '');
    return double.tryParse(clean);
  }

  /// Normalizes Egyptian mobile numbers (accepts 01..., +201..., 201..., spaces, Arabic digits).
  static String normalizeEgyptPhone(String input) {
    final digits = normalizeDigits(input).replaceAll(RegExp(r'[^\d+]'), '');
    if (digits.startsWith('+20')) {
      final rest = digits.substring(3);
      return rest.startsWith('0') ? '+20 ${rest.substring(1)}' : '+20 $rest';
    }
    if (digits.startsWith('20') && digits.length >= 12) {
      return '+20 ${digits.substring(2)}';
    }
    if (digits.startsWith('0') && digits.length == 11) {
      return '+20 ${digits.substring(1)}';
    }
    return digits;
  }

  static bool isValidEgyptPhone(String input) {
    final digits = normalizeDigits(input).replaceAll(RegExp(r'[^\d]'), '');
    if (digits.length == 11 && digits.startsWith('01')) return true;
    if (digits.length == 12 && digits.startsWith('201')) return true;
    if (digits.length == 10 && digits.startsWith('1')) return true;
    return false;
  }

  static String number(num value) {
    return NumberFormat('#,##0', 'en_US').format(value);
  }

  static String decimal(num value) {
    if (value == value.roundToDouble()) {
      return NumberFormat('#,##0', 'en_US').format(value);
    }
    return NumberFormat('#,##0.##', 'en_US').format(value);
  }

  static String price(num amount, String languageCode) {
    final formatted = number(amount.round());
    return languageCode == 'ar' ? '$formatted ج.م' : '$formatted EGP';
  }

  static String dateShort(DateTime date, String languageCode) {
    // Always render Latin digits by formatting day/year with en_US and month name localized.
    final month = DateFormat.MMM(languageCode).format(date);
    return '${date.day} $month ${date.year}';
  }

  static String monthYear(DateTime date, String languageCode) {
    final month = DateFormat.MMMM(languageCode).format(date);
    return '$month ${date.year}';
  }
}
