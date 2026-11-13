import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chapter_model.dart';
import '../models/course_model.dart';
import '../models/task_model.dart';
import 'tracker_repository.dart';

class LocalTrackerService implements TrackerRepository {
  static const String _storageKey = 'clox_user_courses_v1';
  static const String _legacyStorageKey = 's_tracker_user_courses_v1';
  final List<CourseModel> _courses = [];
  bool _initialized = false;

  LocalTrackerService();

  Future<void> _ensureInitialized() async {
    if (_initialized) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      String? rawJson = prefs.getString(_storageKey);

      // Seamless migration: check legacy storage key if new clox key is not yet populated
      if ((rawJson == null || rawJson.trim().isEmpty) && prefs.containsKey(_legacyStorageKey)) {
        final legacyJson = prefs.getString(_legacyStorageKey);
        if (legacyJson != null && legacyJson.trim().isNotEmpty) {
          rawJson = legacyJson;
          // Store under new key immediately so future reads hit clox key
          await prefs.setString(_storageKey, rawJson);
        }
      }

      if (rawJson != null && rawJson.trim().isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(rawJson);
        _courses.clear();
        for (final item in decoded) {
          _courses.add(CourseModel.fromJson(item as Map<String, dynamic>));
        }
      } else {
        // Clean initial state: no demo data
        _courses.clear();
      }
    } catch (e) {
      debugPrint('⚠️ LocalTrackerService: error loading stored courses: $e');
      _courses.clear();
    } finally {
      _initialized = true;
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(_courses.map((c) => c.toJson()).toList());
      // Save to primary key and maintain legacy key for absolute safety & zero data loss
      await prefs.setString(_storageKey, jsonString);
      await prefs.setString(_legacyStorageKey, jsonString);
    } catch (e) {
      debugPrint('⚠️ LocalTrackerService: error persisting data: $e');
    }
  }

  String _generateId() {
    final rand = Random();
    return 'c-${DateTime.now().millisecondsSinceEpoch}-${rand.nextInt(99999)}';
  }

  @override
  Future<List<CourseModel>> getCoursesWithDetails() async {
    await _ensureInitialized();
    return List<CourseModel>.from(_courses);
  }

  @override
  Future<CourseModel> createCourse({
    required String name,
    String? code,
    String? colorHex,
    int initialChapters = 0,
  }) async {
    await _ensureInitialized();

    final newId = _generateId();
    final chapters = List.generate(
      initialChapters,
      (index) => ChapterModel(
        id: _generateId(),
        courseId: newId,
        title: 'Chapter ${index + 1}',
        chapterNumber: index + 1,
        isCompleted: false,
        createdAt: DateTime.now(),
      ),
    );

    final newCourse = CourseModel(
      id: newId,
      name: name,
      code: code,
      colorHex: colorHex ?? '#00E599',
      createdAt: DateTime.now(),
      chapters: chapters,
      tasks: [],
    );

    _courses.insert(0, newCourse);
    await _persist();
    return newCourse;
  }

  @override
  Future<void> deleteCourse(String courseId) async {
    await _ensureInitialized();
    _courses.removeWhere((c) => c.id == courseId);
    await _persist();
  }

  @override
  Future<ChapterModel> addChapter({
    required String courseId,
    required String title,
    required int chapterNumber,
  }) async {
    await _ensureInitialized();

    final newChapter = ChapterModel(
      id: _generateId(),
      courseId: courseId,
      title: title,
      chapterNumber: chapterNumber,
      isCompleted: false,
      createdAt: DateTime.now(),
    );

    final index = _courses.indexWhere((c) => c.id == courseId);
    if (index != -1) {
      final updated = List<ChapterModel>.from(_courses[index].chapters)..add(newChapter);
      _courses[index] = _courses[index].copyWith(chapters: updated);
      await _persist();
    }

    return newChapter;
  }

  @override
  Future<List<ChapterModel>> addChaptersBatch({
    required String courseId,
    required int count,
    int startingNumber = 1,
  }) async {
    await _ensureInitialized();

    final newChapters = List.generate(count, (i) {
      final num = startingNumber + i;
      return ChapterModel(
        id: _generateId(),
        courseId: courseId,
        title: 'Chapter $num',
        chapterNumber: num,
        isCompleted: false,
        createdAt: DateTime.now(),
      );
    });

    final index = _courses.indexWhere((c) => c.id == courseId);
    if (index != -1) {
      final updated = List<ChapterModel>.from(_courses[index].chapters)..addAll(newChapters);
      _courses[index] = _courses[index].copyWith(chapters: updated);
      await _persist();
    }

    return newChapters;
  }

  @override
  Future<void> toggleChapterCompletion({
    required String chapterId,
    required bool isCompleted,
  }) async {
    await _ensureInitialized();

    for (int i = 0; i < _courses.length; i++) {
      final course = _courses[i];
      final chIndex = course.chapters.indexWhere((ch) => ch.id == chapterId);
      if (chIndex != -1) {
        final updatedChapters = List<ChapterModel>.from(course.chapters);
        updatedChapters[chIndex] = updatedChapters[chIndex].copyWith(isCompleted: isCompleted);
        _courses[i] = course.copyWith(chapters: updatedChapters);
        await _persist();
        break;
      }
    }
  }

  @override
  Future<void> deleteChapter(String chapterId) async {
    await _ensureInitialized();

    for (int i = 0; i < _courses.length; i++) {
      final course = _courses[i];
      if (course.chapters.any((ch) => ch.id == chapterId)) {
        final updated = course.chapters.where((ch) => ch.id != chapterId).toList();
        _courses[i] = course.copyWith(chapters: updated);
        await _persist();
        break;
      }
    }
  }

  @override
  Future<TaskModel> addTask({
    required String courseId,
    required String title,
    required DeliverableType type,
    required DateTime dueDate,
  }) async {
    await _ensureInitialized();

    final newTask = TaskModel(
      id: _generateId(),
      courseId: courseId,
      title: title,
      type: type,
      dueDate: dueDate,
      isCompleted: false,
      createdAt: DateTime.now(),
    );

    final index = _courses.indexWhere((c) => c.id == courseId);
    if (index != -1) {
      final updated = List<TaskModel>.from(_courses[index].tasks)..add(newTask);
      _courses[index] = _courses[index].copyWith(tasks: updated);
      await _persist();
    }

    return newTask;
  }

  @override
  Future<void> toggleTaskCompletion({
    required String taskId,
    required bool isCompleted,
  }) async {
    await _ensureInitialized();

    for (int i = 0; i < _courses.length; i++) {
      final course = _courses[i];
      final tIndex = course.tasks.indexWhere((t) => t.id == taskId);
      if (tIndex != -1) {
        final updatedTasks = List<TaskModel>.from(course.tasks);
        updatedTasks[tIndex] = updatedTasks[tIndex].copyWith(isCompleted: isCompleted);
        _courses[i] = course.copyWith(tasks: updatedTasks);
        await _persist();
        break;
      }
    }
  }

  @override
  Future<void> deleteTask(String taskId) async {
    await _ensureInitialized();

    for (int i = 0; i < _courses.length; i++) {
      final course = _courses[i];
      if (course.tasks.any((t) => t.id == taskId)) {
        final updated = course.tasks.where((t) => t.id != taskId).toList();
        _courses[i] = course.copyWith(tasks: updated);
        await _persist();
        break;
      }
    }
  }

  @override
  Future<String> exportBackupJson() async {
    await _ensureInitialized();
    final list = _courses.map((c) => c.toJson()).toList();
    return const JsonEncoder.withIndent('  ').convert(list);
  }

  @override
  Future<int> importBackupJson(String jsonString, {bool replaceAll = false}) async {
    await _ensureInitialized();
    final dynamic decoded = jsonDecode(jsonString);
    if (decoded is! List) {
      throw const FormatException('Expected a JSON array of courses.');
    }

    final List<CourseModel> imported = [];
    for (final item in decoded) {
      if (item is Map<String, dynamic>) {
        imported.add(CourseModel.fromJson(item));
      }
    }

    if (replaceAll) {
      _courses.clear();
      _courses.addAll(imported);
    } else {
      for (final inc in imported) {
        final existingIdx = _courses.indexWhere((c) => c.id == inc.id);
        if (existingIdx != -1) {
          _courses[existingIdx] = inc;
        } else {
          _courses.add(inc);
        }
      }
    }

    await _persist();
    return imported.length;
  }

  @override
  Future<void> clearAllData() async {
    await _ensureInitialized();
    _courses.clear();
    await _persist();
  }
}
