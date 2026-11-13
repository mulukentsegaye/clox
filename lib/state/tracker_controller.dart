import 'package:flutter/material.dart';
import '../models/chapter_model.dart';
import '../models/course_model.dart';
import '../models/task_model.dart';
import '../services/tracker_repository.dart';
import '../services/widget_sync_service.dart';

class TrackerController extends ChangeNotifier {
  final TrackerRepository repository;

  TrackerController({required this.repository}) {
    loadCourses();
  }

  List<CourseModel> _courses = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CourseModel> get courses => List.unmodifiable(_courses);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Total count of active courses
  int get totalCourses => _courses.length;

  /// Count of incomplete tasks due soon (within 3 days) across all enrolled courses
  int get totalUrgentTasks {
    int count = 0;
    for (final c in _courses) {
      for (final t in c.tasks) {
        if (!t.isCompleted && t.isUrgent) {
          count++;
        }
      }
    }
    return count;
  }

  /// Average progress percentage across all courses
  double get averageProgress {
    if (_courses.isEmpty) return 0.0;
    final sum = _courses.fold<double>(0.0, (acc, c) => acc + c.progressPercentage);
    return double.parse((sum / _courses.length).toStringAsFixed(1));
  }

  CourseModel? getCourse(String id) {
    try {
      return _courses.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Synchronize uncompleted deliverables with the native Android widget
  void _syncWidget() {
    WidgetSyncService.syncUpcomingTasks(_courses);
  }

  /// Manually force a widget synchronization
  Future<void> syncWidget() async {
    await WidgetSyncService.syncUpcomingTasks(_courses);
  }

  /// Initial load or manual refresh
  Future<void> loadCourses() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _courses = List<CourseModel>.from(await repository.getCoursesWithDetails());
    } catch (e) {
      _errorMessage = 'Failed to load courses: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
      _syncWidget();
    }
  }

  /// Create a new course
  Future<CourseModel?> addCourse({
    required String name,
    String? code,
    String? colorHex,
    int initialChapters = 0,
  }) async {
    try {
      final newCourse = await repository.createCourse(
        name: name,
        code: code,
        colorHex: colorHex,
        initialChapters: initialChapters,
      );
      _courses.insert(0, newCourse);
      notifyListeners();
      _syncWidget();
      return newCourse;
    } catch (e) {
      _errorMessage = 'Could not create course: $e';
      notifyListeners();
      return null;
    }
  }

  /// Delete a course
  Future<void> deleteCourse(String courseId) async {
    final original = List<CourseModel>.from(_courses);
    _courses.removeWhere((c) => c.id == courseId);
    notifyListeners();
    _syncWidget();

    try {
      await repository.deleteCourse(courseId);
    } catch (e) {
      _courses = original;
      _errorMessage = 'Failed to delete course: $e';
      notifyListeners();
      _syncWidget();
    }
  }

