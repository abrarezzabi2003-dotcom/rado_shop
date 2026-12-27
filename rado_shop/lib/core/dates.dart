const List<String> _months = [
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

/// December 2026
String monthLabel(DateTime date) => '${_months[date.month - 1]} ${date.year}';

/// 27 December 2026
String dayLabel(DateTime date) => '${date.day} ${monthLabel(date)}';

/// 27 December 2026, 09:05
String timeLabel(DateTime date) => '${dayLabel(date)}, ${clockLabel(date)}';

/// 09:05
String clockLabel(DateTime date) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(date.hour)}:${two(date.minute)}';
}

bool isToday(DateTime date) {
  final now = DateTime.now();
  return date.year == now.year &&
      date.month == now.month &&
      date.day == now.day;
}
