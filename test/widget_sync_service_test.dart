import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:clox/models/course_model.dart';
import 'package:clox/models/task_model.dart';
import 'package:clox/services/widget_sync_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WidgetSyncService Tests', () {
    test('Handles syncUpcomingTasks without error', () async {
      final now = DateTime.now();
      final courses = [
        CourseModel(
          id: 'course-1',
          name: 'Computer Networks',
          code: 'CS301',
          tasks: [
            TaskModel(
              id: 'task-1',
              courseId: 'course-1',
              title: 'Lab Report 1',
              type: DeliverableType.assignment,
              dueDate: now.add(const Duration(days: 2)),
              isCompleted: false,
            ),
            TaskModel(
              id: 'task-2',
              courseId: 'course-1',
              title: 'Midterm',
              type: DeliverableType.midExam,
              dueDate: now.add(const Duration(days: 5)),
              isCompleted: true, // completed tasks should not be in upcoming
            ),
          ],
        ),
      ];

      // Verifies sync call runs safely across target platforms
      await expectLater(
        WidgetSyncService.syncUpcomingTasks(courses),
        completes,
      );
    });

    test('Handles empty courses list gracefully', () async {
      await expectLater(
        WidgetSyncService.syncUpcomingTasks([]),
        completes,
      );
    });
  });
}