  /// Add a chapter to a course
  Future<void> addChapter({
    required String courseId,
    required String title,
    required int chapterNumber,
  }) async {
    try {
      final chapter = await repository.addChapter(
        courseId: courseId,
        title: title,
        chapterNumber: chapterNumber,
      );

      final index = _courses.indexWhere((c) => c.id == courseId);
      if (index != -1) {
        final updatedChapters = List<ChapterModel>.from(_courses[index].chapters)..add(chapter);
        _courses[index] = _courses[index].copyWith(chapters: updatedChapters);
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to add chapter: $e';
      notifyListeners();
    }
  }

  /// Batch add numbered chapters to a course
  Future<void> addChaptersBatch({
    required String courseId,
    required int count,
  }) async {
    try {
      final course = getCourse(courseId);
      final startNum = (course?.chapters.length ?? 0) + 1;
      final newChapters = await repository.addChaptersBatch(
        courseId: courseId,
        count: count,
        startingNumber: startNum,
      );

      final index = _courses.indexWhere((c) => c.id == courseId);
      if (index != -1) {
        final updated = List<ChapterModel>.from(_courses[index].chapters)..addAll(newChapters);
        _courses[index] = _courses[index].copyWith(chapters: updated);
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to add chapters: $e';
      notifyListeners();
    }
  }

  /// Optimistically toggle chapter completion and recalculate progress percentage immediately
  Future<void> toggleChapter({
    required String courseId,
    required String chapterId,
    required bool isCompleted,
  }) async {
    final cIndex = _courses.indexWhere((c) => c.id == courseId);
    if (cIndex == -1) return;

    final course = _courses[cIndex];
    final chIndex = course.chapters.indexWhere((ch) => ch.id == chapterId);
    if (chIndex == -1) return;

    // Optimistic UI update
    final updatedChapters = List<ChapterModel>.from(course.chapters);
    updatedChapters[chIndex] = updatedChapters[chIndex].copyWith(isCompleted: isCompleted);
    _courses[cIndex] = course.copyWith(chapters: updatedChapters);
    notifyListeners();

    try {
      await repository.toggleChapterCompletion(
        chapterId: chapterId,
        isCompleted: isCompleted,
      );
    } catch (e) {
      // Revert on failure
      updatedChapters[chIndex] = updatedChapters[chIndex].copyWith(isCompleted: !isCompleted);
      _courses[cIndex] = course.copyWith(chapters: updatedChapters);
      _errorMessage = 'Failed to update chapter: $e';
      notifyListeners();
    }
  }

  /// Delete a chapter
  Future<void> deleteChapter(String courseId, String chapterId) async {
    final cIndex = _courses.indexWhere((c) => c.id == courseId);
    if (cIndex == -1) return;

    final course = _courses[cIndex];
    final original = List<ChapterModel>.from(course.chapters);
    final updated = course.chapters.where((ch) => ch.id != chapterId).toList();
    _courses[cIndex] = course.copyWith(chapters: updated);
    notifyListeners();

    try {
      await repository.deleteChapter(chapterId);
    } catch (e) {
      _courses[cIndex] = course.copyWith(chapters: original);
      _errorMessage = 'Failed to delete chapter: $e';
      notifyListeners();
    }
  }

  /// Add a task/deliverable to a course
  Future<void> addTask({
    required String courseId,
    required String title,
    required DeliverableType type,
    required DateTime dueDate,
  }) async {
    try {
      final task = await repository.addTask(
        courseId: courseId,
        title: title,
        type: type,
        dueDate: dueDate,
      );

      final index = _courses.indexWhere((c) => c.id == courseId);
      if (index != -1) {
        final updatedTasks = List<TaskModel>.from(_courses[index].tasks)..add(task);
        _courses[index] = _courses[index].copyWith(tasks: updatedTasks);
        notifyListeners();
        _syncWidget();
      }
    } catch (e) {
      _errorMessage = 'Failed to add deliverable: $e';
      notifyListeners();
    }
  }

  /// Optimistically toggle task completion
  Future<void> toggleTask({
    required String courseId,
    required String taskId,
    required bool isCompleted,
  }) async {
    final cIndex = _courses.indexWhere((c) => c.id == courseId);
    if (cIndex == -1) return;

    final course = _courses[cIndex];
    final tIndex = course.tasks.indexWhere((t) => t.id == taskId);
    if (tIndex == -1) return;

    // Optimistic UI update
    final updatedTasks = List<TaskModel>.from(course.tasks);
    updatedTasks[tIndex] = updatedTasks[tIndex].copyWith(isCompleted: isCompleted);
    _courses[cIndex] = course.copyWith(tasks: updatedTasks);
    notifyListeners();
    _syncWidget();

    try {
      await repository.toggleTaskCompletion(
        taskId: taskId,
        isCompleted: isCompleted,
      );
    } catch (e) {
      // Revert on failure
      updatedTasks[tIndex] = updatedTasks[tIndex].copyWith(isCompleted: !isCompleted);
      _courses[cIndex] = course.copyWith(tasks: updatedTasks);
      _errorMessage = 'Failed to update deliverable: $e';
      notifyListeners();
      _syncWidget();
    }
  }

  /// Delete a task
  Future<void> deleteTask(String courseId, String taskId) async {
    final cIndex = _courses.indexWhere((c) => c.id == courseId);
    if (cIndex == -1) return;

    final course = _courses[cIndex];
    final original = List<TaskModel>.from(course.tasks);
    final updated = course.tasks.where((t) => t.id != taskId).toList();
    _courses[cIndex] = course.copyWith(tasks: updated);
    notifyListeners();
    _syncWidget();

    try {
      await repository.deleteTask(taskId);
    } catch (e) {
      _courses[cIndex] = course.copyWith(tasks: original);
      _errorMessage = 'Failed to delete task: $e';
      notifyListeners();
      _syncWidget();
    }
  }
}
