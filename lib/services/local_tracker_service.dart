import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chapter_model.dart';
import '../models/course_model.dart';
import '../models/task_model.dart';
import 'tracker_repository.dart';

class LocalTrackerService implements TrackerRepository {
  static const String _storageKey = 's_tracker_local_courses_v1';
  final List<CourseModel> _courses = [];
  bool _initialized = false;

  LocalTrackerService();

  Future<void> _ensureInitialized() async {
    if (_initialized) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final rawJson = prefs.getString(_storageKey);

      if (rawJson != null && rawJson.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(rawJson);
        _courses.clear();
        for (final item in decoded) {
          _courses.add(CourseModel.fromJson(item as Map<String, dynamic>));
        }
      } else {
        _initSeedData();
        await _persist();
      }
    } catch (e) {
      debugPrint('⚠️ LocalTrackerService: error loading stored courses: $e');
      if (_courses.isEmpty) {
        _initSeedData();
      }
    } finally {
      _initialized = true;
    }
  }

  void _initSeedData() {
    final now = DateTime.now();

    const c1Id = 'module-cs301';
    const c2Id = 'module-math220';
    const c3Id = 'module-ai410';

    _courses.addAll([
      CourseModel(
        id: c1Id,
        name: 'Data Structures & Algorithms',
        code: 'CS 301',
        colorHex: '#00E599',
        createdAt: now.subtract(const Duration(days: 30)),
        chapters: const [
          ChapterModel(id: 'ch1', courseId: c1Id, title: 'Complexity & Big-O Notation', chapterNumber: 1, isCompleted: true),
          ChapterModel(id: 'ch2', courseId: c1Id, title: 'Arrays, Stacks, and Queues', chapterNumber: 2, isCompleted: true),
          ChapterModel(id: 'ch3', courseId: c1Id, title: 'Trees & Binary Search Trees', chapterNumber: 3, isCompleted: true),
          ChapterModel(id: 'ch4', courseId: c1Id, title: 'Graph Traversals (BFS & DFS)', chapterNumber: 4, isCompleted: false),
          ChapterModel(id: 'ch5', courseId: c1Id, title: 'Dynamic Programming Fundamentals', chapterNumber: 5, isCompleted: false),
          ChapterModel(id: 'ch6', courseId: c1Id, title: 'Greedy Algorithms & Shortest Path', chapterNumber: 6, isCompleted: false),
        ],
        tasks: [
          TaskModel(
            id: 't1',
            courseId: c1Id,
            title: 'Problem Set 4: Graph Search',
            type: DeliverableType.assignment,
            dueDate: now.add(const Duration(days: 2)),
            isCompleted: false,
          ),
          TaskModel(
            id: 't2',
            courseId: c1Id,
            title: 'Midterm Examination',
            type: DeliverableType.midExam,
            dueDate: now.add(const Duration(days: 6)),
            isCompleted: false,
          ),
          TaskModel(
            id: 't3',
            courseId: c1Id,
            title: 'Final Capstone Project',
            type: DeliverableType.finalExam,
            dueDate: now.add(const Duration(days: 24)),
            isCompleted: false,
          ),
        ],
      ),
      CourseModel(
        id: c2Id,
        name: 'Probability & Linear Algebra',
        code: 'MATH 220',
        colorHex: '#10B981',
        createdAt: now.subtract(const Duration(days: 25)),
        chapters: const [
          ChapterModel(id: 'ch7', courseId: c2Id, title: 'Vector Spaces & Subspaces', chapterNumber: 1, isCompleted: true),
          ChapterModel(id: 'ch8', courseId: c2Id, title: 'Matrix Factorization & SVD', chapterNumber: 2, isCompleted: true),
          ChapterModel(id: 'ch9', courseId: c2Id, title: 'Conditional Probability & Bayes', chapterNumber: 3, isCompleted: false),
          ChapterModel(id: 'ch10', courseId: c2Id, title: 'Random Variables & Distributions', chapterNumber: 4, isCompleted: false),
        ],
        tasks: [
          TaskModel(
            id: 't4',
            courseId: c2Id,
            title: 'Weekly Quiz: Matrix Inversion',
            type: DeliverableType.quiz,
            dueDate: now.add(const Duration(days: 1)),
            isCompleted: false,
          ),
          TaskModel(
            id: 't5',
            courseId: c2Id,
            title: 'Midterm 2 (Vectors & SVD)',
            type: DeliverableType.midExam,
            dueDate: now.add(const Duration(days: 11)),
            isCompleted: false,
          ),
        ],
      ),
      CourseModel(
        id: c3Id,
        name: 'Applied Machine Learning',
        code: 'AI 410',
        colorHex: '#059669',
        createdAt: now.subtract(const Duration(days: 15)),
        chapters: const [
          ChapterModel(id: 'ch11', courseId: c3Id, title: 'Linear & Logistic Regression', chapterNumber: 1, isCompleted: true),
          ChapterModel(id: 'ch12', courseId: c3Id, title: 'Neural Networks & Backprop', chapterNumber: 2, isCompleted: false),
          ChapterModel(id: 'ch13', courseId: c3Id, title: 'Convolutional Networks for Vision', chapterNumber: 3, isCompleted: false),
          ChapterModel(id: 'ch14', courseId: c3Id, title: 'Transformer Architectures & Attention', chapterNumber: 4, isCompleted: false),
        ],
        tasks: [
          TaskModel(
            id: 't6',
            courseId: c3Id,
            title: 'Lab 2: PyTorch Model Training',
            type: DeliverableType.assignment,
            dueDate: now.add(const Duration(days: 4)),
            isCompleted: false,
          ),
          TaskModel(
            id: 't7',
            courseId: c3Id,
            title: 'Final Comprehensive Exam',
            type: DeliverableType.finalExam,
            dueDate: now.add(const Duration(days: 30)),
            isCompleted: false,
          ),
        ],
      ),
    ]);
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(_courses.map((c) => c.toJson()).toList());
      await prefs.setString(_storageKey, jsonString);
    } catch (e) {
      debugPrint('⚠️ LocalTrackerService: error persisting data: $e');
    }
  }

  String _generateId() {
    final rand = Random();
    return 'mod-${DateTime.now().millisecondsSinceEpoch}-${rand.nextInt(99999)}';
  }

  @override
  Future<List<CourseModel>> getCoursesWithDetails() async {
    await _ensureInitialized();
    return List.unmodifiable(_courses);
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
}
