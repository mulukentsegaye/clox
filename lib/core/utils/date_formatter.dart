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
  static int getDaysDifference(DateTime dueDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return target.difference(today).inDays;
  }

  /// Clean, concise countdown string that never overflows in badges.
  static String getCountdownLabel(DateTime dueDate, {bool isCompleted = false}) {
    if (isCompleted) return 'Done';

    final days = getDaysDifference(dueDate);

    if (days < -1) {
      return '${-days}d overdue';
    } else if (days == -1) {
      return '1d overdue';
    } else if (days == 0) {
      return 'Due today';
    } else if (days == 1) {
      return '1d left';
    } else {
      return '${days}d left';
    }
  }

  /// Detailed string for headers/tooltips.
  static String getDetailedCountdown(DateTime dueDate, {bool isCompleted = false}) {
    if (isCompleted) return 'Completed';
    final days = getDaysDifference(dueDate);
    if (days < -1) return '${-days} days overdue';
    if (days == -1) return '1 day overdue';
    if (days == 0) return 'Due today';
    if (days == 1) return '1 day left';
    return '$days days left';
  }

  /// Returns true if the task is due soon (today or within 3 days).
  static bool isUrgent(DateTime dueDate, {bool isCompleted = false}) {
    if (isCompleted) return false;
    final days = getDaysDifference(dueDate);
    return days >= 0 && days <= 3;
  }

  /// Returns true if overdue.
  static bool isOverdue(DateTime dueDate, {bool isCompleted = false}) {
    if (isCompleted) return false;
    final days = getDaysDifference(dueDate);
    return days < 0;
  }
}
