import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:s_tracker/models/task_model.dart';
import 'package:s_tracker/services/local_tracker_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalTrackerService Persistence Tests (Zero Demo Data)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Initializes with empty clean storage (zero demo courses)', () async {
      final service = LocalTrackerService();
      final courses = await service.getCoursesWithDetails();

      expect(courses.isEmpty, isTrue);
    });

    test('Persists new course and reloads it on a fresh service instance', () async {
      final service1 = LocalTrackerService();
      await service1.createCourse(
        name: 'Operating Systems',
        code: 'CS 401',
        colorHex: '#00E599',
        initialChapters: 3,
      );

      final courses1 = await service1.getCoursesWithDetails();
      expect(courses1.length, 1);
      final newCourse = courses1.firstWhere((c) => c.code == 'CS 401');
      expect(newCourse.name, 'Operating Systems');
      expect(newCourse.chapters.length, 3);

      // Create a brand new service instance to simulate app relaunch
      final service2 = LocalTrackerService();
      final courses2 = await service2.getCoursesWithDetails();
      expect(courses2.length, 1);
      expect(courses2.first.name, 'Operating Systems');
      expect(courses2.first.chapters.length, 3);
    });

    test('Persists course deletion and respects it across restarts', () async {
      final service1 = LocalTrackerService();
      final course = await service1.createCourse(name: 'Database Systems', code: 'CS 440');
      expect((await service1.getCoursesWithDetails()).length, 1);

      await service1.deleteCourse(course.id);
      expect((await service1.getCoursesWithDetails()).length, 0);

      // Verify across fresh instance
      final service2 = LocalTrackerService();
      expect((await service2.getCoursesWithDetails()).length, 0);
    });

    test('Persists chapter addition, completion toggle, batch add, and deletion', () async {
      final service1 = LocalTrackerService();
      final course = await service1.createCourse(name: 'Algorithms', code: 'CS 301', initialChapters: 2);

      // Toggle chapter 1
      final ch1 = course.chapters.first;
      await service1.toggleChapterCompletion(chapterId: ch1.id, isCompleted: true);

      // Batch add 3 chapters
      await service1.addChaptersBatch(courseId: course.id, count: 3);

      final courses1 = await service1.getCoursesWithDetails();
      final updatedCourse = courses1.first;
      expect(updatedCourse.chapters.length, 5); // 2 initial + 3 batch
      expect(updatedCourse.completedChapters, 1);
      expect(updatedCourse.progressPercentage, 20.0);

      // Reload fresh instance
      final service2 = LocalTrackerService();
      final courses2 = await service2.getCoursesWithDetails();
      expect(courses2.first.chapters.length, 5);
      expect(courses2.first.completedChapters, 1);
      expect(courses2.first.progressPercentage, 20.0);

      // Delete chapter
      await service2.deleteChapter(ch1.id);
      final coursesAfterDelete = await service2.getCoursesWithDetails();
      expect(coursesAfterDelete.first.chapters.length, 4);
      expect(coursesAfterDelete.first.completedChapters, 0);
      expect(coursesAfterDelete.first.progressPercentage, 0.0);
    });

    test('Persists task addition, completion toggle, and deletion', () async {
      final service1 = LocalTrackerService();
      final course = await service1.createCourse(name: 'Networks', code: 'CS 455');

      final task = await service1.addTask(
        courseId: course.id,
        title: 'Project 1: WireShark',
        type: DeliverableType.assignment,
        dueDate: DateTime.now().add(const Duration(days: 3)),
      );

      final courses1 = await service1.getCoursesWithDetails();
      expect(courses1.first.tasks.length, 1);
      expect(courses1.first.nextTaskDue?.title, 'Project 1: WireShark');

      // Toggle task completion
      await service1.toggleTaskCompletion(taskId: task.id, isCompleted: true);

      final service2 = LocalTrackerService();
      final courses2 = await service2.getCoursesWithDetails();
      expect(courses2.first.tasks.first.isCompleted, isTrue);
      expect(courses2.first.nextTaskDue, isNull);

      // Delete task
      await service2.deleteTask(task.id);
      final courses3 = await service2.getCoursesWithDetails();
      expect(courses3.first.tasks.isEmpty, isTrue);
    });

    test('Handles corrupted SharedPreferences data gracefully without crashing', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('s_tracker_user_courses_v1', 'INVALID_JSON_CORRUPTED');

      final service = LocalTrackerService();
      final courses = await service.getCoursesWithDetails();
      expect(courses.isEmpty, isTrue);
    });
  });
}
