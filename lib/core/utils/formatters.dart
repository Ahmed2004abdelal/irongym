String _two(int value) => value.toString().padLeft(2, '0');

String formatDate(DateTime date) =>
    '${_two(date.day)}/${_two(date.month)}/${date.year}';

String formatTime(DateTime time) => '${_two(time.hour)}:${_two(time.minute)}';

String formatMoney(int piasters) =>
    '${(piasters / 100).toStringAsFixed(piasters % 100 == 0 ? 0 : 2)} ج.م';

/// بيحول الأرقام العربية (٠-٩) لأرقام إنجليزية
String normalizeDigits(String input) => input.trim().replaceAllMapped(
      RegExp('[٠-٩]'),
      (match) => '${match[0]!.codeUnitAt(0) - 0x0660}',
    );

/// يقرا تاريخ بصيغة يوم/شهر/سنة، ويرجع null لو مش صحيح
DateTime? parseDate(String input) {
  final match = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$')
      .firstMatch(normalizeDigits(input));
  if (match == null) return null;

  final day = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  final year = int.parse(match[3]!);
  final date = DateTime(year, month, day);
  // DateTime بيقبل 31/02 ويرحلها لمارس، فلازم نتأكد
  return date.day == day && date.month == month ? date : null;
}
