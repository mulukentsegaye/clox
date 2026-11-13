import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/course_model.dart';
import '../models/task_model.dart';

/// Service responsible for keeping the native Android Home Screen Widget in sync
/// with the user's latest upcoming deliverables and countdown telemetry.
class WidgetSyncService {
  static const MethodChannel _channel = MethodChannel('com.example.s_tracker/widget');

  /// Filters, sorts, and synchronizes incomplete deliverables with the home screen widget.
  static Future<void> syncUpcomingTasks(List<CourseModel> courses) async {
    // Only dispatch native channel calls on Android in non-web environments
    if (kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android) return;

    try {
      final upcomingTasks = <Map<String, dynamic>>[];

      for (final course in courses) {
        for (final task in course.tasks) {
          if (!task.isCompleted) {
            upcomingTasks.add({
              'task': task,
              'course_code': (course.code != null && course.code!.trim().isNotEmpty)
                  ? course.code!.trim()
                  : (course.name.length > 5
                      ? course.name.substring(0, 5).toUpperCase()
                      : course.name.toUpperCase()),
              'course_name': course.name,
            });
          }
        }
      }

      // Sort ascending by due date (nearest deadline first)
      upcomingTasks.sort((a, b) {
        final taskA = a['task'] as TaskModel;
        final taskB = b['task'] as TaskModel;
        return taskA.dueDate.compareTo(taskB.dueDate);
      });

      final payload = {
        'tasks': upcomingTasks.map((item) {
          final task = item['task'] as TaskModel;
          return {
            'id': task.id,
            'title': task.title,
            'course_code': item['course_code'],
            'course_name': item['course_name'],
            'countdown': task.countdownLabel,
            'formatted_date': task.formattedDate,
            'is_urgent': task.isUrgent,
            'is_overdue': task.isOverdue,
            'due_date_iso': task.dueDate.toIso8601String(),
          };
        }).toList(),
      };

      final jsonString = jsonEncode(payload);
      await _channel.invokeMethod('updateWidgetData', {'data': jsonString});
    } catch (e) {
      // Gracefully silent on non-device / mock test runners
      if (e is! MissingPluginException) {
        debugPrint('Widget sync status: $e');
      }
    }
  }

  /// Triggers a re-render of active widgets
  static Future<void> refreshWidgets() async {
    if (kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android) return;

    try {
      await _channel.invokeMethod('syncWidget');
    } catch (e) {
      if (e is! MissingPluginException) {
        debugPrint('Widget refresh status: $e');
      }
    }
  }
}
