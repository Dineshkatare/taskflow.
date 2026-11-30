import 'package:intl/intl.dart';

/// Short label for a due date: "Today", "Tomorrow", "Yesterday", or a date
/// such as "Dec 4, 2026".
String dueDateLabel(DateTime date, {DateTime? now}) {
  final today = _dateOnly(now ?? DateTime.now());
  final difference = _dateOnly(date).difference(today).inDays;
  return switch (difference) {
    0 => 'Today',
    1 => 'Tomorrow',
    -1 => 'Yesterday',
    _ => DateFormat.yMMMd().format(date),
  };
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
