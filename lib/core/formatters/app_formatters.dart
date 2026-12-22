import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';

/// Shared Persian calendar and Rial formatting for every feature.
class AppFormatters {
  AppFormatters._();

  static const _persianDigits = '۰۱۲۳۴۵۶۷۸۹';
  static const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

  static String _localizeDigits(String value) {
    var result = value;
    for (var i = 0; i < 10; i++) {
      result = result.replaceAll('$i', _persianDigits[i]);
      result = result.replaceAll(_arabicDigits[i], _persianDigits[i]);
    }
    return result;
  }

  static String rial(int? value) {
    final number = value ?? 0;
    final grouped = NumberFormat('#,##0', 'en_US').format(number)
        .replaceAll(',', '٬');
    return _localizeDigits(grouped);
  }

  static int? parseRial(String value) {
    final normalized = value
        .replaceAll('٬', '')
        .replaceAll(',', '')
        .replaceAll('،', '')
        .replaceAll(' ', '')
        .replaceAll(_arabicDigits[0], '0')
        .replaceAll(_arabicDigits[1], '1')
        .replaceAll(_arabicDigits[2], '2')
        .replaceAll(_arabicDigits[3], '3')
        .replaceAll(_arabicDigits[4], '4')
        .replaceAll(_arabicDigits[5], '5')
        .replaceAll(_arabicDigits[6], '6')
        .replaceAll(_arabicDigits[7], '7')
        .replaceAll(_arabicDigits[8], '8')
        .replaceAll(_arabicDigits[9], '9')
        .replaceAll(_persianDigits[0], '0')
        .replaceAll(_persianDigits[1], '1')
        .replaceAll(_persianDigits[2], '2')
        .replaceAll(_persianDigits[3], '3')
        .replaceAll(_persianDigits[4], '4')
        .replaceAll(_persianDigits[5], '5')
        .replaceAll(_persianDigits[6], '6')
        .replaceAll(_persianDigits[7], '7')
        .replaceAll(_persianDigits[8], '8')
        .replaceAll(_persianDigits[9], '9');
    return int.tryParse(normalized);
  }

  static String date(DateTime? value) {
    if (value == null) return '—';
    final jalali = Jalali.fromDateTime(value);
    return _localizeDigits(
      '${jalali.year}/${jalali.month.toString().padLeft(2, '0')}/${jalali.day.toString().padLeft(2, '0')}',
    );
  }

  static DateTime dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static Future<DateTime?> pickDate(
    BuildContext context, {
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
  }) async {
    final picked = await showPersianDatePicker(
      context: context,
      initialDate: Jalali.fromDateTime(initialDate ?? DateTime.now()),
      firstDate: Jalali.fromDateTime(firstDate ?? DateTime(1300, 1, 1)),
      lastDate: Jalali.fromDateTime(lastDate ?? DateTime(1500, 12, 29)),
      initialEntryMode: PersianDatePickerEntryMode.calendarOnly,
    );
    return picked?.toDateTime();
  }
}


/// Adds a three-digit grouping separator while the user types a Rial amount.
class RialInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text
        .replaceAll(RegExp(r'[^0-9۰-۹٠-٩]'), '');
    if (digits.isEmpty) return const TextEditingValue();
    final parsed = AppFormatters.parseRial(digits);
    if (parsed == null) return oldValue;
    final formatted = AppFormatters.rial(parsed);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
