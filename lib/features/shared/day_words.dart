const _months = [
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

/// Says a day, such as "2 November 2026", or without its year.
String describeDay(DateTime day, {bool hasYear = true}) {
  final words = '${day.day} ${_months[day.month - 1]}';
  return hasYear ? '$words ${day.year}' : words;
}
