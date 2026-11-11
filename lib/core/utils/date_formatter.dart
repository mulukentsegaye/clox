import 'package:intl/intl.dart';

class DateFormatter {
  static final DateFormat _readableFormat = DateFormat('MMM d, yyyy');
  static final DateFormat _shortFormat = DateFormat('MMM d');

  /// Formats date to a human readable string like 'Nov 14, 2026'.
  static String formatReadable(DateTime date) {
    return _readableFormat.format(date.toLocal());
  }

  /// Formats date short like 'Nov 14'.
  static String formatShort(DateTime date) {
    return _shortFormat.format(date.toLocal());
  }

  /// Calculates the integer number of calendar days left until [dueDate].
  /// Normalized to the start of today and start of due date.
  static int getDaysDifference(DateTime dueDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return target.difference(today).inDays;
  }

  /// Returns a clean, concise countdown string.
  /// Examples: 'Due today', '1 day left', '4 days left', '2 days overdue', 'Completed'.
  static String getCountdownLabel(DateTime dueDate, {bool isCompleted = false}) {
    if (isCompleted) return 'Completed';

    final days = getDaysDifference(dueDate);

    if (days < -1) {
      return '${-days} days overdue';
    } else if (days == -1) {
      return '1 day overdue';
    } else if (days == 0) {
      return 'Due today';
    } else if (days == 1) {
      return '1 day left';
    } else {
      return '$days days left';
    }
  }

  /// Returns true if the task is due soon (today or within the next 3 days) and not overdue.
  static bool isUrgent(DateTime dueDate, {bool isCompleted = false}) {
    if (isCompleted) return false;
    final days = getDaysDifference(dueDate);
    return days >= 0 && days <= 3;
  }

  /// Returns true if the task deadline has passed and it is not completed.
  static bool isOverdue(DateTime dueDate, {bool isCompleted = false}) {
    if (isCompleted) return false;
    final days = getDaysDifference(dueDate);
    return days < 0;
  }
}
