const List<String> monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String monthName(int month) => monthNames[month - 1];

String formatMonthYear(DateTime date) =>
    '${monthName(date.month)} ${date.year}';

String formatIsoDate(DateTime date) {
  final year = date.year.toString();
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// Adds months without overflowing (e.g., Jan 31 + 1 month = Feb 28/29).
DateTime addMonths(DateTime date, int months) {
  final lastDay = DateTime(date.year, date.month + months + 1, 0).day;
  final day = date.day > lastDay ? lastDay : date.day;
  return DateTime(date.year, date.month + months, day);
}
