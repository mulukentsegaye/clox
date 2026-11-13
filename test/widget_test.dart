import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:clox/core/utils/date_formatter.dart';
import 'package:clox/models/course_model.dart';
import 'package:clox/models/chapter_model.dart';
import 'package:clox/models/task_model.dart';
import 'package:clox/services/local_tracker_service.dart';
import 'package:clox/state/tracker_controller.dart';
import 'package:clox/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Course progress calculation formula is accurate', () {
    final course = CourseModel(
      id: 'c1',
      name: 'Compiler Design',
      chapters: const [
        ChapterModel(id: '1', courseId: 'c1', title: 'Lexical Analysis', isCompleted: true),
        ChapterModel(id: '2', courseId: 'c1', title: 'Parsing & ASTs', isCompleted: true),
        ChapterModel(id: '3', courseId: 'c1', title: 'Semantic Analysis', isCompleted: false),
        ChapterModel(id: '4', courseId: 'c1', title: 'Code Generation', isCompleted: false),
      ],
    );

    expect(course.totalChapters, 4);
    expect(course.completedChapters, 2);
    expect(course.progressPercentage, 50.0);
    expect(course.progressRatio, 0.5);
  });

  test('Countdown logic calculates days difference accurately', () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final fourDaysLater = today.add(const Duration(days: 4));
    final twoDaysAgo = today.subtract(const Duration(days: 2));

    expect(DateFormatter.getCountdownLabel(today), 'Due today');
    expect(DateFormatter.getCountdownLabel(tomorrow), '1 day left');
    expect(DateFormatter.getCountdownLabel(fourDaysLater), '4 days left');
    expect(DateFormatter.getCountdownLabel(twoDaysAgo), '2 days overdue');
    expect(DateFormatter.getCountdownLabel(tomorrow, isCompleted: true), 'Completed');
  });

  test('LocalTrackerService starts completely empty with no demo data', () async {
    final repository = LocalTrackerService();
    final initialCourses = await repository.getCoursesWithDetails();
    expect(initialCourses.isEmpty, true);

    // Create a new real course
    final newCourse = await repository.createCourse(
      name: 'Distributed Systems',
      code: 'CS 452',
      initialChapters: 4,
    );

    expect(newCourse.name, 'Distributed Systems');
    expect(newCourse.code, 'CS 452');
    expect(newCourse.chapters.length, 4);
    expect(newCourse.progressPercentage, 0.0);

    // Toggle completion of first chapter
    await repository.toggleChapterCompletion(
      chapterId: newCourse.chapters.first.id,
      isCompleted: true,
    );

    final coursesAfterToggle = await repository.getCoursesWithDetails();
    expect(coursesAfterToggle.first.completedChapters, 1);
    expect(coursesAfterToggle.first.progressPercentage, 25.0);

    // Add deliverable
    final task = await repository.addTask(
      courseId: newCourse.id,
      title: 'Lab 1: Raft Consensus',
      type: DeliverableType.assignment,
      dueDate: DateTime.now().add(const Duration(days: 2)),
    );

    final coursesAfterTask = await repository.getCoursesWithDetails();
    expect(coursesAfterTask.first.tasks.length, 1);
    expect(coursesAfterTask.first.tasks.first.title, 'Lab 1: Raft Consensus');
    expect(coursesAfterTask.first.nextTaskDue?.id, task.id);
  });

  testWidgets('Renders clean empty dashboard when no courses are added', (WidgetTester tester) async {
    final repository = LocalTrackerService();
    final controller = TrackerController(repository: repository);

    await tester.pumpWidget(STrackerApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('STUDENT TRACKER'), findsOneWidget);
    expect(find.text('Courses'), findsOneWidget);
    expect(find.text('No courses yet'), findsOneWidget);
    expect(find.text('Add Course'), findsWidgets);
    expect(find.text('Offline'), findsNothing);
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);

    // Tap the hamburger menu button to navigate to Settings
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();

    expect(find.text('SETTINGS'), findsOneWidget);
    expect(find.text('ACADEMIC & DEADLINES'), findsOneWidget);
    expect(find.text('LOCAL DATA & BACKUP'), findsOneWidget);
    expect(find.text('Export Backup (JSON)'), findsOneWidget);
  });
}
