import 'package:flutter_test/flutter_test.dart';
import 'package:s_tracker/core/utils/date_formatter.dart';
import 'package:s_tracker/models/course_model.dart';
import 'package:s_tracker/models/chapter_model.dart';
import 'package:s_tracker/services/local_tracker_service.dart';
import 'package:s_tracker/state/tracker_controller.dart';
import 'package:s_tracker/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Course progress calculation formula is accurate', () {
    final course = CourseModel(
      id: 'c1',
      name: 'Test Course',
      chapters: [
        const ChapterModel(id: '1', courseId: 'c1', title: 'Ch 1', isCompleted: true),
        const ChapterModel(id: '2', courseId: 'c1', title: 'Ch 2', isCompleted: true),
        const ChapterModel(id: '3', courseId: 'c1', title: 'Ch 3', isCompleted: false),
        const ChapterModel(id: '4', courseId: 'c1', title: 'Ch 4', isCompleted: false),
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

    expect(DateFormatter.getCountdownLabel(today), 'DUE TODAY');
    expect(DateFormatter.getCountdownLabel(tomorrow), 'T-1 DAY');
    expect(DateFormatter.getCountdownLabel(fourDaysLater), 'T-4 DAYS');
    expect(DateFormatter.getCountdownLabel(twoDaysAgo), 'OVERDUE +2D');
    expect(DateFormatter.getCountdownLabel(tomorrow, isCompleted: true), 'DONE');
  });

  testWidgets('Renders S-Tracker Dashboard with local storage', (WidgetTester tester) async {
    final repository = LocalTrackerService();
    final controller = TrackerController(repository: repository);

    await tester.pumpWidget(STrackerApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('SYS_TRACKER // v2.6'), findsOneWidget);
    expect(find.text('ACADEMICS'), findsOneWidget);
    expect(find.textContaining('ENROLLED COURSES'), findsOneWidget);
  });
}
