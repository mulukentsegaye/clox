import '../models/chapter_model.dart';
import '../models/course_model.dart';
import '../models/task_model.dart';

abstract class TrackerRepository {
  /// Fetches all courses with their associated chapters and deliverables
  Future<List<CourseModel>> getCoursesWithDetails();

  /// Creates a new course, optionally generating [initialChapters] chapters
  Future<CourseModel> createCourse({
    required String name,
    String? code,
    String? colorHex,
    int initialChapters = 0,
  });

  /// Deletes a course and all associated chapters and tasks
  Future<void> deleteCourse(String courseId);

  /// Adds a single chapter to a course
  Future<ChapterModel> addChapter({
    required String courseId,
    required String title,
    required int chapterNumber,
  });

  /// Adds multiple numbered chapters to a course at once (e.g., chapters 1..N)
  Future<List<ChapterModel>> addChaptersBatch({
    required String courseId,
    required int count,
    int startingNumber = 1,
  });

  /// Toggles the completion status of a chapter
  Future<void> toggleChapterCompletion({
    required String chapterId,
    required bool isCompleted,
  });

  /// Deletes a chapter
  Future<void> deleteChapter(String chapterId);

  /// Adds a new deliverable task to a course
  Future<TaskModel> addTask({
    required String courseId,
    required String title,
    required DeliverableType type,
    required DateTime dueDate,
  });

  /// Toggles the completion status of a deliverable task
  Future<void> toggleTaskCompletion({
    required String taskId,
    required bool isCompleted,
  });

  /// Deletes a deliverable task
  Future<void> deleteTask(String taskId);

  /// Exports all data as a formatted JSON backup string
  Future<String> exportBackupJson();

  /// Imports data from a JSON backup string. If [replaceAll] is true, existing data is overwritten.
  Future<int> importBackupJson(String jsonString, {bool replaceAll = false});

  /// Wipes all local courses, chapters, and tasks
  Future<void> clearAllData();
}
