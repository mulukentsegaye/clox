import 'package:intl/intl.dart';

class DateFormatter {
  static final DateFormat _readableFormat = DateFormat('yyyy.MM.dd');
  static final DateFormat _shortFormat = DateFormat('MM.dd');

  /// Formats date to a high-tech ISO-style string like '2026.11.14'.
  static String formatReadable(DateTime date) {
    return _readableFormat.format(date.toLocal());
  }

  /// Formats date short like '11.14'.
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

  /// Clean, high-tech countdown label (e.g. 'DUE TODAY', 'T-1 DAY', 'T-4 DAYS', 'OVERDUE +2D', 'DONE').
  static String getCountdownLabel(DateTime dueDate, {bool isCompleted = false}) {
    if (isCompleted) return 'DONE';

    final days = getDaysDifference(dueDate);

    if (days < -1) {
      return 'OVERDUE +${-days}D';
    } else if (days == -1) {
      return 'OVERDUE +1D';
    } else if (days == 0) {
      return 'DUE TODAY';
    } else if (days == 1) {
      return 'T-1 DAY';
    } else {
      return 'T-$days DAYS';
    }
  }

  /// Returns true if the task is due soon (today or within 3 days) and not completed.
  static bool isUrgent(DateTime dueDate, {bool isCompleted = false}) {
    if (isCompleted) return false;
    final days = getDaysDifference(dueDate);
    return days >= 0 && days <= 3;
  }

  /// Returns true if deadline has passed and not completed.
  static bool isOverdue(DateTime dueDate, {bool isCompleted = false}) {
    if (isCompleted) return false;
    final days = getDaysDifference(dueDate);
    return days < 0;
  }
}
