import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:s_tracker/models/task_model.dart';
import 'package:s_tracker/services/local_tracker_service.dart';
import 'package:s_tracker/state/tracker_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TrackerController & Local Persistence Integration', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Creating courses and adding tasks persists to local storage', () async {
      final repository1 = LocalTrackerService();
      final controller1 = TrackerController(repository: repository1);
      await controller1.loadCourses();

      // 1. Add course
      final course = await controller1.addCourse(
        name: 'Database Management Systems',
        code: 'CS 340',
        colorHex: '#00E599',
        initialChapters: 2,
      );
      expect(course, isNotNull);
      expect(controller1.courses.length, 1);
      expect(controller1.courses.first.name, 'Database Management Systems');
      expect(controller1.courses.first.chapters.length, 2);

      // 2. Add task
      final dueDate = DateTime.now().add(const Duration(days: 4));
      await controller1.addTask(
        courseId: course!.id,
        title: 'Project Milestone 1 - Schema Design',
        type: DeliverableType.assignment,
        dueDate: dueDate,
      );

      final currentCourse = controller1.getCourse(course.id);
      expect(currentCourse?.tasks.length, 1);
      expect(currentCourse?.tasks.first.title, 'Project Milestone 1 - Schema Design');
      expect(currentCourse?.tasks.first.isCompleted, isFalse);

      // 3. Toggle task completion
      final taskId = currentCourse!.tasks.first.id;
      await controller1.toggleTask(
        courseId: course.id,
        taskId: taskId,
        isCompleted: true,
      );
      expect(controller1.getCourse(course.id)?.tasks.first.isCompleted, isTrue);

      // 4. Add another chapter
      await controller1.addChapter(
        courseId: course.id,
        title: 'Relational Algebra & Normalization',
        chapterNumber: 3,
      );
      expect(controller1.getCourse(course.id)?.chapters.length, 3);

      // 5. Toggle chapter completion
      final chapterId = controller1.getCourse(course.id)!.chapters.first.id;
      await controller1.toggleChapter(
        courseId: course.id,
        chapterId: chapterId,
        isCompleted: true,
      );
      expect(controller1.getCourse(course.id)!.chapters.first.isCompleted, isTrue);

      // 6. Simulate cold app restart: new repository & new controller
      final repository2 = LocalTrackerService();
      final controller2 = TrackerController(repository: repository2);
      await controller2.loadCourses();

      expect(controller2.courses.length, 1);
      final reloadedCourse = controller2.getCourse(course.id);
      expect(reloadedCourse, isNotNull);
      expect(reloadedCourse?.name, 'Database Management Systems');
      expect(reloadedCourse?.chapters.length, 3);
      expect(reloadedCourse?.chapters.first.isCompleted, isTrue);
      expect(reloadedCourse?.tasks.length, 1);
      expect(reloadedCourse?.tasks.first.title, 'Project Milestone 1 - Schema Design');
      expect(reloadedCourse?.tasks.first.isCompleted, isTrue);

      // 7. Delete task and verify persistence
      await controller2.deleteTask(course.id, taskId);
      expect(controller2.getCourse(course.id)?.tasks.isEmpty, isTrue);

      // 8. Verify deletion persists on restart
      final repository3 = LocalTrackerService();
      final controller3 = TrackerController(repository: repository3);
      await controller3.loadCourses();
      expect(controller3.getCourse(course.id)?.tasks.isEmpty, isTrue);
    });
  });
}
